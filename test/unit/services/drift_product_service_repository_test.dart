import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:offline_bill/core/money/money.dart';
import 'package:offline_bill/database/app_database.dart';
import 'package:offline_bill/features/business_profile/data/drift_business_profile_repository.dart';
import 'package:offline_bill/features/business_profile/domain/business_profile.dart';
import 'package:offline_bill/features/services/data/drift_product_service_repository.dart';
import 'package:offline_bill/features/services/domain/product_service.dart';

void main() {
  late AppDatabase db;
  late DriftProductServiceRepository repository;
  late DriftBusinessProfileRepository profileRepo;

  const bizId = 'biz-test-1';
  final now = DateTime.now().toUtc().millisecondsSinceEpoch;

  setUp(() async {
    db = AppDatabase(NativeDatabase.memory());
    repository = DriftProductServiceRepository(db);
    profileRepo = DriftBusinessProfileRepository(db);

    await profileRepo.createProfile(
      BusinessProfile(
        id: bizId,
        businessName: 'Test Business',
        createdAt: now,
        updatedAt: now,
      ),
    );
  });

  tearDown(() async {
    await db.close();
  });

  group('DriftProductServiceRepository CRUD and Queries', () {
    test('createProductService persists and getProductServiceById retrieves record', () async {
      final item = ProductService(
        id: 's-1',
        businessId: bizId,
        name: 'Website Audit',
        description: 'Comprehensive SEO and performance audit',
        unitLabel: 'audit',
        defaultUnitPrice: Money.fromRupees(7500),
        createdAt: now,
        updatedAt: now,
      );

      await repository.createProductService(item);
      final retrieved = await repository.getProductServiceById('s-1');

      expect(retrieved, isNotNull);
      expect(retrieved!.id, 's-1');
      expect(retrieved.name, 'Website Audit');
      expect(retrieved.description, 'Comprehensive SEO and performance audit');
      expect(retrieved.unitLabel, 'audit');
      expect(retrieved.defaultUnitPrice, Money.fromRupees(7500));
      expect(retrieved.isArchived, isFalse);
    });

    test('updateProductService updates attributes and timestamp', () async {
      final item = ProductService(
        id: 's-1',
        businessId: bizId,
        name: 'Initial Name',
        defaultUnitPrice: Money.fromRupees(100),
        createdAt: now,
        updatedAt: now,
      );
      await repository.createProductService(item);

      final updated = item.copyWith(
        name: 'Updated Name',
        defaultUnitPrice: Money.fromRupees(200),
        unitLabel: 'hour',
        updatedAt: now + 2000,
      );
      await repository.updateProductService(updated);

      final retrieved = await repository.getProductServiceById('s-1');
      expect(retrieved!.name, 'Updated Name');
      expect(retrieved.defaultUnitPrice, Money.fromRupees(200));
      expect(retrieved.unitLabel, 'hour');
      expect(retrieved.updatedAt, now + 2000);
    });

    test('archive and unarchive toggles isArchived status', () async {
      final item = ProductService(
        id: 's-1',
        businessId: bizId,
        name: 'Deprecated Service',
        defaultUnitPrice: Money.fromRupees(50),
        createdAt: now,
        updatedAt: now,
      );
      await repository.createProductService(item);

      await repository.archiveProductService('s-1');
      var retrieved = await repository.getProductServiceById('s-1');
      expect(retrieved!.isArchived, isTrue);

      await repository.unarchiveProductService('s-1');
      retrieved = await repository.getProductServiceById('s-1');
      expect(retrieved!.isArchived, isFalse);
    });

    test('getProductServices filters archived by default and includes with flag', () async {
      await repository.createProductService(
        ProductService(
          id: 's-1',
          businessId: bizId,
          name: 'Active Service',
          defaultUnitPrice: Money.fromRupees(100),
          createdAt: now,
          updatedAt: now,
        ),
      );
      await repository.createProductService(
        ProductService(
          id: 's-2',
          businessId: bizId,
          name: 'Archived Service',
          defaultUnitPrice: Money.fromRupees(200),
          isArchived: true,
          createdAt: now,
          updatedAt: now,
        ),
      );

      final active = await repository.getProductServices(businessId: bizId);
      expect(active.length, 1);
      expect(active.first.name, 'Active Service');

      final all = await repository.getProductServices(
        businessId: bizId,
        includeArchived: true,
      );
      expect(all.length, 2);
    });

    test('getProductServices orders results case-insensitively by name', () async {
      await repository.createProductService(
        ProductService(
          id: 's-1',
          businessId: bizId,
          name: 'web design',
          defaultUnitPrice: Money.fromRupees(100),
          createdAt: now,
          updatedAt: now,
        ),
      );
      await repository.createProductService(
        ProductService(
          id: 's-2',
          businessId: bizId,
          name: 'App Development',
          defaultUnitPrice: Money.fromRupees(200),
          createdAt: now,
          updatedAt: now,
        ),
      );
      await repository.createProductService(
        ProductService(
          id: 's-3',
          businessId: bizId,
          name: 'consulting',
          defaultUnitPrice: Money.fromRupees(300),
          createdAt: now,
          updatedAt: now,
        ),
      );

      final list = await repository.getProductServices(businessId: bizId);
      expect(list.map((s) => s.name).toList(), [
        'App Development',
        'consulting',
        'web design',
      ]);
    });

    test('searchQuery filters by name or description', () async {
      await repository.createProductService(
        ProductService(
          id: 's-1',
          businessId: bizId,
          name: 'Logo Design',
          description: 'Vector brand assets and guidelines',
          defaultUnitPrice: Money.fromRupees(5000),
          createdAt: now,
          updatedAt: now,
        ),
      );
      await repository.createProductService(
        ProductService(
          id: 's-2',
          businessId: bizId,
          name: 'Social Media Management',
          description: 'Content calendar and monthly posting',
          defaultUnitPrice: Money.fromRupees(12000),
          createdAt: now,
          updatedAt: now,
        ),
      );

      // Search by partial name
      final byName = await repository.getProductServices(
        businessId: bizId,
        searchQuery: 'logo',
      );
      expect(byName.length, 1);
      expect(byName.first.name, 'Logo Design');

      // Search by description keyword
      final byDesc = await repository.getProductServices(
        businessId: bizId,
        searchQuery: 'calendar',
      );
      expect(byDesc.length, 1);
      expect(byDesc.first.name, 'Social Media Management');
    });

    test('hasDuplicateName checks existence case-insensitively and respects excludeId', () async {
      await repository.createProductService(
        ProductService(
          id: 's-1',
          businessId: bizId,
          name: 'Cloud Hosting',
          defaultUnitPrice: Money.fromRupees(1000),
          createdAt: now,
          updatedAt: now,
        ),
      );

      final exists = await repository.hasDuplicateName(
        businessId: bizId,
        name: 'cloud hosting',
      );
      expect(exists, isTrue);

      final existsSelfExcluded = await repository.hasDuplicateName(
        businessId: bizId,
        name: 'Cloud Hosting',
        excludeId: 's-1',
      );
      expect(existsSelfExcluded, isFalse);

      final nonExisting = await repository.hasDuplicateName(
        businessId: bizId,
        name: 'Database Backup',
      );
      expect(nonExisting, isFalse);
    });

    test('watchProductServices emits live updates on changes', () async {
      final stream = repository.watchProductServices(businessId: bizId);

      expect(
        stream,
        emitsInOrder([
          isEmpty,
          hasLength(1),
        ]),
      );

      await repository.createProductService(
        ProductService(
          id: 's-1',
          businessId: bizId,
          name: 'Live Streamed Service',
          defaultUnitPrice: Money.zero,
          createdAt: now,
          updatedAt: now,
        ),
      );
    });
  });
}
