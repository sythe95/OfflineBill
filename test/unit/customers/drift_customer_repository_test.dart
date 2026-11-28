import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:offline_bill/database/app_database.dart';
import 'package:offline_bill/features/business_profile/data/drift_business_profile_repository.dart';
import 'package:offline_bill/features/business_profile/domain/business_profile.dart';
import 'package:offline_bill/features/customers/data/drift_customer_repository.dart';
import 'package:offline_bill/features/customers/domain/customer.dart';

void main() {
  late AppDatabase db;
  late DriftCustomerRepository repository;
  late DriftBusinessProfileRepository profileRepo;

  const bizId = 'biz-test-1';
  final now = DateTime.now().toUtc().millisecondsSinceEpoch;

  setUp(() async {
    db = AppDatabase(NativeDatabase.memory());
    repository = DriftCustomerRepository(db);
    profileRepo = DriftBusinessProfileRepository(db);

    // Create business profile first to satisfy foreign key constraint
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

  group('DriftCustomerRepository CRUD and Queries', () {
    test('createCustomer persists and getCustomerById retrieves record', () async {
      final customer = Customer(
        id: 'c-1',
        businessId: bizId,
        displayName: 'Acme Corp',
        phone: '+91 9988776655',
        email: 'acme@example.com',
        city: 'Bengaluru',
        createdAt: now,
        updatedAt: now,
      );

      await repository.createCustomer(customer);
      final retrieved = await repository.getCustomerById('c-1');

      expect(retrieved, isNotNull);
      expect(retrieved!.id, 'c-1');
      expect(retrieved.displayName, 'Acme Corp');
      expect(retrieved.phone, '+91 9988776655');
      expect(retrieved.email, 'acme@example.com');
      expect(retrieved.city, 'Bengaluru');
      expect(retrieved.isArchived, isFalse);
    });

    test('updateCustomer updates attributes and timestamp', () async {
      final customer = Customer(
        id: 'c-1',
        businessId: bizId,
        displayName: 'Initial Name',
        createdAt: now,
        updatedAt: now,
      );
      await repository.createCustomer(customer);

      final updated = customer.copyWith(
        displayName: 'Updated Name',
        phone: '1234567890',
        city: 'Mumbai',
        updatedAt: now + 5000,
      );
      await repository.updateCustomer(updated);

      final retrieved = await repository.getCustomerById('c-1');
      expect(retrieved!.displayName, 'Updated Name');
      expect(retrieved.phone, '1234567890');
      expect(retrieved.city, 'Mumbai');
      expect(retrieved.updatedAt, now + 5000);
    });

    test('archiveCustomer sets isArchived to true and unarchive sets to false', () async {
      final customer = Customer(
        id: 'c-1',
        businessId: bizId,
        displayName: 'Archive Me',
        createdAt: now,
        updatedAt: now,
      );
      await repository.createCustomer(customer);

      await repository.archiveCustomer('c-1');
      var retrieved = await repository.getCustomerById('c-1');
      expect(retrieved!.isArchived, isTrue);

      await repository.unarchiveCustomer('c-1');
      retrieved = await repository.getCustomerById('c-1');
      expect(retrieved!.isArchived, isFalse);
    });

    test('getCustomers filters archived customers by default and includes with flag', () async {
      final active = Customer(
        id: 'c-1',
        businessId: bizId,
        displayName: 'Active Customer',
        createdAt: now,
        updatedAt: now,
      );
      final archived = Customer(
        id: 'c-2',
        businessId: bizId,
        displayName: 'Archived Customer',
        isArchived: true,
        createdAt: now,
        updatedAt: now,
      );

      await repository.createCustomer(active);
      await repository.createCustomer(archived);

      final activeOnly = await repository.getCustomers(businessId: bizId);
      expect(activeOnly.length, 1);
      expect(activeOnly.first.displayName, 'Active Customer');

      final all = await repository.getCustomers(
        businessId: bizId,
        includeArchived: true,
      );
      expect(all.length, 2);
    });

    test('getCustomers orders results case-insensitively by displayName', () async {
      await repository.createCustomer(
        Customer(
          id: 'c-1',
          businessId: bizId,
          displayName: 'banana Corp',
          createdAt: now,
          updatedAt: now,
        ),
      );
      await repository.createCustomer(
        Customer(
          id: 'c-2',
          businessId: bizId,
          displayName: 'Apple Inc',
          createdAt: now,
          updatedAt: now,
        ),
      );
      await repository.createCustomer(
        Customer(
          id: 'c-3',
          businessId: bizId,
          displayName: 'cherry LLC',
          createdAt: now,
          updatedAt: now,
        ),
      );

      final list = await repository.getCustomers(businessId: bizId);
      expect(list.map((c) => c.displayName).toList(), [
        'Apple Inc',
        'banana Corp',
        'cherry LLC',
      ]);
    });

    test('searchQuery filters by name, phone, or email', () async {
      await repository.createCustomer(
        Customer(
          id: 'c-1',
          businessId: bizId,
          displayName: 'Rajesh Sharma',
          phone: '9845011223',
          email: 'rajesh@tech.in',
          createdAt: now,
          updatedAt: now,
        ),
      );
      await repository.createCustomer(
        Customer(
          id: 'c-2',
          businessId: bizId,
          displayName: 'Global Enterprises',
          phone: '9123456789',
          email: 'contact@global.com',
          createdAt: now,
          updatedAt: now,
        ),
      );

      // Search by partial name
      final byName = await repository.getCustomers(
        businessId: bizId,
        searchQuery: 'rajesh',
      );
      expect(byName.length, 1);
      expect(byName.first.displayName, 'Rajesh Sharma');

      // Search by phone
      final byPhone = await repository.getCustomers(
        businessId: bizId,
        searchQuery: '91234',
      );
      expect(byPhone.length, 1);
      expect(byPhone.first.displayName, 'Global Enterprises');

      // Search by email domain
      final byEmail = await repository.getCustomers(
        businessId: bizId,
        searchQuery: 'tech.in',
      );
      expect(byEmail.length, 1);
      expect(byEmail.first.displayName, 'Rajesh Sharma');
    });

    test('duplicate display names are allowed in repository', () async {
      await repository.createCustomer(
        Customer(
          id: 'c-1',
          businessId: bizId,
          displayName: 'Duplicate Name',
          createdAt: now,
          updatedAt: now,
        ),
      );
      await repository.createCustomer(
        Customer(
          id: 'c-2',
          businessId: bizId,
          displayName: 'Duplicate Name',
          createdAt: now,
          updatedAt: now,
        ),
      );

      final list = await repository.getCustomers(businessId: bizId);
      expect(list.length, 2);
    });

    test('hasDuplicateDisplayName checks existence case-insensitively and respects excludeId', () async {
      await repository.createCustomer(
        Customer(
          id: 'c-1',
          businessId: bizId,
          displayName: 'Unique Corp',
          createdAt: now,
          updatedAt: now,
        ),
      );

      // Case-insensitive match
      final exists = await repository.hasDuplicateDisplayName(
        businessId: bizId,
        displayName: 'unique corp',
      );
      expect(exists, isTrue);

      // Exclude self when editing
      final existsSelfExcluded = await repository.hasDuplicateDisplayName(
        businessId: bizId,
        displayName: 'Unique Corp',
        excludeCustomerId: 'c-1',
      );
      expect(existsSelfExcluded, isFalse);

      // Non-existing name
      final nonExisting = await repository.hasDuplicateDisplayName(
        businessId: bizId,
        displayName: 'Someone Else',
      );
      expect(nonExisting, isFalse);
    });

    test('watchCustomers emits updates on data change', () async {
      final stream = repository.watchCustomers(businessId: bizId);

      expect(
        stream,
        emitsInOrder([
          isEmpty,
          hasLength(1),
        ]),
      );

      await repository.createCustomer(
        Customer(
          id: 'c-1',
          businessId: bizId,
          displayName: 'Streaming Customer',
          createdAt: now,
          updatedAt: now,
        ),
      );
    });
  });
}
