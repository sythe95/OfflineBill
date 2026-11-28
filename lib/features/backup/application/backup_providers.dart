import 'dart:typed_data';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:offline_bill/features/backup/data/backup_file_service.dart';
import 'package:offline_bill/features/backup/data/cryptography_backup_crypto.dart';
import 'package:offline_bill/features/backup/data/drift_backup_repository.dart';
import 'package:offline_bill/features/backup/domain/backup_crypto.dart';
import 'package:offline_bill/features/backup/domain/backup_inspection.dart';
import 'package:offline_bill/features/backup/domain/backup_repository.dart';
import 'package:offline_bill/features/business_profile/application/business_profile_providers.dart';
import 'package:offline_bill/features/customers/application/customer_providers.dart';
import 'package:offline_bill/features/dashboard/application/dashboard_providers.dart';
import 'package:offline_bill/features/invoices/application/invoice_providers.dart';
import 'package:offline_bill/features/services/application/service_providers.dart';
import 'package:offline_bill/shared/pdf/pdf_providers.dart';

/// Provider for [BackupCrypto] using AES-256-GCM.
final backupCryptoProvider = Provider<BackupCrypto>((ref) {
  return const CryptographyBackupCrypto();
});

/// Provider for [BackupFileService] handling document picker and export.
final backupFileServiceProvider = Provider<BackupFileService>((ref) {
  final shareService = ref.watch(shareServiceProvider);
  return PlatformBackupFileService(shareService);
});

/// Provider for [BackupRepository].
final backupRepositoryProvider = Provider<BackupRepository>((ref) {
  final db = ref.watch(appDatabaseProvider);
  final crypto = ref.watch(backupCryptoProvider);
  return DriftBackupRepository(db: db, crypto: crypto);
});

/// UI state for Backup & Restore operations.
sealed class BackupUiState {
  const BackupUiState();
}

class BackupIdleState extends BackupUiState {
  const BackupIdleState();
}

class BackupLoadingState extends BackupUiState {
  const BackupLoadingState({required this.message});
  final String message;
}

class BackupExportSuccessState extends BackupUiState {
  const BackupExportSuccessState({required this.filename});
  final String filename;
}

class BackupInspectionReadyState extends BackupUiState {
  const BackupInspectionReadyState({
    required this.inspection,
    required this.archiveBytes,
    required this.passphrase,
    required this.filename,
  });

  final BackupInspection inspection;
  final Uint8List archiveBytes;
  final String passphrase;
  final String filename;
}

class BackupRestoreSuccessState extends BackupUiState {
  const BackupRestoreSuccessState({required this.businessName});
  final String businessName;
}

class BackupErrorState extends BackupUiState {
  const BackupErrorState({required this.message});
  final String message;
}

/// Notifier coordinating backup creation, inspection, and staged restoration.
class BackupControllerNotifier extends Notifier<BackupUiState> {
  @override
  BackupUiState build() => const BackupIdleState();

  void reset() => state = const BackupIdleState();

  Future<void> createAndExportBackup({required String passphrase}) async {
    state = const BackupLoadingState(message: 'Generating encrypted backup...');
    try {
      final repository = ref.read(backupRepositoryProvider);
      final fileService = ref.read(backupFileServiceProvider);

      final backupBytes = await repository.createEncryptedBackup(passphrase: passphrase);

      final dateStr = DateTime.now().toIso8601String().replaceAll(':', '-').split('.').first;
      final filename = 'OfflineBill_Backup_$dateStr.obak';

      await fileService.exportBackupFile(backupBytes, filename);
      state = BackupExportSuccessState(filename: filename);
    } catch (e) {
      state = BackupErrorState(message: e.toString());
    }
  }

  Future<void> pickAndInspectBackup({required String passphrase}) async {
    state = const BackupLoadingState(message: 'Selecting backup file...');
    try {
      final fileService = ref.read(backupFileServiceProvider);
      final picked = await fileService.pickBackupFile();

      if (picked == null) {
        state = const BackupIdleState();
        return;
      }

      state = const BackupLoadingState(message: 'Decrypting and inspecting backup...');
      final repository = ref.read(backupRepositoryProvider);

      final inspection = await repository.inspectEncryptedBackup(
        archiveBytes: picked.bytes,
        passphrase: passphrase,
      );

      state = BackupInspectionReadyState(
        inspection: inspection,
        archiveBytes: picked.bytes,
        passphrase: passphrase,
        filename: picked.filename,
      );
    } catch (e) {
      state = BackupErrorState(message: e.toString());
    }
  }

  Future<void> restoreConfirmed({
    required Uint8List archiveBytes,
    required String passphrase,
    required String businessName,
  }) async {
    state = const BackupLoadingState(message: 'Restoring database from backup...');
    try {
      final repository = ref.read(backupRepositoryProvider);
      await repository.restoreFromEncryptedBackup(
        archiveBytes: archiveBytes,
        passphrase: passphrase,
      );

      // Invalidate stream providers to immediately propagate restored data across the app
      ref.invalidate(businessProfileStreamProvider);
      ref.invalidate(invoicesStreamProvider);
      ref.invalidate(customersStreamProvider);
      ref.invalidate(servicesStreamProvider);
      ref.invalidate(dashboardSummaryProvider);

      state = BackupRestoreSuccessState(businessName: businessName);
    } catch (e) {
      state = BackupErrorState(message: e.toString());
    }
  }
}

final backupControllerProvider =
    NotifierProvider<BackupControllerNotifier, BackupUiState>(
  BackupControllerNotifier.new,
);
