import 'package:meta/meta.dart';
import 'package:offline_bill/core/errors/app_failure.dart';

/// Metadata manifest included in the root of every backup archive.
///
/// Follows ARCHITECTURE.md Section 10 and PRD.md Section 5.10:
/// - Versioned logical export metadata.
/// - Contains creation timestamp, business identifiers, entity counts,
///   and a SHA-256 checksum of the associated `data.json`.
@immutable
class BackupManifest {
  const BackupManifest({
    required this.version,
    required this.createdAt,
    required this.appVersion,
    required this.businessId,
    required this.businessName,
    required this.entityCounts,
    required this.checksum,
  });

  /// Current supported backup format version.
  static const int currentVersion = 1;

  final int version;
  final int createdAt;
  final String appVersion;
  final String businessId;
  final String businessName;
  final Map<String, int> entityCounts;
  final String checksum;

  Map<String, dynamic> toJson() => {
        'version': version,
        'createdAt': createdAt,
        'appVersion': appVersion,
        'businessId': businessId,
        'businessName': businessName,
        'entityCounts': entityCounts,
        'checksum': checksum,
      };

  factory BackupManifest.fromJson(Map<String, dynamic> json) {
    final version = json['version'] as int?;
    if (version == null) {
      throw const InvalidBackupFileFailure(
        message: 'Manifest is missing format version',
        code: 'MISSING_MANIFEST_VERSION',
      );
    }
    if (version > currentVersion) {
      throw UnsupportedBackupVersionFailure(
        message: 'Backup version $version is not supported by this app version (max supported: $currentVersion)',
        code: 'UNSUPPORTED_BACKUP_VERSION',
      );
    }

    final createdAt = json['createdAt'] as int?;
    final appVersion = json['appVersion'] as String? ?? '1.0.0';
    final businessId = json['businessId'] as String? ?? '';
    final businessName = json['businessName'] as String? ?? 'Business';
    final checksum = json['checksum'] as String?;

    if (checksum == null || checksum.isEmpty) {
      throw const CorruptBackupFailure(
        message: 'Backup manifest checksum is missing',
        code: 'MISSING_CHECKSUM',
      );
    }

    final rawCounts = json['entityCounts'] as Map<String, dynamic>? ?? {};
    final entityCounts = rawCounts.map((k, v) => MapEntry(k, (v as num).toInt()));

    return BackupManifest(
      version: version,
      createdAt: createdAt ?? DateTime.now().toUtc().millisecondsSinceEpoch,
      appVersion: appVersion,
      businessId: businessId,
      businessName: businessName,
      entityCounts: entityCounts,
      checksum: checksum,
    );
  }
}
