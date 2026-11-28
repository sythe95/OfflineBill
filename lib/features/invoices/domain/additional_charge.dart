import 'package:meta/meta.dart';
import 'package:offline_bill/core/errors/app_failure.dart';
import 'package:offline_bill/core/money/money.dart';

/// Immutable representation of a labeled additional charge.
///
/// Principles from INVOICE_ENGINE.md and DATABASE_SCHEMA.md:
/// - Each charge has a user-defined label (1–100 chars) and explicit amount.
/// - Amount must be non-negative integer paise.
/// - In MVP all charges are tax-free and added after discounts.
@immutable
class AdditionalCharge {
  AdditionalCharge({
    required this.id,
    required String label,
    required this.amount,
  }) : label = label.trim() {
    if (this.label.isEmpty) {
      throw const ValidationFailure(
        message: 'Additional charge label cannot be empty',
        code: 'EMPTY_CHARGE_LABEL',
      );
    }
    if (this.label.length > 100) {
      throw const ValidationFailure(
        message: 'Additional charge label cannot exceed 100 characters',
        code: 'CHARGE_LABEL_TOO_LONG',
      );
    }
    if (amount < Money.zero) {
      throw ValidationFailure(
        message: 'Additional charge amount cannot be negative: $amount',
        code: 'NEGATIVE_CHARGE_AMOUNT',
      );
    }
  }

  final String id;
  final String label;
  final Money amount;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AdditionalCharge &&
          id == other.id &&
          label == other.label &&
          amount == other.amount;

  @override
  int get hashCode => Object.hash(id, label, amount);

  @override
  String toString() => 'AdditionalCharge(id: $id, label: $label, amount: $amount)';
}
