import 'package:flutter_test/flutter_test.dart';
import 'package:offline_bill/core/money/money.dart';

void main() {
  group('Money', () {
    test('constructs from paise correctly', () {
      const zero = Money.fromPaise(0);
      expect(zero.paise, 0);
      expect(zero.isZero, isTrue);

      const amount = Money.fromPaise(1250);
      expect(amount.paise, 1250);
      expect(amount.isPositive, isTrue);
      expect(amount.isNegative, isFalse);

      const negative = Money.fromPaise(-500);
      expect(negative.paise, -500);
      expect(negative.isNegative, isTrue);
    });

    test('constructs from rupees and paise correctly', () {
      final amount = Money.fromRupees(100, 50);
      expect(amount.paise, 10050);

      final zeroPaise = Money.fromRupees(75);
      expect(zeroPaise.paise, 7500);

      final negative = Money.fromRupees(-20, 25);
      expect(negative.paise, -2025);

      expect(() => Money.fromRupees(10, 100), throwsArgumentError);
      expect(() => Money.fromRupees(10, -1), throwsArgumentError);
    });

    group('strict parsing', () {
      test('parses valid integer and decimal strings', () {
        expect(Money.parse('100').paise, 10000);
        expect(Money.parse('100.0').paise, 10000);
        expect(Money.parse('100.5').paise, 10050);
        expect(Money.parse('100.50').paise, 10050);
        expect(Money.parse('0.05').paise, 5);
        expect(Money.parse('0').paise, 0);
        expect(Money.parse('-25.00').paise, -2500);
        expect(Money.parse('+15.75').paise, 1575);
      });

      test('strictly rejects input with more than 2 decimal places', () {
        expect(() => Money.parse('10.125'), throwsFormatException);
        expect(() => Money.parse('0.001'), throwsFormatException);
        expect(() => Money.parse('100.999'), throwsFormatException);
        expect(Money.tryParse('10.125'), isNull);
        expect(Money.tryParse('0.001'), isNull);
      });

      test('rejects malformed inputs', () {
        expect(() => Money.parse(''), throwsFormatException);
        expect(() => Money.parse('   '), throwsFormatException);
        expect(() => Money.parse('abc'), throwsFormatException);
        expect(() => Money.parse('10.20.30'), throwsFormatException);
        expect(() => Money.parse('.5'), throwsFormatException);
        expect(() => Money.parse('--10'), throwsFormatException);
      });
    });

    group('half-up integer rounding: roundHalfUp(n / d)', () {
      test('half-up rounds ties upward for positive values', () {
        // 50.5 paise -> 51 paise (0.500 * 1.01 INR)
        expect(
          Money.roundHalfUp(BigInt.from(101), BigInt.from(2)),
          51,
        );

        // 50.4 paise -> 50 paise
        expect(
          Money.roundHalfUp(BigInt.from(252), BigInt.from(5)),
          50,
        );

        // 50.6 paise -> 51 paise
        expect(
          Money.roundHalfUp(BigInt.from(253), BigInt.from(5)),
          51,
        );

        // 50.0 exact -> 50 paise
        expect(
          Money.roundHalfUp(BigInt.from(100), BigInt.from(2)),
          50,
        );

        // Zero numerator
        expect(
          Money.roundHalfUp(BigInt.zero, BigInt.from(10)),
          0,
        );
      });

      test('validates non-negative numerator and positive denominator', () {
        expect(
          () => Money.roundHalfUp(BigInt.from(-1), BigInt.from(2)),
          throwsArgumentError,
        );
        expect(
          () => Money.roundHalfUp(BigInt.from(10), BigInt.zero),
          throwsArgumentError,
        );
        expect(
          () => Money.roundHalfUp(BigInt.from(10), BigInt.from(-2)),
          throwsArgumentError,
        );
      });
    });

    group('arithmetic', () {
      test('addition', () {
        const a = Money.fromPaise(1000);
        const b = Money.fromPaise(550);
        expect((a + b).paise, 1550);
      });

      test('subtraction', () {
        const a = Money.fromPaise(1000);
        const b = Money.fromPaise(400);
        expect((a - b).paise, 600);
      });

      test('negation', () {
        const a = Money.fromPaise(1000);
        expect((-a).paise, -1000);
      });

      test('multiplication', () {
        const a = Money.fromPaise(250);
        expect((a * 4).paise, 1000);
      });

      test('divideHalfUp', () {
        const a = Money.fromPaise(101);
        expect(a.divideHalfUp(2).paise, 51);

        const b = Money.fromPaise(100);
        expect(b.divideHalfUp(2).paise, 50);

        const negative = Money.fromPaise(-101);
        expect(negative.divideHalfUp(2).paise, -51);
      });
    });

    group('comparison and equality', () {
      test('implements value equality', () {
        expect(const Money.fromPaise(1000), equals(Money.fromRupees(10)));
        expect(
          const Money.fromPaise(1000).hashCode,
          equals(Money.fromRupees(10).hashCode),
        );
        expect(
          const Money.fromPaise(1000),
          isNot(equals(const Money.fromPaise(1001))),
        );
      });

      test('implements comparison operators', () {
        const low = Money.fromPaise(500);
        const high = Money.fromPaise(1000);

        expect(low < high, isTrue);
        expect(low <= high, isTrue);
        expect(high > low, isTrue);
        expect(high >= low, isTrue);
        expect(low.compareTo(high), isNegative);
        expect(high.compareTo(low), isPositive);
      });
    });

    group('formatting', () {
      test('toString formats standard 2-decimal representation', () {
        expect(const Money.fromPaise(10000).toString(), '100.00');
        expect(const Money.fromPaise(51).toString(), '0.51');
        expect(const Money.fromPaise(5).toString(), '0.05');
        expect(const Money.fromPaise(0).toString(), '0.00');
        expect(const Money.fromPaise(-2525).toString(), '-25.25');
      });

      test('format includes currency symbol', () {
        expect(const Money.fromPaise(10000).format(), '₹100.00');
        expect(const Money.fromPaise(51).format(), '₹0.51');
        expect(const Money.fromPaise(-2525).format(), '-₹25.25');
      });
    });
  });
}
