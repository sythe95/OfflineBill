import 'package:flutter_test/flutter_test.dart';
import 'package:offline_bill/core/errors/app_failure.dart';
import 'package:offline_bill/features/business_profile/domain/business_profile.dart';

void main() {
  group('BusinessProfile Validation', () {
    test('creates valid profile successfully', () {
      final profile = BusinessProfile(
        id: 'bp-1',
        businessName: ' Acme Services ',
        phone: ' +91 9876543210 ',
        email: ' billing@acme.com ',
        invoicePrefix: ' inv ',
        createdAt: 1700000000000,
        updatedAt: 1700000000000,
      );

      expect(profile.businessName, 'Acme Services');
      expect(profile.phone, '+91 9876543210');
      expect(profile.email, 'billing@acme.com');
      expect(profile.invoicePrefix, 'INV');
      expect(profile.countryCode, 'IN');
      expect(profile.currencyCode, 'INR');
    });

    test('rejects empty or whitespace-only business name', () {
      expect(
        () => BusinessProfile(
          id: 'bp-1',
          businessName: '',
          createdAt: 1700000000000,
          updatedAt: 1700000000000,
        ),
        throwsA(
          isA<ValidationFailure>().having(
            (e) => e.code,
            'code',
            'EMPTY_BUSINESS_NAME',
          ),
        ),
      );

      expect(
        () => BusinessProfile(
          id: 'bp-1',
          businessName: '   ',
          createdAt: 1700000000000,
          updatedAt: 1700000000000,
        ),
        throwsA(isA<ValidationFailure>()),
      );
    });

    test('rejects business name longer than 200 characters', () {
      expect(
        () => BusinessProfile(
          id: 'bp-1',
          businessName: 'A' * 201,
          createdAt: 1700000000000,
          updatedAt: 1700000000000,
        ),
        throwsA(
          isA<ValidationFailure>().having(
            (e) => e.code,
            'code',
            'BUSINESS_NAME_TOO_LONG',
          ),
        ),
      );
    });

    test('validates email format when non-empty', () {
      expect(
        () => BusinessProfile(
          id: 'bp-1',
          businessName: 'Acme',
          email: 'invalid-email',
          createdAt: 1700000000000,
          updatedAt: 1700000000000,
        ),
        throwsA(
          isA<ValidationFailure>().having(
            (e) => e.code,
            'code',
            'INVALID_EMAIL_FORMAT',
          ),
        ),
      );

      // Null and empty emails are permitted
      final profileWithNull = BusinessProfile(
        id: 'bp-1',
        businessName: 'Acme',
        email: null,
        createdAt: 1700000000000,
        updatedAt: 1700000000000,
      );
      expect(profileWithNull.email, isNull);

      final profileWithEmpty = BusinessProfile(
        id: 'bp-1',
        businessName: 'Acme',
        email: '   ',
        createdAt: 1700000000000,
        updatedAt: 1700000000000,
      );
      expect(profileWithEmpty.email, '');
    });

    test('validates invoice prefix length and formatting', () {
      expect(
        () => BusinessProfile(
          id: 'bp-1',
          businessName: 'Acme',
          invoicePrefix: '',
          createdAt: 1700000000000,
          updatedAt: 1700000000000,
        ),
        throwsA(
          isA<ValidationFailure>().having(
            (e) => e.code,
            'code',
            'INVALID_INVOICE_PREFIX',
          ),
        ),
      );

      expect(
        () => BusinessProfile(
          id: 'bp-1',
          businessName: 'Acme',
          invoicePrefix: 'TOOLONGPREFIX13',
          createdAt: 1700000000000,
          updatedAt: 1700000000000,
        ),
        throwsA(isA<ValidationFailure>()),
      );
    });

    test('copyWith updates properties properly', () {
      final original = BusinessProfile(
        id: 'bp-1',
        businessName: 'Acme',
        invoicePrefix: 'INV',
        createdAt: 1700000000000,
        updatedAt: 1700000000000,
      );

      final updated = original.copyWith(
        businessName: 'Acme Corporation',
        phone: '1234567890',
        updatedAt: 1700000005000,
      );

      expect(updated.businessName, 'Acme Corporation');
      expect(updated.phone, '1234567890');
      expect(updated.invoicePrefix, 'INV');
      expect(updated.updatedAt, 1700000005000);
      expect(updated.createdAt, 1700000000000);
    });
  });
}
