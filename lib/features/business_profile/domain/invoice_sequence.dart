import 'package:meta/meta.dart';
import 'package:offline_bill/core/errors/app_failure.dart';

/// Represents the invoice numbering sequence for a business profile.
///
/// Follows DATABASE_SCHEMA.md:
/// - One sequence per business.
/// - Monotonically increasing counter with [nextValue] > 0.
@immutable
class InvoiceSequence {
  InvoiceSequence({
    required this.businessId,
    required this.nextValue,
    required this.updatedAt,
  }) {
    if (nextValue <= 0) {
      throw ValidationFailure(
        message: 'Sequence next value must be positive (> 0): $nextValue',
        code: 'INVALID_SEQUENCE_VALUE',
      );
    }
  }

  final String businessId;
  final int nextValue;
  final int updatedAt;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is InvoiceSequence &&
          businessId == other.businessId &&
          nextValue == other.nextValue &&
          updatedAt == other.updatedAt;

  @override
  int get hashCode => Object.hash(businessId, nextValue, updatedAt);

  @override
  String toString() =>
      'InvoiceSequence(businessId: $businessId, nextValue: $nextValue)';
}
