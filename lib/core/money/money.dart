import 'package:meta/meta.dart';

/// An immutable value object representing monetary amounts in integer paise.
///
/// Principles from INVOICE_ENGINE.md:
/// - Stored internally as a signed 64-bit integer paise.
/// - Never uses floating-point numbers (`double`) for calculations.
/// - Parsing strictly rejects more than two fractional digits.
/// - Uses checked integer arithmetic to prevent overflow.
@immutable
class Money implements Comparable<Money> {
  const Money._(this.paise);

  /// Creates a [Money] instance directly from integer paise.
  const Money.fromPaise(int paise) : this._(paise);

  /// Creates a [Money] instance from whole rupees and optional paise.
  factory Money.fromRupees(int rupees, [int paise = 0]) {
    if (paise < 0 || paise >= 100) {
      throw ArgumentError.value(
        paise,
        'paise',
        'Paise component must be between 0 and 99',
      );
    }
    final totalPaise = (BigInt.from(rupees) * BigInt.from(100)) +
        BigInt.from(rupees >= 0 ? paise : -paise);
    if (!totalPaise.isValidInt) {
      throw const OverflowException('Rupees value exceeds 64-bit integer bounds');
    }
    return Money._(totalPaise.toInt());
  }

  /// Internal amount in integer paise.
  final int paise;

  /// Constant zero money.
  static const Money zero = Money._(0);

  /// Parses a decimal string representation of currency.
  ///
  /// Examples of valid input: `"100"`, `"100.5"`, `"100.50"`, `"-25.00"`.
  /// Rejects input with more than 2 decimal places (e.g. `"10.125"` throws [FormatException]).
  static Money parse(String source) {
    final parsed = tryParse(source);
    if (parsed == null) {
      throw FormatException(
        'Invalid currency format or exceeds 2 decimal places: "$source"',
        source,
      );
    }
    return parsed;
  }

  /// Tries to parse a decimal string representation of currency.
  /// Returns `null` if the format is invalid or has more than 2 decimal digits.
  static Money? tryParse(String source) {
    final trimmed = source.trim();
    if (trimmed.isEmpty) return null;

    final isNegative = trimmed.startsWith('-');
    final clean = (isNegative || trimmed.startsWith('+'))
        ? trimmed.substring(1)
        : trimmed;

    final parts = clean.split('.');
    if (parts.length > 2) return null;

    final wholeStr = parts[0];
    if (wholeStr.isEmpty || !RegExp(r'^\d+$').hasMatch(wholeStr)) return null;

    int parsedPaise = 0;
    if (parts.length == 2) {
      final fracStr = parts[1];
      if (fracStr.length > 2) {
        // Strict requirement: reject more than two fractional digits
        return null;
      }
      if (!RegExp(r'^\d+$').hasMatch(fracStr)) return null;

      if (fracStr.length == 1) {
        parsedPaise = int.parse(fracStr) * 10;
      } else {
        parsedPaise = int.parse(fracStr);
      }
    }

    try {
      final wholeBig = BigInt.parse(wholeStr);
      final totalBig = (wholeBig * BigInt.from(100)) + BigInt.from(parsedPaise);
      final finalBig = isNegative ? -totalBig : totalBig;

      if (!finalBig.isValidInt) return null;
      return Money._(finalBig.toInt());
    } on FormatException {
      return null;
    }
  }

  /// Performs half-up integer division: `roundHalfUp(n / d) = floor((2*n + d) / (2*d))`.
  /// For nonnegative n and d > 0.
  static int roundHalfUp(BigInt n, BigInt d) {
    if (d <= BigInt.zero) {
      throw ArgumentError.value(d, 'd', 'Denominator must be positive');
    }
    if (n < BigInt.zero) {
      throw ArgumentError.value(n, 'n', 'Numerator must be non-negative');
    }
    final two = BigInt.from(2);
    final result = ((two * n) + d) ~/ (two * d);
    if (!result.isValidInt) {
      throw const OverflowException('Division result exceeds integer range');
    }
    return result.toInt();
  }

  Money operator +(Money other) {
    final sum = BigInt.from(paise) + BigInt.from(other.paise);
    if (!sum.isValidInt) {
      throw const OverflowException('Money addition overflow');
    }
    return Money._(sum.toInt());
  }

  Money operator -(Money other) {
    final diff = BigInt.from(paise) - BigInt.from(other.paise);
    if (!diff.isValidInt) {
      throw const OverflowException('Money subtraction overflow');
    }
    return Money._(diff.toInt());
  }

  Money operator -() {
    final negated = -BigInt.from(paise);
    if (!negated.isValidInt) {
      throw const OverflowException('Money negation overflow');
    }
    return Money._(negated.toInt());
  }

  Money operator *(int multiplier) {
    final product = BigInt.from(paise) * BigInt.from(multiplier);
    if (!product.isValidInt) {
      throw const OverflowException('Money multiplication overflow');
    }
    return Money._(product.toInt());
  }

  /// Divides this amount by [divisor] using half-up rounding.
  Money divideHalfUp(int divisor) {
    if (divisor == 0) throw ArgumentError('Division by zero');
    final isNeg = (paise < 0) ^ (divisor < 0);
    final absN = BigInt.from(paise.abs());
    final absD = BigInt.from(divisor.abs());
    final rounded = roundHalfUp(absN, absD);
    return Money._(isNeg ? -rounded : rounded);
  }

  bool get isZero => paise == 0;
  bool get isPositive => paise > 0;
  bool get isNegative => paise < 0;

  Money abs() => paise < 0 ? -this : this;

  bool operator <(Money other) => paise < other.paise;
  bool operator <=(Money other) => paise <= other.paise;
  bool operator >(Money other) => paise > other.paise;
  bool operator >=(Money other) => paise >= other.paise;

  @override
  int compareTo(Money other) => paise.compareTo(other.paise);

  @override
  bool operator ==(Object other) =>
      identical(this, other) || other is Money && paise == other.paise;

  @override
  int get hashCode => paise.hashCode;

  /// Returns standard decimal representation e.g. `"100.00"`, `"-50.25"`.
  @override
  String toString() {
    final isNeg = paise < 0;
    final absPaise = paise.abs();
    final whole = absPaise ~/ 100;
    final frac = (absPaise % 100).toString().padLeft(2, '0');
    return '${isNeg ? '-' : ''}$whole.$frac';
  }

  /// Formats with a currency symbol e.g. `"₹100.00"`, `"-₹50.25"`.
  String format({String currencySymbol = '₹'}) {
    final isNeg = paise < 0;
    final absPaise = paise.abs();
    final whole = absPaise ~/ 100;
    final frac = (absPaise % 100).toString().padLeft(2, '0');
    return '${isNeg ? '-' : ''}$currencySymbol$whole.$frac';
  }
}

/// Thrown when an integer calculation exceeds supported 64-bit integer range.
class OverflowException implements Exception {
  const OverflowException(this.message);
  final String message;

  @override
  String toString() => 'OverflowException: $message';
}
