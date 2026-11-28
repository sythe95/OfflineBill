import 'package:meta/meta.dart';
import 'package:offline_bill/core/money/money.dart';

/// An immutable value object representing item/service quantity in integer thousandths.
///
/// Principles from INVOICE_ENGINE.md:
/// - Stored internally as integer thousandths (`quantity_milli`).
/// - 1 whole unit = 1,000 milli-units.
/// - User input supports up to three fractional digits (e.g. `1.250` -> 1250).
/// - Reject more than three fractional digits rather than silently round input.
@immutable
class Quantity implements Comparable<Quantity> {
  const Quantity._(this.milliUnits);

  /// Creates a [Quantity] directly from integer milli-units.
  factory Quantity.fromMilli(int milliUnits) {
    if (milliUnits < 0) {
      throw ArgumentError.value(
        milliUnits,
        'milliUnits',
        'Quantity cannot be negative',
      );
    }
    return Quantity._(milliUnits);
  }

  /// Creates a [Quantity] from whole units and optional milli-units.
  factory Quantity.fromUnits(int units, [int milliUnits = 0]) {
    if (units < 0) {
      throw ArgumentError.value(units, 'units', 'Units cannot be negative');
    }
    if (milliUnits < 0 || milliUnits >= 1000) {
      throw ArgumentError.value(
        milliUnits,
        'milliUnits',
        'Milli-units must be between 0 and 999',
      );
    }
    final total = (BigInt.from(units) * BigInt.from(1000)) + BigInt.from(milliUnits);
    if (!total.isValidInt) {
      throw const OverflowException('Quantity exceeds integer bounds');
    }
    return Quantity._(total.toInt());
  }

  /// Internal quantity in thousandths (milli-units).
  final int milliUnits;

  /// Constant zero quantity.
  static const Quantity zero = Quantity._(0);

  /// Constant single unit quantity (1.000).
  static const Quantity one = Quantity._(1000);

  /// Parses a decimal string representation of quantity.
  ///
  /// Examples: `"1"`, `"1.5"`, `"1.250"`.
  /// Rejects input with more than 3 decimal digits or negative values.
  static Quantity parse(String source) {
    final parsed = tryParse(source);
    if (parsed == null) {
      throw FormatException(
        'Invalid quantity format or exceeds 3 decimal places: "$source"',
        source,
      );
    }
    return parsed;
  }

  /// Tries to parse a decimal string representation of quantity.
  /// Returns `null` if the format is invalid or has more than 3 decimal digits.
  static Quantity? tryParse(String source) {
    final trimmed = source.trim();
    if (trimmed.isEmpty) return null;
    if (trimmed.startsWith('-')) return null; // strictly non-negative

    final clean = trimmed.startsWith('+') ? trimmed.substring(1) : trimmed;
    final parts = clean.split('.');
    if (parts.length > 2) return null;

    final wholeStr = parts[0];
    if (wholeStr.isEmpty || !RegExp(r'^\d+$').hasMatch(wholeStr)) return null;

    int parsedMilli = 0;
    if (parts.length == 2) {
      final fracStr = parts[1];
      if (fracStr.length > 3) {
        // Reject more than three fractional digits
        return null;
      }
      if (!RegExp(r'^\d+$').hasMatch(fracStr)) return null;

      // Scale to thousandths
      if (fracStr.length == 1) {
        parsedMilli = int.parse(fracStr) * 100;
      } else if (fracStr.length == 2) {
        parsedMilli = int.parse(fracStr) * 10;
      } else {
        parsedMilli = int.parse(fracStr);
      }
    }

    try {
      final wholeBig = BigInt.parse(wholeStr);
      final totalBig = (wholeBig * BigInt.from(1000)) + BigInt.from(parsedMilli);
      if (!totalBig.isValidInt) return null;
      return Quantity._(totalBig.toInt());
    } on FormatException {
      return null;
    }
  }

  Quantity operator +(Quantity other) {
    final sum = BigInt.from(milliUnits) + BigInt.from(other.milliUnits);
    if (!sum.isValidInt) {
      throw const OverflowException('Quantity addition overflow');
    }
    return Quantity._(sum.toInt());
  }

  Quantity operator -(Quantity other) {
    final diff = BigInt.from(milliUnits) - BigInt.from(other.milliUnits);
    if (diff < BigInt.zero) {
      throw ArgumentError('Quantity subtraction would result in negative value');
    }
    return Quantity._(diff.toInt());
  }

  Quantity operator *(int multiplier) {
    if (multiplier < 0) {
      throw ArgumentError.value(multiplier, 'multiplier', 'Multiplier cannot be negative');
    }
    final product = BigInt.from(milliUnits) * BigInt.from(multiplier);
    if (!product.isValidInt) {
      throw const OverflowException('Quantity multiplication overflow');
    }
    return Quantity._(product.toInt());
  }

  bool get isZero => milliUnits == 0;
  bool get isPositive => milliUnits > 0;

  bool operator <(Quantity other) => milliUnits < other.milliUnits;
  bool operator <=(Quantity other) => milliUnits <= other.milliUnits;
  bool operator >(Quantity other) => milliUnits > other.milliUnits;
  bool operator >=(Quantity other) => milliUnits >= other.milliUnits;

  @override
  int compareTo(Quantity other) => milliUnits.compareTo(other.milliUnits);

  @override
  bool operator ==(Object other) =>
      identical(this, other) || other is Quantity && milliUnits == other.milliUnits;

  @override
  int get hashCode => milliUnits.hashCode;

  /// Returns normalized decimal representation with up to 3 decimal digits,
  /// trimming trailing zeros when reasonable (e.g. `"1"`, `"1.5"`, `"1.25"`).
  @override
  String toString() {
    final whole = milliUnits ~/ 1000;
    final frac = milliUnits % 1000;
    if (frac == 0) return whole.toString();

    var fracStr = frac.toString().padLeft(3, '0');
    // Trim trailing zeros
    while (fracStr.endsWith('0')) {
      fracStr = fracStr.substring(0, fracStr.length - 1);
    }
    return '$whole.$fracStr';
  }

  /// Returns standard 3-decimal place string representation e.g. `"1.250"`.
  String toExactString() {
    final whole = milliUnits ~/ 1000;
    final frac = (milliUnits % 1000).toString().padLeft(3, '0');
    return '$whole.$frac';
  }
}
