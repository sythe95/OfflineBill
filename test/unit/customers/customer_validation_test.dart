import 'package:flutter_test/flutter_test.dart';
import 'package:offline_bill/core/errors/app_failure.dart';
import 'package:offline_bill/features/customers/domain/customer.dart';

void main() {
  group('Customer Domain Entity and Validation Tests', () {
    final now = DateTime.now().toUtc().millisecondsSinceEpoch;

    test('valid customer constructs successfully with trimmed fields', () {
      final customer = Customer(
        id: 'cust-1',
        businessId: 'biz-1',
        displayName: '  Acme Corp  ',
        phone: ' +91 9876543210 ',
        email: ' billing@acme.com ',
        addressLine1: ' 123 Main St ',
        addressLine2: ' Suite 400 ',
        city: ' Metropolis ',
        stateRegion: ' State ',
        postalCode: ' 560001 ',
        countryCode: ' IN ',
        notes: ' Important customer ',
        isArchived: false,
        createdAt: now,
        updatedAt: now,
      );

      expect(customer.displayName, 'Acme Corp');
      expect(customer.phone, '+91 9876543210');
      expect(customer.email, 'billing@acme.com');
      expect(customer.addressLine1, '123 Main St');
      expect(customer.addressLine2, 'Suite 400');
      expect(customer.city, 'Metropolis');
      expect(customer.stateRegion, 'State');
      expect(customer.postalCode, '560001');
      expect(customer.countryCode, 'IN');
      expect(customer.notes, 'Important customer');
      expect(customer.isArchived, isFalse);
    });

    test('rejects empty or whitespace-only display name', () {
      expect(
        () => Customer(
          id: 'cust-1',
          businessId: 'biz-1',
          displayName: '   ',
          createdAt: now,
          updatedAt: now,
        ),
        throwsA(
          isA<ValidationFailure>().having(
            (e) => e.code,
            'code',
            'EMPTY_CUSTOMER_NAME',
          ),
        ),
      );
    });

    test('rejects display name exceeding 200 characters', () {
      expect(
        () => Customer(
          id: 'cust-1',
          businessId: 'biz-1',
          displayName: 'A' * 201,
          createdAt: now,
          updatedAt: now,
        ),
        throwsA(
          isA<ValidationFailure>().having(
            (e) => e.code,
            'code',
            'CUSTOMER_NAME_TOO_LONG',
          ),
        ),
      );
    });

    test('rejects invalid email format when provided', () {
      expect(
        () => Customer(
          id: 'cust-1',
          businessId: 'biz-1',
          displayName: 'Acme',
          email: 'not-an-email',
          createdAt: now,
          updatedAt: now,
        ),
        throwsA(
          isA<ValidationFailure>().having(
            (e) => e.code,
            'code',
            'INVALID_EMAIL_FORMAT',
          ),
        ),
      );
    });

    test('accepts null or whitespace-only email as null', () {
      final customer = Customer(
        id: 'cust-1',
        businessId: 'biz-1',
        displayName: 'Acme',
        email: '   ',
        createdAt: now,
        updatedAt: now,
      );

      expect(customer.email, isNull);
    });

    test('copyWith updates properties properly', () {
      final customer = Customer(
        id: 'cust-1',
        businessId: 'biz-1',
        displayName: 'Acme Corp',
        createdAt: now,
        updatedAt: now,
      );

      final updated = customer.copyWith(
        displayName: 'Acme Global',
        isArchived: true,
        updatedAt: now + 1000,
      );

      expect(updated.displayName, 'Acme Global');
      expect(updated.isArchived, isTrue);
      expect(updated.updatedAt, now + 1000);
      expect(updated.id, customer.id);
      expect(updated.businessId, customer.businessId);
    });

    test('equality and hashCode support value semantics', () {
      final c1 = Customer(
        id: 'cust-1',
        businessId: 'biz-1',
        displayName: 'Acme',
        createdAt: now,
        updatedAt: now,
      );
      final c2 = Customer(
        id: 'cust-1',
        businessId: 'biz-1',
        displayName: 'Acme',
        createdAt: now,
        updatedAt: now,
      );

      expect(c1, equals(c2));
      expect(c1.hashCode, equals(c2.hashCode));
    });
  });
}
