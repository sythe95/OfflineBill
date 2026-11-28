import 'package:offline_bill/core/dates/app_date.dart';
import 'package:offline_bill/core/money/money.dart';

/// Base persistent status of an invoice.
///
/// In DATABASE_SCHEMA.md:
/// - Base status is only `draft`, `issued`, or `cancelled`.
enum InvoiceStatus {
  draft,
  issued,
  cancelled;

  String get displayName {
    switch (this) {
      case InvoiceStatus.draft:
        return 'Draft';
      case InvoiceStatus.issued:
        return 'Issued';
      case InvoiceStatus.cancelled:
        return 'Cancelled';
    }
  }
}

/// Derived invoice status representing lifecycle and payment state.
///
/// In UI_UX_GUIDELINES.md:
/// - Status labels always include text: Draft, Unpaid, Partially paid, Paid, Overdue, Cancelled.
///
/// In PRD.md and DATABASE_SCHEMA.md:
/// - Derived from base status, grand total, active payment allocations, due date, and current date.
enum DerivedInvoiceStatus {
  draft,
  unpaid,
  partiallyPaid,
  paid,
  overdue,
  cancelled;

  String get displayName {
    switch (this) {
      case DerivedInvoiceStatus.draft:
        return 'Draft';
      case DerivedInvoiceStatus.unpaid:
        return 'Unpaid';
      case DerivedInvoiceStatus.partiallyPaid:
        return 'Partially paid';
      case DerivedInvoiceStatus.paid:
        return 'Paid';
      case DerivedInvoiceStatus.overdue:
        return 'Overdue';
      case DerivedInvoiceStatus.cancelled:
        return 'Cancelled';
    }
  }
}

/// Computes the derived invoice status based on base status, amounts, and dates.
DerivedInvoiceStatus deriveInvoiceStatus({
  required InvoiceStatus status,
  required Money grandTotal,
  required Money amountPaid,
  AppDate? dueDate,
  AppDate? asOfDate,
}) {
  if (status == InvoiceStatus.draft) {
    return DerivedInvoiceStatus.draft;
  }
  if (status == InvoiceStatus.cancelled) {
    return DerivedInvoiceStatus.cancelled;
  }

  // Issued status:
  final balance = grandTotal - amountPaid;
  if (balance <= Money.zero) {
    return DerivedInvoiceStatus.paid;
  }

  // Check if overdue: due date is set, asOfDate is after due date, and balance is positive.
  final referenceDate = asOfDate ?? AppDate.todayLocal();
  if (dueDate != null && referenceDate.isAfter(dueDate)) {
    return DerivedInvoiceStatus.overdue;
  }

  if (amountPaid > Money.zero) {
    return DerivedInvoiceStatus.partiallyPaid;
  }

  return DerivedInvoiceStatus.unpaid;
}
