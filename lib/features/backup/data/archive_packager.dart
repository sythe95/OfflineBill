import 'dart:convert';
import 'dart:typed_data';
import 'package:archive/archive.dart';
import 'package:offline_bill/core/errors/app_failure.dart';
import 'package:offline_bill/features/backup/domain/backup_data.dart';
import 'package:offline_bill/features/backup/domain/backup_manifest.dart';

/// Service responsible for packaging and unpackaging backup data and manifest into a ZIP container.
///
/// Follows ARCHITECTURE.md Section 10:
/// - Rejects path traversal (`..` or absolute paths).
/// - Enforces maximum decompression size limit (zip bomb protection).
/// - Ensures UTF-8 encoding of `manifest.json` and `data.json`.
class ArchivePackager {
  const ArchivePackager({
    this.maxDecompressedSizeBytes = 50 * 1024 * 1024, // 50 MB
  });

  final int maxDecompressedSizeBytes;

  static const String manifestFileName = 'manifest.json';
  static const String dataFileName = 'data.json';

  /// Packages [manifest] and [data] into a compressed ZIP byte array.
  Uint8List package({
    required BackupManifest manifest,
    required BackupData data,
  }) {
    final archive = Archive();

    final manifestBytes = utf8.encode(jsonEncode(manifest.toJson()));
    final dataBytes = utf8.encode(jsonEncode(data.toJson()));

    archive.addFile(
      ArchiveFile(manifestFileName, manifestBytes.length, manifestBytes),
    );
    archive.addFile(
      ArchiveFile(dataFileName, dataBytes.length, dataBytes),
    );

    final encoder = ZipEncoder();
    final zipped = encoder.encode(archive);
    return Uint8List.fromList(zipped);
  }

  /// Unpackages a ZIP byte array, returning the parsed [BackupManifest] and raw `data.json` string.
  ({BackupManifest manifest, String dataJson}) unpackage(Uint8List zipBytes) {
    final decoder = ZipDecoder();
    Archive archive;
    try {
      archive = decoder.decodeBytes(zipBytes);
    } catch (e) {
      throw CorruptBackupFailure(
        message: 'Failed to decode backup ZIP archive: $e',
        code: 'CORRUPT_ZIP_ARCHIVE',
      );
    }

    String? manifestContent;
    String? dataContent;
    var totalUncompressed = 0;

    for (final file in archive.files) {
      final name = file.name;

      // 1. Path traversal security check
      if (name.contains('..') ||
          name.startsWith('/') ||
          name.startsWith('\\') ||
          name.contains(':')) {
        throw const InvalidBackupFileFailure(
          message: 'Security error: Malicious path traversal detected in archive entry',
          code: 'ZIP_PATH_TRAVERSAL_DETECTED',
        );
      }

      totalUncompressed += file.size;
      if (totalUncompressed > maxDecompressedSizeBytes) {
        throw const InvalidBackupFileFailure(
          message: 'Security error: Archive decompressed size exceeds maximum safe limit',
          code: 'ZIP_BOMB_LIMIT_EXCEEDED',
        );
      }

      if (name == manifestFileName) {
        final contentBytes = file.content as List<int>;
        manifestContent = utf8.decode(contentBytes);
      } else if (name == dataFileName) {
        final contentBytes = file.content as List<int>;
        dataContent = utf8.decode(contentBytes);
      }
    }

    if (manifestContent == null) {
      throw const CorruptBackupFailure(
        message: 'Archive is missing required entry: $manifestFileName',
        code: 'MISSING_MANIFEST_ENTRY',
      );
    }

    if (dataContent == null) {
      throw const CorruptBackupFailure(
        message: 'Archive is missing required entry: $dataFileName',
        code: 'MISSING_DATA_ENTRY',
      );
    }

    final Map<String, dynamic> manifestMap;
    try {
      manifestMap = jsonDecode(manifestContent) as Map<String, dynamic>;
    } catch (e) {
      throw CorruptBackupFailure(
        message: 'Failed to parse manifest JSON: $e',
        code: 'INVALID_MANIFEST_JSON',
      );
    }

    final manifest = BackupManifest.fromJson(manifestMap);

    return (manifest: manifest, dataJson: dataContent);
  }
}
