import 'package:flutter_test/flutter_test.dart';
import 'package:offline_bill/core/logging/app_logger.dart';

void main() {
  group('AppLogger Redaction Tests', () {
    test('Redacts email addresses from log messages', () {
      const input = 'Customer contact email is john.doe@example.com for query';
      final sanitized = AppLogger.sanitize(input);
      expect(sanitized, isNot(contains('john.doe@example.com')));
      expect(sanitized, contains('[REDACTED_EMAIL]'));
    });

    test('Redacts phone numbers from log messages', () {
      const input = 'Call customer at 987-654-3210 regarding invoice balance';
      final sanitized = AppLogger.sanitize(input);
      expect(sanitized, isNot(contains('987-654-3210')));
      expect(sanitized, contains('[REDACTED_PHONE]'));
    });

    test('Redacts passwords and passphrases from log messages', () {
      const input = 'Backup unlock attempt with passphrase: SecretPassword123!';
      final sanitized = AppLogger.sanitize(input);
      expect(sanitized, isNot(contains('SecretPassword123!')));
      expect(sanitized, contains('[REDACTED_SECRET]'));
    });

    test('Leaves non-sensitive system diagnostics untouched', () {
      const input = 'Database migration completed to version 1 in 14ms';
      final sanitized = AppLogger.sanitize(input);
      expect(sanitized, equals(input));
    });
  });
}
