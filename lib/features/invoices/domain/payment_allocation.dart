import 'package:meta/meta.dart';
import 'package:offline_bill/core/errors/app_failure.dart';
import 'package:offline_bill/core/money/money.dart';

/// Represents a payment allocation input for invoice balance and payment status calculation.
///
/// In INVOICE_ENGINE.md and DATABASE_SCHEMA.md:
/// - Represents a manual receipt allocation to an invoice.
/// - Amount must be positive (> 0 paise).
/// - Voided allocations are retained for audit history but excluded from active paid totals.
@immutable
class PaymentAllocationInput {
  PaymentAllocationInput({
    required this.paymentId,
    required this.invoiceId,
    required this.amount,
    this.isVoided = false,
  }) {
    if (amount <= Money.zero) {
      throw ValidationFailure(
        message: 'Payment allocation amount must be positive (> 0): $amount',
        code: 'NON_POSITIVE_PAYMENT_AMOUNT',
      );
    }
  }

  final String paymentId;
  final String invoiceId;
  final Money amount;
  final bool isVoided;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is PaymentAllocationInput &&
          paymentId == other.paymentId &&
          invoiceId == other.invoiceId &&
          amount == other.amount &&
          isVoided == other.isVoided;

  @override
  int get hashCode => Object.hash(paymentId, invoiceId, amount, isVoided);

  @override
  String toString() =>
      'PaymentAllocationInput(paymentId: $paymentId, invoiceId: $invoiceId, amount: $amount, voided: $isVoided)';
}
