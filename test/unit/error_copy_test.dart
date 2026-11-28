import 'package:flutter_test/flutter_test.dart';
import 'package:offline_bill/core/errors/app_failure.dart';
import 'package:offline_bill/core/errors/error_copy.dart';

void main() {
  group('userFriendlyErrorMessage', () {
    test('returns curated message directly for AppFailure subclasses', () {
      const validation = ValidationFailure(
        message: 'Invoice prefix cannot exceed 12 characters',
        code: 'PREFIX_TOO_LONG',
      );
      const auth = BackupAuthenticationFailure(
        message: 'Incorrect passphrase or modified backup archive.',
        code: 'INVALID_PASSPHRASE',
      );

      expect(
        userFriendlyErrorMessage(validation, fallback: 'Fallback'),
        equals('Invoice prefix cannot exceed 12 characters'),
      );
      expect(
        userFriendlyErrorMessage(auth, fallback: 'Fallback'),
        equals('Incorrect passphrase or modified backup archive.'),
      );
    });

    test('hides raw SQLite or technical exceptions behind calm fallback message', () {
      final rawSqlError = Exception(
        'SqliteException(787): FOREIGN KEY constraint failed while executing INSERT INTO invoices',
      );

      final result = userFriendlyErrorMessage(
        rawSqlError,
        fallback: 'Could not save invoice. Please check your entries and try again.',
        operation: 'SaveInvoice',
      );

      expect(
        result,
        equals('Could not save invoice. Please check your entries and try again.'),
      );
      expect(result, isNot(contains('SqliteException')));
      expect(result, isNot(contains('INSERT INTO')));
    });
  });
}
