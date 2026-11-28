import 'package:meta/meta.dart';
import 'package:offline_bill/core/errors/app_failure.dart';
import 'package:offline_bill/core/money/money.dart';

/// Supported discount types.
enum DiscountType {
  none,
  fixed,
  percent,
}

/// Immutable discount representation for line items or invoices.
///
/// Principles from INVOICE_ENGINE.md:
/// - Line and invoice discounts can each be none, fixed paise, or percentage basis points.
/// - Percentages are in `[0, 10000]` where 10,000 means 100.00% and 1,800 means 18.00%.
/// - Fixed discounts are in `[0, eligible base]`.
/// - Percentage discount is `roundHalfUp(gross × discountRateBps / 10000)`.
/// - Clamp is not allowed: validation rejects discount above gross / net.
@immutable
class Discount {
  const Discount.none()
      : type = DiscountType.none,
        fixedAmount = null,
        rateBps = null;

  factory Discount.fixed(Money amount) {
    if (amount < Money.zero) {
      throw ValidationFailure(
        message: 'Fixed discount cannot be negative: $amount',
        code: 'NEGATIVE_DISCOUNT',
      );
    }
    return Discount._(
      type: DiscountType.fixed,
      fixedAmount: amount,
      rateBps: null,
    );
  }

  factory Discount.percent(int rateBps) {
    if (rateBps < 0 || rateBps > 10000) {
      throw ValidationFailure(
        message:
            'Percentage discount basis points must be between 0 and 10000: $rateBps',
        code: 'INVALID_RATE_BPS',
      );
    }
    return Discount._(
      type: DiscountType.percent,
      fixedAmount: null,
      rateBps: rateBps,
    );
  }

  const Discount._({
    required this.type,
    this.fixedAmount,
    this.rateBps,
  });

  final DiscountType type;
  final Money? fixedAmount;
  final int? rateBps;

  bool get isNone => type == DiscountType.none;
  bool get isFixed => type == DiscountType.fixed;
  bool get isPercent => type == DiscountType.percent;

  /// Calculates applied discount on [base] amount in paise.
  ///
  /// Throws [ValidationFailure] if the calculated discount exceeds [base].
  Money calculateDiscount(Money base) {
    if (base < Money.zero) {
      throw ValidationFailure(
        message: 'Base amount cannot be negative: $base',
        code: 'NEGATIVE_BASE',
      );
    }

    switch (type) {
      case DiscountType.none:
        return Money.zero;

      case DiscountType.fixed:
        final fixed = fixedAmount ?? Money.zero;
        if (fixed > base) {
          throw ValidationFailure(
            message:
                'Fixed discount ($fixed) cannot exceed base amount ($base)',
            code: 'EXCESS_DISCOUNT',
          );
        }
        return fixed;

      case DiscountType.percent:
        final bps = rateBps ?? 0;
        if (bps == 0 || base.isZero) {
          return Money.zero;
        }
        final product = BigInt.from(base.paise) * BigInt.from(bps);
        final discountPaise = Money.roundHalfUp(product, BigInt.from(10000));
        final discount = Money.fromPaise(discountPaise);
        if (discount > base) {
          throw ValidationFailure(
            message:
                'Percentage discount ($discount) cannot exceed base amount ($base)',
            code: 'EXCESS_DISCOUNT',
          );
        }
        return discount;
    }
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Discount &&
          type == other.type &&
          fixedAmount == other.fixedAmount &&
          rateBps == other.rateBps;

  @override
  int get hashCode => Object.hash(type, fixedAmount, rateBps);

  @override
  String toString() {
    switch (type) {
      case DiscountType.none:
        return 'Discount.none';
      case DiscountType.fixed:
        return 'Discount.fixed($fixedAmount)';
      case DiscountType.percent:
        return 'Discount.percent($rateBps bps)';
    }
  }
}
