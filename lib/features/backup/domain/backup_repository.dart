import 'dart:typed_data';
import 'package:offline_bill/features/backup/domain/backup_inspection.dart';

/// Repository interface for creating, inspecting, and restoring encrypted backups.
///
/// Follows ARCHITECTURE.md Section 8 & 10 and PRD.md Section 5.10:
/// - Atomic restore with pre-validation in temporary staging.
/// - Mandatory safety snapshot before replacing active data.
/// - Full replacement, never partial merge.
abstract interface class BackupRepository {
  /// Creates an encrypted archive containing all profiles, catalogue, invoices,
  /// payments, and settings.
  Future<Uint8List> createEncryptedBackup({required String passphrase});

  /// Inspects an encrypted backup file, returning metadata summary without
  /// modifying active database state.
  Future<BackupInspection> inspectEncryptedBackup({
    required Uint8List archiveBytes,
    required String passphrase,
  });

  /// Restores active database from [archiveBytes] using [passphrase].
  ///
  /// Restores via a staged temporary connection, runs integrity checks,
  /// captures a safety snapshot, and atomically replaces the active dataset.
  Future<void> restoreFromEncryptedBackup({
    required Uint8List archiveBytes,
    required String passphrase,
  });

  /// Creates a safety snapshot of the active database file on device storage.
  /// Returns the absolute path of the created snapshot file.
  Future<String> createSafetySnapshot();
}
