import 'package:flutter_test/flutter_test.dart';
import 'package:offline_bill/core/dates/app_date.dart';

void main() {
  group('AppDate', () {
    test('constructs correctly with year, month, and day', () {
      const date = AppDate(2026, 11, 20);
      expect(date.year, 2026);
      expect(date.month, 11);
      expect(date.day, 20);
      expect(date.toIsoDateString(), '2026-11-20');
      expect(date.toString(), '2026-11-20');
    });

    test('creates from DateTime correctly', () {
      final dt = DateTime(2026, 5, 4, 14, 30, 0);
      final date = AppDate.fromDateTime(dt);
      expect(date.year, 2026);
      expect(date.month, 5);
      expect(date.day, 4);
      expect(date.toIsoDateString(), '2026-05-04');
    });

    test('creates todayLocal and todayUtc', () {
      final local = AppDate.todayLocal();
      final utc = AppDate.todayUtc();
      expect(local.year, greaterThanOrEqualTo(2024));
      expect(utc.year, greaterThanOrEqualTo(2024));
    });

    group('parsing ISO-8601 strings', () {
      test('parses valid ISO dates', () {
        final date = AppDate.parse('2026-11-20');
        expect(date.year, 2026);
        expect(date.month, 11);
        expect(date.day, 20);

        final singleDigitPadded = AppDate.parse('2026-01-05');
        expect(singleDigitPadded.year, 2026);
        expect(singleDigitPadded.month, 1);
        expect(singleDigitPadded.day, 5);
      });

      test('rejects invalid ISO dates', () {
        expect(() => AppDate.parse('2026-13-01'), throwsFormatException);
        expect(() => AppDate.parse('2026-00-01'), throwsFormatException);
        expect(() => AppDate.parse('2026-11-32'), throwsFormatException);
        expect(() => AppDate.parse('2026-11-00'), throwsFormatException);
        expect(() => AppDate.parse('2026/11/20'), throwsFormatException);
        expect(() => AppDate.parse('invalid'), throwsFormatException);
        expect(AppDate.tryParse('2026-13-01'), isNull);
        expect(AppDate.tryParse('not-a-date'), isNull);
      });
    });

    group('comparison and equality', () {
      const earlier = AppDate(2026, 1, 15);
      const middle = AppDate(2026, 6, 1);
      const later = AppDate(2026, 11, 20);
      const middleDuplicate = AppDate(2026, 6, 1);

      test('isBefore and isAfter', () {
        expect(earlier.isBefore(middle), isTrue);
        expect(middle.isBefore(earlier), isFalse);
        expect(later.isAfter(middle), isTrue);
        expect(middle.isAfter(later), isFalse);
        expect(middle.isAtSameMomentAs(middleDuplicate), isTrue);
      });

      test('equality and hashCode', () {
        expect(middle, equals(middleDuplicate));
        expect(middle.hashCode, equals(middleDuplicate.hashCode));
        expect(middle, isNot(equals(earlier)));
      });

      test('compareTo orders dates chronologically', () {
        final list = [later, earlier, middle]..sort();
        expect(list, [earlier, middle, later]);
      });
    });
  });
}
