import 'package:flutter_test/flutter_test.dart';
import 'package:offline_bill/core/errors/app_failure.dart';
import 'package:offline_bill/core/money/money.dart';
import 'package:offline_bill/features/services/domain/product_service.dart';

void main() {
  group('ProductService Domain Entity and Validation Tests', () {
    final now = DateTime.now().toUtc().millisecondsSinceEpoch;

    test('valid service constructs successfully with trimmed fields and default unit', () {
      final service = ProductService(
        id: 's-1',
        businessId: 'biz-1',
        name: '  Website Development  ',
        description: '  Full-stack web application development  ',
        unitLabel: '  project  ',
        defaultUnitPrice: Money.fromRupees(25000),
        createdAt: now,
        updatedAt: now,
      );

      expect(service.name, 'Website Development');
      expect(service.description, 'Full-stack web application development');
      expect(service.unitLabel, 'project');
      expect(service.defaultUnitPrice, Money.fromRupees(25000));
      expect(service.kind, 'service');
      expect(service.isArchived, isFalse);
    });

    test('defaults unitLabel to "service" when empty or blank', () {
      final service = ProductService(
        id: 's-1',
        businessId: 'biz-1',
        name: 'Consulting',
        unitLabel: '   ',
        defaultUnitPrice: Money.zero,
        createdAt: now,
        updatedAt: now,
      );

      expect(service.unitLabel, 'service');
    });

    test('rejects empty or whitespace-only name', () {
      expect(
        () => ProductService(
          id: 's-1',
          businessId: 'biz-1',
          name: '   ',
          defaultUnitPrice: Money.zero,
          createdAt: now,
          updatedAt: now,
        ),
        throwsA(
          isA<ValidationFailure>().having(
            (e) => e.code,
            'code',
            'EMPTY_SERVICE_NAME',
          ),
        ),
      );
    });

    test('rejects name exceeding 200 characters', () {
      expect(
        () => ProductService(
          id: 's-1',
          businessId: 'biz-1',
          name: 'S' * 201,
          defaultUnitPrice: Money.zero,
          createdAt: now,
          updatedAt: now,
        ),
        throwsA(
          isA<ValidationFailure>().having(
            (e) => e.code,
            'code',
            'SERVICE_NAME_TOO_LONG',
          ),
        ),
      );
    });

    test('rejects negative default unit price', () {
      expect(
        () => ProductService(
          id: 's-1',
          businessId: 'biz-1',
          name: 'Invalid Price Service',
          defaultUnitPrice: const Money.fromPaise(-100),
          createdAt: now,
          updatedAt: now,
        ),
        throwsA(
          isA<ValidationFailure>().having(
            (e) => e.code,
            'code',
            'NEGATIVE_UNIT_PRICE',
          ),
        ),
      );
    });

    test('accepts zero default unit price', () {
      final service = ProductService(
        id: 's-1',
        businessId: 'biz-1',
        name: 'Complimentary Audit',
        defaultUnitPrice: Money.zero,
        createdAt: now,
        updatedAt: now,
      );

      expect(service.defaultUnitPrice, Money.zero);
    });

    test('rejects invalid catalogue kind', () {
      expect(
        () => ProductService(
          id: 's-1',
          businessId: 'biz-1',
          name: 'Custom',
          defaultUnitPrice: Money.zero,
          kind: 'subscription',
          createdAt: now,
          updatedAt: now,
        ),
        throwsA(
          isA<ValidationFailure>().having(
            (e) => e.code,
            'code',
            'INVALID_CATALOGUE_KIND',
          ),
        ),
      );
    });

    test('copyWith updates properties properly', () {
      final service = ProductService(
        id: 's-1',
        businessId: 'biz-1',
        name: 'Initial Name',
        defaultUnitPrice: Money.fromRupees(100),
        createdAt: now,
        updatedAt: now,
      );

      final updated = service.copyWith(
        name: 'Updated Name',
        defaultUnitPrice: Money.fromRupees(150),
        isArchived: true,
        updatedAt: now + 500,
      );

      expect(updated.name, 'Updated Name');
      expect(updated.defaultUnitPrice, Money.fromRupees(150));
      expect(updated.isArchived, isTrue);
      expect(updated.updatedAt, now + 500);
      expect(updated.id, service.id);
    });

    test('equality and hashCode support value semantics', () {
      final s1 = ProductService(
        id: 's-1',
        businessId: 'biz-1',
        name: 'Service',
        defaultUnitPrice: Money.fromRupees(500),
        createdAt: now,
        updatedAt: now,
      );
      final s2 = ProductService(
        id: 's-1',
        businessId: 'biz-1',
        name: 'Service',
        defaultUnitPrice: Money.fromRupees(500),
        createdAt: now,
        updatedAt: now,
      );

      expect(s1, equals(s2));
      expect(s1.hashCode, equals(s2.hashCode));
    });
  });
}
