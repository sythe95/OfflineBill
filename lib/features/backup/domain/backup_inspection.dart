import 'package:meta/meta.dart';

/// Read model summarizing the contents of an inspected backup archive.
///
/// Follows PRD.md Section 5.10 and ARCHITECTURE.md Section 10:
/// - Displayed to the user prior to confirming a restore operation.
/// - Shows business name, backup date, entity counts, and file size.
@immutable
class BackupInspection {
  const BackupInspection({
    required this.version,
    required this.createdAt,
    required this.businessId,
    required this.businessName,
    required this.invoiceCount,
    required this.customerCount,
    required this.serviceCount,
    required this.paymentCount,
    required this.fileSizeBytes,
  });

  final int version;
  final DateTime createdAt;
  final String businessId;
  final String businessName;
  final int invoiceCount;
  final int customerCount;
  final int serviceCount;
  final int paymentCount;
  final int fileSizeBytes;
}
