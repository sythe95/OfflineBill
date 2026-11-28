import 'dart:typed_data';

/// Contract for authenticated encryption and decryption of backup archives.
///
/// Follows ARCHITECTURE.md Section 10 and TECHNICAL_DECISIONS.md D16 & Q64:
/// - Places encryption/decryption behind an interface so algorithms and parameters
///   can be tested, swapped, and versioned without leaking crypto details into domain logic.
abstract interface class BackupCrypto {
  /// Encrypts [plaintext] using [passphrase] with memory-hard key derivation
  /// and authenticated encryption.
  Future<Uint8List> encrypt({
    required Uint8List plaintext,
    required String passphrase,
  });

  /// Decrypts [containerBytes] with [passphrase].
  ///
  /// Throws [BackupAuthenticationFailure] if passphrase is invalid or data is modified.
  /// Throws [InvalidBackupFileFailure] if magic bytes or header is invalid.
  /// Throws [UnsupportedBackupVersionFailure] if format version exceeds current capabilities.
  Future<Uint8List> decrypt({
    required Uint8List containerBytes,
    required String passphrase,
  });
}
