import 'package:offline_bill/features/business_profile/domain/business_profile.dart';
import 'package:offline_bill/features/invoices/domain/invoice.dart';
import 'package:offline_bill/features/invoices/domain/invoice_status.dart';

/// Repository interface for Invoice persistence and lifecycle management.
abstract class InvoiceRepository {
  /// Saves a draft invoice and its line items/adjustments atomically.
  Future<Invoice> saveDraft(Invoice invoice);

  /// Deletes a draft invoice and its cascade items/adjustments.
  /// Throws [ValidationFailure] if the invoice is issued or cancelled.
  Future<void> deleteDraft(String id);

  /// Atomically issues an invoice from an existing draft:
  /// - Freezes seller and customer snapshots.
  /// - Allocates the next monotonic sequence number for the business profile.
  /// - Sets status to `issued`, commits timestamp, and locks document immutability.
  Future<Invoice> issueInvoice({
    required String draftId,
    required BusinessProfile sellerProfile,
  });

  /// Cancels an issued unpaid invoice with a required audit reason.
  /// Throws [ValidationFailure] if the invoice is a draft, already cancelled,
  /// or has active payment history.
  Future<void> cancelInvoice({
    required String id,
    required String reason,
  });

  /// Retrieves an invoice by [id] with all line items and adjustments.
  Future<Invoice?> getInvoiceById(String id);

  /// Real-time stream of an invoice by [id].
  Stream<Invoice?> watchInvoiceById(String id);

  /// One-time fetch of invoices for [businessId], with optional status filter and search query.
  Future<List<Invoice>> getInvoices({
    required String businessId,
    InvoiceStatus? statusFilter,
    String? searchQuery,
  });

  /// Real-time stream of invoices for [businessId], with optional status filter and search query.
  Stream<List<Invoice>> watchInvoices({
    required String businessId,
    InvoiceStatus? statusFilter,
    String? searchQuery,
  });
}
