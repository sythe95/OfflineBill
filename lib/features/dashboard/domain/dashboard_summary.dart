import 'package:meta/meta.dart';
import 'package:offline_bill/core/money/money.dart';
import 'package:offline_bill/features/invoices/domain/invoice.dart';

/// Read model representing key billing metrics and recent activity for the Home dashboard.
@immutable
class DashboardSummary {
  const DashboardSummary({
    required this.totalBilled,
    required this.issuedCount,
    required this.draftCount,
    required this.totalInvoicesCount,
    required this.recentInvoices,
  });

  final Money totalBilled;
  final int issuedCount;
  final int draftCount;
  final int totalInvoicesCount;
  final List<Invoice> recentInvoices;

  static const empty = DashboardSummary(
    totalBilled: Money.zero,
    issuedCount: 0,
    draftCount: 0,
    totalInvoicesCount: 0,
    recentInvoices: [],
  );

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is DashboardSummary &&
          runtimeType == other.runtimeType &&
          totalBilled == other.totalBilled &&
          issuedCount == other.issuedCount &&
          draftCount == other.draftCount &&
          totalInvoicesCount == other.totalInvoicesCount;

  @override
  int get hashCode => Object.hash(
        totalBilled,
        issuedCount,
        draftCount,
        totalInvoicesCount,
      );

  @override
  String toString() =>
      'DashboardSummary(totalBilled: $totalBilled, issued: $issuedCount, drafts: $draftCount)';
}

/// Calculates [DashboardSummary] from a list of invoices.
///
/// - Drafts and cancelled invoices are excluded from `totalBilled`.
/// - Counts active issued invoices and draft invoices separately.
DashboardSummary calculateDashboardSummary(List<Invoice> invoices) {
  var totalBilledPaise = 0;
  var issuedCount = 0;
  var draftCount = 0;

  for (final invoice in invoices) {
    if (invoice.isDraft) {
      draftCount++;
      continue;
    }
    if (invoice.isCancelled) {
      continue;
    }

    issuedCount++;
    totalBilledPaise += invoice.grandTotal.paise;
  }

  // Sort up to 5 newest invoices (by invoiceDate desc, then createdAt desc)
  final sorted = List<Invoice>.from(invoices)
    ..sort((a, b) {
      final dateCmp = b.invoiceDate.compareTo(a.invoiceDate);
      if (dateCmp != 0) return dateCmp;
      return b.createdAt.compareTo(a.createdAt);
    });

  final recent = sorted.take(5).toList();

  return DashboardSummary(
    totalBilled: Money.fromPaise(totalBilledPaise),
    issuedCount: issuedCount,
    draftCount: draftCount,
    totalInvoicesCount: issuedCount + draftCount,
    recentInvoices: recent,
  );
}
