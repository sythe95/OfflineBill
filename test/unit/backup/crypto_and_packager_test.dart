import 'dart:convert';
import 'dart:typed_data';
import 'package:archive/archive.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:offline_bill/core/errors/app_failure.dart';
import 'package:offline_bill/features/backup/data/archive_packager.dart';
import 'package:offline_bill/features/backup/data/cryptography_backup_crypto.dart';
import 'package:offline_bill/features/backup/domain/backup_data.dart';
import 'package:offline_bill/features/backup/domain/backup_manifest.dart';

void main() {
  group('CryptographyBackupCrypto', () {
    // Use 1,000 iterations for sub-second test execution
    const crypto = CryptographyBackupCrypto(iterations: 1000);
    const passphrase = 'SuperSecretBackupPassword123!';
    final samplePlaintext = Uint8List.fromList(utf8.encode('Hello OfflineBill Backup World!'));

    test('losslessly encrypts and decrypts with the correct passphrase', () async {
      final ciphertext = await crypto.encrypt(
        plaintext: samplePlaintext,
        passphrase: passphrase,
      );

      expect(ciphertext.length, greaterThan(CryptographyBackupCrypto.headerLength));

      // Header checks
      expect(ciphertext.sublist(0, 4), equals([0x4F, 0x42, 0x41, 0x4B])); // 'OBAK'
      final version = ByteData.sublistView(ciphertext, 4, 6).getUint16(0);
      expect(version, equals(1));
      expect(ciphertext[6], equals(1)); // AES-256-GCM

      final decrypted = await crypto.decrypt(
        containerBytes: ciphertext,
        passphrase: passphrase,
      );

      expect(decrypted, equals(samplePlaintext));
    });

    test('fails decryption when passphrase is incorrect', () async {
      final ciphertext = await crypto.encrypt(
        plaintext: samplePlaintext,
        passphrase: passphrase,
      );

      expect(
        () => crypto.decrypt(
          containerBytes: ciphertext,
          passphrase: 'WrongPassword456!',
        ),
        throwsA(isA<BackupAuthenticationFailure>()),
      );
    });

    test('fails decryption when ciphertext is tampered', () async {
      final ciphertext = await crypto.encrypt(
        plaintext: samplePlaintext,
        passphrase: passphrase,
      );

      // Flip a bit in the ciphertext region (after 51-byte header)
      final tampered = Uint8List.fromList(ciphertext);
      tampered[CryptographyBackupCrypto.headerLength + 2] ^= 0xFF;

      expect(
        () => crypto.decrypt(
          containerBytes: tampered,
          passphrase: passphrase,
        ),
        throwsA(isA<BackupAuthenticationFailure>()),
      );
    });

    test('fails decryption when authentication tag is tampered', () async {
      final ciphertext = await crypto.encrypt(
        plaintext: samplePlaintext,
        passphrase: passphrase,
      );

      // Auth tag is the last 16 bytes of the 51-byte header: indices 35..50
      final tampered = Uint8List.fromList(ciphertext);
      tampered[40] ^= 0xFF;

      expect(
        () => crypto.decrypt(
          containerBytes: tampered,
          passphrase: passphrase,
        ),
        throwsA(isA<BackupAuthenticationFailure>()),
      );
    });

    test('rejects payload with invalid magic bytes', () async {
      final ciphertext = await crypto.encrypt(
        plaintext: samplePlaintext,
        passphrase: passphrase,
      );

      final corrupted = Uint8List.fromList(ciphertext);
      corrupted[0] = 0x00; // corrupt 'O'

      expect(
        () => crypto.decrypt(
          containerBytes: corrupted,
          passphrase: passphrase,
        ),
        throwsA(isA<InvalidBackupFileFailure>()),
      );
    });

    test('rejects payload with unsupported format version', () async {
      final ciphertext = await crypto.encrypt(
        plaintext: samplePlaintext,
        passphrase: passphrase,
      );

      final corrupted = Uint8List.fromList(ciphertext);
      ByteData.sublistView(corrupted, 4, 6).setUint16(0, 99); // Version 99

      expect(
        () => crypto.decrypt(
          containerBytes: corrupted,
          passphrase: passphrase,
        ),
        throwsA(isA<UnsupportedBackupVersionFailure>()),
      );
    });

    test('rejects empty passphrase on encrypt and decrypt', () async {
      expect(
        () => crypto.encrypt(
          plaintext: samplePlaintext,
          passphrase: '   ',
        ),
        throwsA(isA<ValidationFailure>()),
      );

      expect(
        () => crypto.decrypt(
          containerBytes: Uint8List(60),
          passphrase: '',
        ),
        throwsA(isA<ValidationFailure>()),
      );
    });

    test('rejects truncated container shorter than 51-byte header', () async {
      final shortBytes = Uint8List.fromList([0x4F, 0x42, 0x41, 0x4B, 0x00, 0x01]);

      expect(
        () => crypto.decrypt(
          containerBytes: shortBytes,
          passphrase: passphrase,
        ),
        throwsA(isA<InvalidBackupFileFailure>()),
      );
    });
  });

  group('ArchivePackager', () {
    const packager = ArchivePackager();
    const manifest = BackupManifest(
      version: 1,
      createdAt: 1700000000000,
      appVersion: '1.0.0',
      businessId: 'biz_1',
      businessName: 'Acme Store',
      entityCounts: {'invoices': 1},
      checksum: 'fakechecksum',
    );
    const data = BackupData(
      customers: [],
      invoices: [],
    );

    test('packs and unpacks manifest and data losslessly', () {
      final zipBytes = packager.package(
        manifest: manifest,
        data: data,
      );

      expect(zipBytes, isNotEmpty);

      final result = packager.unpackage(zipBytes);
      expect(result.manifest.businessName, equals('Acme Store'));
      expect(result.manifest.version, equals(1));
      expect(result.dataJson, contains('"invoices":[]'));
    });

    test('rejects zip missing manifest.json', () {
      final archive = Archive();
      final dataBytes = utf8.encode('{}');
      archive.addFile(ArchiveFile('data.json', dataBytes.length, dataBytes));
      final zipBytes = Uint8List.fromList(ZipEncoder().encode(archive));

      expect(
        () => packager.unpackage(zipBytes),
        throwsA(isA<CorruptBackupFailure>()),
      );
    });

    test('rejects zip missing data.json', () {
      final archive = Archive();
      final manifestBytes = utf8.encode(jsonEncode(manifest.toJson()));
      archive.addFile(ArchiveFile('manifest.json', manifestBytes.length, manifestBytes));
      final zipBytes = Uint8List.fromList(ZipEncoder().encode(archive));

      expect(
        () => packager.unpackage(zipBytes),
        throwsA(isA<CorruptBackupFailure>()),
      );
    });

    test('rejects zip containing path traversal filename', () {
      final archive = Archive();
      final manifestBytes = utf8.encode(jsonEncode(manifest.toJson()));
      final dataBytes = utf8.encode('{}');
      archive.addFile(ArchiveFile('../../manifest.json', manifestBytes.length, manifestBytes));
      archive.addFile(ArchiveFile('data.json', dataBytes.length, dataBytes));
      final zipBytes = Uint8List.fromList(ZipEncoder().encode(archive));

      expect(
        () => packager.unpackage(zipBytes),
        throwsA(isA<InvalidBackupFileFailure>()),
      );
    });

    test('rejects zip exceeding decompression size limit', () {
      const strictPackager = ArchivePackager(maxDecompressedSizeBytes: 50);
      final zipBytes = packager.package(
        manifest: manifest,
        data: data,
      );

      expect(
        () => strictPackager.unpackage(zipBytes),
        throwsA(isA<InvalidBackupFileFailure>()),
      );
    });
  });
}
