import 'package:flutter_test/flutter_test.dart';
import 'package:offline_bill/core/quantity/quantity.dart';

void main() {
  group('Quantity', () {
    test('constructs from milli-units correctly', () {
      final q = Quantity.fromMilli(1250);
      expect(q.milliUnits, 1250);
      expect(q.isPositive, isTrue);
      expect(q.isZero, isFalse);

      expect(Quantity.zero.milliUnits, 0);
      expect(Quantity.zero.isZero, isTrue);

      expect(Quantity.one.milliUnits, 1000);

      expect(() => Quantity.fromMilli(-1), throwsArgumentError);
    });

    test('constructs from units and milli-units correctly', () {
      final q = Quantity.fromUnits(2, 500);
      expect(q.milliUnits, 2500);

      final wholeOnly = Quantity.fromUnits(5);
      expect(wholeOnly.milliUnits, 5000);

      expect(() => Quantity.fromUnits(-1), throwsArgumentError);
      expect(() => Quantity.fromUnits(1, -1), throwsArgumentError);
      expect(() => Quantity.fromUnits(1, 1000), throwsArgumentError);
    });

    group('strict parsing', () {
      test('parses valid quantity strings', () {
        expect(Quantity.parse('1').milliUnits, 1000);
        expect(Quantity.parse('1.0').milliUnits, 1000);
        expect(Quantity.parse('1.5').milliUnits, 1500);
        expect(Quantity.parse('1.25').milliUnits, 1250);
        expect(Quantity.parse('1.250').milliUnits, 1250);
        expect(Quantity.parse('0.5').milliUnits, 500);
        expect(Quantity.parse('0.500').milliUnits, 500);
        expect(Quantity.parse('0.001').milliUnits, 1);
        expect(Quantity.parse('0').milliUnits, 0);
      });

      test('strictly rejects input with more than 3 decimal digits', () {
        expect(() => Quantity.parse('1.2345'), throwsFormatException);
        expect(() => Quantity.parse('0.0001'), throwsFormatException);
        expect(Quantity.tryParse('1.2345'), isNull);
        expect(Quantity.tryParse('0.0001'), isNull);
      });

      test('rejects negative numbers and invalid strings', () {
        expect(() => Quantity.parse('-1'), throwsFormatException);
        expect(() => Quantity.parse('-0.500'), throwsFormatException);
        expect(() => Quantity.parse(''), throwsFormatException);
        expect(() => Quantity.parse('   '), throwsFormatException);
        expect(() => Quantity.parse('abc'), throwsFormatException);
        expect(() => Quantity.parse('.5'), throwsFormatException);
        expect(() => Quantity.parse('1.2.3'), throwsFormatException);
      });
    });

    group('arithmetic', () {
      test('addition', () {
        final a = Quantity.fromMilli(1250);
        final b = Quantity.fromMilli(750);
        expect((a + b).milliUnits, 2000);
      });

      test('subtraction', () {
        final a = Quantity.fromMilli(2000);
        final b = Quantity.fromMilli(750);
        expect((a - b).milliUnits, 1250);

        // Subtraction below zero throws ArgumentError
        expect(() => b - a, throwsArgumentError);
      });

      test('multiplication', () {
        final a = Quantity.fromMilli(500);
        expect((a * 3).milliUnits, 1500);
        expect(() => a * -1, throwsArgumentError);
      });
    });

    group('comparison and equality', () {
      test('implements value equality', () {
        expect(Quantity.fromMilli(1000), equals(Quantity.fromUnits(1)));
        expect(
          Quantity.fromMilli(1000).hashCode,
          equals(Quantity.fromUnits(1).hashCode),
        );
        expect(Quantity.fromMilli(1000), isNot(equals(Quantity.fromMilli(1001))));
      });

      test('implements comparison operators', () {
        final low = Quantity.fromMilli(500);
        final high = Quantity.fromMilli(1000);

        expect(low < high, isTrue);
        expect(low <= high, isTrue);
        expect(high > low, isTrue);
        expect(high >= low, isTrue);
        expect(low.compareTo(high), isNegative);
        expect(high.compareTo(low), isPositive);
      });
    });

    group('formatting', () {
      test('toString formats trimmed decimal', () {
        expect(Quantity.fromMilli(1000).toString(), '1');
        expect(Quantity.fromMilli(1500).toString(), '1.5');
        expect(Quantity.fromMilli(1250).toString(), '1.25');
        expect(Quantity.fromMilli(1005).toString(), '1.005');
        expect(Quantity.fromMilli(0).toString(), '0');
      });

      test('toExactString formats 3 decimal digits', () {
        expect(Quantity.fromMilli(1000).toExactString(), '1.000');
        expect(Quantity.fromMilli(1500).toExactString(), '1.500');
        expect(Quantity.fromMilli(1250).toExactString(), '1.250');
        expect(Quantity.fromMilli(500).toExactString(), '0.500');
        expect(Quantity.fromMilli(0).toExactString(), '0.000');
      });
    });
  });
}
