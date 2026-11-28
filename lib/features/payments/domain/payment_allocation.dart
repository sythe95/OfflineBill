import 'package:meta/meta.dart';
import 'package:offline_bill/core/errors/app_failure.dart';
import 'package:offline_bill/core/money/money.dart';

/// Immutable domain entity representing a payment allocation to an invoice.
///
/// Follows DATABASE_SCHEMA.md:
/// - Links a payment receipt to an issued invoice.
/// - Amount must be positive (> 0 paise).
/// - P0 UI allocates each payment to exactly one invoice.
@immutable
class PaymentAllocation {
  PaymentAllocation({
    required this.id,
    required this.paymentId,
    required this.invoiceId,
    required this.amount,
    required this.createdAt,
  }) {
    if (id.trim().isEmpty) {
      throw const ValidationFailure(
        message: 'Allocation ID cannot be empty',
        code: 'EMPTY_ALLOCATION_ID',
      );
    }
    if (paymentId.trim().isEmpty) {
      throw const ValidationFailure(
        message: 'Payment ID cannot be empty',
        code: 'EMPTY_PAYMENT_ID',
      );
    }
    if (invoiceId.trim().isEmpty) {
      throw const ValidationFailure(
        message: 'Invoice ID cannot be empty',
        code: 'EMPTY_INVOICE_ID',
      );
    }
    if (amount <= Money.zero) {
      throw ValidationFailure(
        message: 'Allocation amount must be positive: $amount',
        code: 'NON_POSITIVE_ALLOCATION_AMOUNT',
      );
    }
  }

  final String id;
  final String paymentId;
  final String invoiceId;
  final Money amount;
  final int createdAt;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is PaymentAllocation &&
          runtimeType == other.runtimeType &&
          id == other.id &&
          paymentId == other.paymentId &&
          invoiceId == other.invoiceId &&
          amount == other.amount &&
          createdAt == other.createdAt;

  @override
  int get hashCode => Object.hash(id, paymentId, invoiceId, amount, createdAt);

  @override
  String toString() =>
      'PaymentAllocation(id: $id, paymentId: $paymentId, invoiceId: $invoiceId, amount: $amount)';
}
