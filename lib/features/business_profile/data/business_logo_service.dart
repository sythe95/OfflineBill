import 'dart:io';
import 'dart:typed_data';
import 'package:file_picker/file_picker.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

/// Service for picking, persisting, and loading the business logo offline.
class BusinessLogoService {
  const BusinessLogoService();

  /// Picks an image file from the local device and saves it into the app's persistent logo directory.
  /// Returns the saved absolute file path, or null if cancelled or invalid.
  Future<String?> pickAndSaveLogo() async {
    final files = await FilePicker.pickFiles(
      type: FileType.image,
    );

    if (files.isEmpty) {
      return null;
    }

    final picked = files.first;
    final appDir = await getApplicationDocumentsDirectory();
    final logosDir = Directory(p.join(appDir.path, 'logos'));
    if (!logosDir.existsSync()) {
      await logosDir.create(recursive: true);
    }

    final ext = picked.extension != null && picked.extension!.isNotEmpty
        ? '.${picked.extension}'
        : (picked.path != null && p.extension(picked.path!).isNotEmpty
            ? p.extension(picked.path!)
            : '.png');

    final filename = 'business_logo_${DateTime.now().millisecondsSinceEpoch}$ext';
    final targetPath = p.join(logosDir.path, filename);
    final targetFile = File(targetPath);

    final fileBytes = await picked.readAsBytes();
    if (fileBytes.isNotEmpty) {
      await targetFile.writeAsBytes(fileBytes);
    } else if (picked.path != null && File(picked.path!).existsSync()) {
      await File(picked.path!).copy(targetPath);
    } else {
      return null;
    }

    return targetPath;
  }

  /// Resolves the absolute File for a stored [logoPathOrRelative].
  Future<File?> resolveLogoFile(String? logoPathOrRelative) async {
    if (logoPathOrRelative == null || logoPathOrRelative.trim().isEmpty) {
      return null;
    }

    final directFile = File(logoPathOrRelative);
    if (directFile.existsSync()) {
      return directFile;
    }

    try {
      final appDir = await getApplicationDocumentsDirectory();
      final relativeFile = File(p.join(appDir.path, logoPathOrRelative));
      if (relativeFile.existsSync()) {
        return relativeFile;
      }
    } catch (_) {}

    return null;
  }

  /// Loads the raw bytes of the stored business logo if it exists.
  Future<Uint8List?> loadLogoBytes(String? logoPathOrRelative) async {
    final file = await resolveLogoFile(logoPathOrRelative);
    if (file == null) return null;
    try {
      return await file.readAsBytes();
    } catch (_) {
      return null;
    }
  }
}

/// Provider for [BusinessLogoService].
final businessLogoServiceProvider = Provider<BusinessLogoService>((ref) {
  return const BusinessLogoService();
});
