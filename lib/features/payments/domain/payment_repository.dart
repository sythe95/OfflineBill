import 'package:offline_bill/core/dates/app_date.dart';
import 'package:offline_bill/core/money/money.dart';
import 'package:offline_bill/features/payments/domain/payment.dart';
import 'package:offline_bill/features/payments/domain/payment_method.dart';

/// Repository contract for recording manual payment receipts and managing allocations.
///
/// Follows ARCHITECTURE.md, DATABASE_SCHEMA.md, and PRD.md:
/// - Manually recorded receipts against issued invoices.
/// - All write operations execute in SQLite transactions.
/// - Mistaken payments are voided with a mandatory reason, never deleted or edited.
abstract class PaymentRepository {
  /// Atomically records a payment and creates an allocation to an issued invoice.
  ///
  /// Enforces:
  /// - `amount > Money.zero`
  /// - `invoice.status == 'issued'` (cannot pay draft or cancelled)
  /// - `payment.businessId == invoice.businessId`
  /// - `amount <= invoice.balanceDue` (overpayment rejected)
  /// - `idempotencyKey` uniqueness per business
  Future<Payment> recordInvoicePayment({
    required String businessId,
    required String invoiceId,
    String? customerId,
    required AppDate paymentDate,
    required Money amount,
    required PaymentMethod method,
    String? reference,
    String? note,
    required String idempotencyKey,
  });

  /// Voids a recorded payment receipt with a mandatory reason.
  ///
  /// Retains audit history by updating status to 'voided', recording timestamp and reason.
  /// The allocation rows remain in SQLite but are excluded from active balance calculations.
  /// Throws [ValidationFailure] if the payment is already voided or reason is blank.
  Future<Payment> voidPayment({
    required String paymentId,
    required String reason,
  });

  /// Retrieves a payment by its unique [paymentId].
  Future<Payment?> getPaymentById(String paymentId);

  /// Retrieves all payments allocated to [invoiceId] (including voided for audit history),
  /// sorted newest first.
  Future<List<Payment>> getPaymentsForInvoice(String invoiceId);

  /// Real-time stream of all payments allocated to [invoiceId].
  Stream<List<Payment>> watchPaymentsForInvoice(String invoiceId);

  /// Computes the total active (non-voided) amount paid for [invoiceId].
  Future<Money> getActiveAmountPaidForInvoice(String invoiceId);

  /// Real-time stream of the active amount paid for [invoiceId].
  Stream<Money> watchActiveAmountPaidForInvoice(String invoiceId);

  /// Returns true if [invoiceId] has any payment history (recorded or voided).
  Future<bool> hasAnyPaymentHistory(String invoiceId);
}
