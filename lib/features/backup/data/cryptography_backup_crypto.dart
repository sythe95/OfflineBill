import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';
import 'package:cryptography/cryptography.dart';
import 'package:offline_bill/core/errors/app_failure.dart';
import 'package:offline_bill/features/backup/domain/backup_crypto.dart';

/// Implementation of [BackupCrypto] using authenticated AES-256-GCM and PBKDF2-HMAC-SHA256.
///
/// Follows TECHNICAL_DECISIONS.md Q64 and ARCHITECTURE.md Section 10:
/// - 4-byte magic: `OBAK`
/// - 2-byte version: `1`
/// - 1-byte algorithm ID: `1`
/// - 16-byte random salt
/// - 12-byte random nonce
/// - 16-byte authentication tag
/// - Ciphertext
class CryptographyBackupCrypto implements BackupCrypto {
  const CryptographyBackupCrypto({
    this.iterations = defaultIterations,
  });

  /// Default PBKDF2 iterations for budget mobile devices per NIST recommendations.
  static const int defaultIterations = 100000;

  final int iterations;

  static const List<int> magicBytes = [0x4F, 0x42, 0x41, 0x4B]; // 'OBAK'
  static const int currentFormatVersion = 1;
  static const int algorithmIdAesGcm256 = 1;

  static const int saltLength = 16;
  static const int nonceLength = 12;
  static const int macLength = 16;
  static const int headerLength = 4 + 2 + 1 + saltLength + nonceLength + macLength; // 51 bytes

  @override
  Future<Uint8List> encrypt({
    required Uint8List plaintext,
    required String passphrase,
  }) async {
    if (passphrase.trim().isEmpty) {
      throw const ValidationFailure(
        message: 'Backup passphrase cannot be empty',
        code: 'EMPTY_BACKUP_PASSPHRASE',
      );
    }

    final random = Random.secure();
    final salt = Uint8List(saltLength);
    final nonce = Uint8List(nonceLength);
    for (var i = 0; i < saltLength; i++) {
      salt[i] = random.nextInt(256);
    }
    for (var i = 0; i < nonceLength; i++) {
      nonce[i] = random.nextInt(256);
    }

    // Derive 256-bit AES key via PBKDF2-HMAC-SHA256
    final pbkdf2 = Pbkdf2(
      macAlgorithm: Hmac.sha256(),
      iterations: iterations,
      bits: 256,
    );
    final secretKey = await pbkdf2.deriveKey(
      secretKey: SecretKey(utf8.encode(passphrase)),
      nonce: salt,
    );

    // Encrypt via AES-256-GCM
    final cipher = AesGcm.with256bits();
    final secretBox = await cipher.encrypt(
      plaintext,
      secretKey: secretKey,
      nonce: nonce,
    );

    // Assemble container: Header (51 bytes) + Ciphertext
    final result = BytesBuilder(copy: false);
    result.add(magicBytes);

    // Version (uint16 big-endian)
    final versionBytes = ByteData(2)..setUint16(0, currentFormatVersion);
    result.add(versionBytes.buffer.asUint8List());

    // Algorithm ID (uint8)
    result.addByte(algorithmIdAesGcm256);

    // Salt, Nonce, MAC
    result.add(salt);
    result.add(nonce);
    result.add(secretBox.mac.bytes);

    // Ciphertext
    result.add(secretBox.cipherText);

    return result.toBytes();
  }

  @override
  Future<Uint8List> decrypt({
    required Uint8List containerBytes,
    required String passphrase,
  }) async {
    if (passphrase.trim().isEmpty) {
      throw const ValidationFailure(
        message: 'Backup passphrase cannot be empty',
        code: 'EMPTY_BACKUP_PASSPHRASE',
      );
    }

    if (containerBytes.length < headerLength) {
      throw const InvalidBackupFileFailure(
        message: 'File is too short or not an OfflineBill backup file',
        code: 'INVALID_HEADER_LENGTH',
      );
    }

    // 1. Verify Magic Bytes 'OBAK'
    for (var i = 0; i < 4; i++) {
      if (containerBytes[i] != magicBytes[i]) {
        throw const InvalidBackupFileFailure(
          message: 'Invalid backup file format: unrecognized header',
          code: 'INVALID_MAGIC_BYTES',
        );
      }
    }

    // 2. Read Version
    final byteData = ByteData.sublistView(containerBytes);
    final version = byteData.getUint16(4);
    if (version > currentFormatVersion) {
      throw UnsupportedBackupVersionFailure(
        message: 'Backup format version $version is not supported by this version of OfflineBill',
        code: 'UNSUPPORTED_FORMAT_VERSION',
      );
    }

    // 3. Read Algorithm ID
    final algorithmId = containerBytes[6];
    if (algorithmId != algorithmIdAesGcm256) {
      throw UnsupportedBackupVersionFailure(
        message: 'Unsupported encryption algorithm ID: $algorithmId',
        code: 'UNSUPPORTED_ALGORITHM_ID',
      );
    }

    // 4. Extract Salt, Nonce, MAC, and Ciphertext
    var offset = 7;
    final salt = containerBytes.sublist(offset, offset + saltLength);
    offset += saltLength;

    final nonce = containerBytes.sublist(offset, offset + nonceLength);
    offset += nonceLength;

    final mac = containerBytes.sublist(offset, offset + macLength);
    offset += macLength;

    final ciphertext = containerBytes.sublist(offset);

    // 5. Derive key
    final pbkdf2 = Pbkdf2(
      macAlgorithm: Hmac.sha256(),
      iterations: iterations,
      bits: 256,
    );
    final secretKey = await pbkdf2.deriveKey(
      secretKey: SecretKey(utf8.encode(passphrase)),
      nonce: salt,
    );

    // 6. Decrypt and authenticate
    final cipher = AesGcm.with256bits();
    try {
      final decrypted = await cipher.decrypt(
        SecretBox(ciphertext, nonce: nonce, mac: Mac(mac)),
        secretKey: secretKey,
      );
      return Uint8List.fromList(decrypted);
    } catch (_) {
      throw const BackupAuthenticationFailure(
        message: 'Incorrect passphrase or corrupted backup file',
        code: 'AUTHENTICATION_FAILED',
      );
    }
  }
}
