import 'dart:typed_data';
import 'package:file_picker/file_picker.dart';
import 'package:offline_bill/shared/pdf/share_service.dart';

/// Service interface for file selection and export operations.
abstract interface class BackupFileService {
  /// Prompts the user to pick an existing `.obak` or `.zip` backup archive from storage.
  Future<({Uint8List bytes, String filename})?> pickBackupFile();

  /// Prompts the user to save or share the generated backup archive file.
  Future<bool> exportBackupFile(Uint8List bytes, String filename);
}

/// Concrete platform implementation using [FilePicker] and [ShareService].
class PlatformBackupFileService implements BackupFileService {
  const PlatformBackupFileService(this._shareService);

  final ShareService _shareService;

  @override
  Future<({Uint8List bytes, String filename})?> pickBackupFile() async {
    final file = await FilePicker.pickFile(
      type: FileType.custom,
      allowedExtensions: ['obak', 'zip'],
    );

    if (file == null) {
      return null;
    }

    final bytes = await file.readAsBytes();
    return (bytes: bytes, filename: file.name);
  }

  @override
  Future<bool> exportBackupFile(Uint8List bytes, String filename) async {
    // Uses platform document share/save chooser without requiring broad storage permissions
    await _shareService.sharePdf(bytes: bytes, filename: filename);
    return true;
  }
}
