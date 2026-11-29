import 'dart:typed_data';
import 'package:file_picker/file_picker.dart';
import 'package:offline_bill/features/backup/application/backup_reminders.dart';

/// Service interface for file selection and export operations.
abstract interface class BackupFileService {
  /// Prompts the user to pick an encrypted OfflineBill backup from storage.
  Future<({Uint8List bytes, String filename})?> pickBackupFile();

  /// Prompts the user to save or share the generated backup archive file.
  Future<bool> exportBackupFile(Uint8List bytes, String filename);
}

/// Uses the system document picker and Android's share sheet.
class PlatformBackupFileService implements BackupFileService {
  const PlatformBackupFileService();

  @override
  Future<({Uint8List bytes, String filename})?> pickBackupFile() async {
    // Android's MIME filter can hide .obak files. Restore validates the
    // selected file's contents before showing the restore preview.
    final file = await FilePicker.pickFile(type: FileType.any);

    if (file == null) {
      return null;
    }

    final bytes = await file.readAsBytes();
    return (bytes: bytes, filename: file.name);
  }

  @override
  Future<bool> exportBackupFile(Uint8List bytes, String filename) async {
    return await backupPlatformChannel.invokeMethod<bool>('shareBackup', {
          'bytes': bytes,
          'filename': filename,
        }) ??
        false;
  }
}
