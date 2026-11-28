import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:offline_bill/features/business_profile/application/business_profile_providers.dart';
import 'package:offline_bill/features/business_profile/domain/business_profile.dart';
import 'package:offline_bill/features/customers/application/customer_providers.dart';
import 'package:offline_bill/features/customers/domain/customer.dart';
import 'package:offline_bill/features/customers/domain/customer_repository.dart';
import 'package:offline_bill/features/customers/presentation/customer_form_screen.dart';
import 'package:offline_bill/features/customers/presentation/customers_list_screen.dart';

class _MockCustomerRepository implements CustomerRepository {
  final List<Customer> customers = [];

  @override
  Future<Customer> createCustomer(Customer customer) async {
    customers.add(customer);
    return customer;
  }

  @override
  Future<void> updateCustomer(Customer customer) async {
    final idx = customers.indexWhere((c) => c.id == customer.id);
    if (idx != -1) {
      customers[idx] = customer;
    }
  }

  @override
  Future<void> archiveCustomer(String id) async {
    final idx = customers.indexWhere((c) => c.id == id);
    if (idx != -1) {
      customers[idx] = customers[idx].copyWith(isArchived: true);
    }
  }

  @override
  Future<void> unarchiveCustomer(String id) async {
    final idx = customers.indexWhere((c) => c.id == id);
    if (idx != -1) {
      customers[idx] = customers[idx].copyWith(isArchived: false);
    }
  }

  @override
  Future<Customer?> getCustomerById(String id) async {
    try {
      return customers.firstWhere((c) => c.id == id);
    } catch (_) {
      return null;
    }
  }

  @override
  Future<List<Customer>> getCustomers({
    required String businessId,
    bool includeArchived = false,
    String? searchQuery,
  }) async {
    return customers.where((c) {
      if (c.businessId != businessId) return false;
      if (!includeArchived && c.isArchived) return false;
      if (searchQuery != null && searchQuery.isNotEmpty) {
        return c.displayName.toLowerCase().contains(searchQuery.toLowerCase());
      }
      return true;
    }).toList();
  }

  @override
  Stream<List<Customer>> watchCustomers({
    required String businessId,
    bool includeArchived = false,
    String? searchQuery,
  }) {
    return Stream.value(
      customers.where((c) {
        if (c.businessId != businessId) return false;
        if (!includeArchived && c.isArchived) return false;
        if (searchQuery != null && searchQuery.isNotEmpty) {
          return c.displayName.toLowerCase().contains(searchQuery.toLowerCase());
        }
        return true;
      }).toList(),
    );
  }

  @override
  Future<bool> hasDuplicateDisplayName({
    required String businessId,
    required String displayName,
    String? excludeCustomerId,
  }) async {
    return customers.any(
      (c) =>
          c.businessId == businessId &&
          c.displayName.toLowerCase() == displayName.toLowerCase() &&
          c.id != excludeCustomerId,
    );
  }
}

void main() {
  group('Customers Screen Tests', () {
    late _MockCustomerRepository mockRepo;
    final now = DateTime.now().toUtc().millisecondsSinceEpoch;

    final testProfile = BusinessProfile(
      id: 'biz-1',
      businessName: 'My Agency',
      createdAt: now,
      updatedAt: now,
    );

    setUp(() {
      mockRepo = _MockCustomerRepository();
    });

    testWidgets('CustomersListScreen shows empty state when no customers exist', (tester) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            customerRepositoryProvider.overrideWithValue(mockRepo),
            businessProfileStreamProvider.overrideWith(
              (ref) => Stream.value(testProfile),
            ),
          ],
          child: const MaterialApp(
            home: CustomersListScreen(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Customers'), findsOneWidget);
      expect(find.text('No customers yet'), findsOneWidget);
      expect(find.text('Add Customer'), findsWidgets);
    });

    testWidgets('CustomersListScreen lists customers with details', (tester) async {
      mockRepo.customers.add(
        Customer(
          id: 'c-1',
          businessId: 'biz-1',
          displayName: 'Acme International',
          phone: '+91 9988776655',
          city: 'Bengaluru',
          createdAt: now,
          updatedAt: now,
        ),
      );

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            customerRepositoryProvider.overrideWithValue(mockRepo),
            businessProfileStreamProvider.overrideWith(
              (ref) => Stream.value(testProfile),
            ),
          ],
          child: const MaterialApp(
            home: CustomersListScreen(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Acme International'), findsOneWidget);
      expect(find.text('+91 9988776655 • Bengaluru'), findsOneWidget);
      expect(find.text('No customers yet'), findsNothing);
    });

    testWidgets('CustomerFormScreen validates required display name', (tester) async {
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            customerRepositoryProvider.overrideWithValue(mockRepo),
            businessProfileStreamProvider.overrideWith(
              (ref) => Stream.value(testProfile),
            ),
          ],
          child: const MaterialApp(
            home: CustomerFormScreen(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Tap save without filling name
      await tester.ensureVisible(find.text('Save Customer'));
      await tester.tap(find.text('Save Customer'));
      await tester.pumpAndSettle();

      expect(find.text('Customer name is required'), findsOneWidget);
      expect(mockRepo.customers, isEmpty);
    });

    testWidgets('CustomerFormScreen validates email format', (tester) async {
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            customerRepositoryProvider.overrideWithValue(mockRepo),
            businessProfileStreamProvider.overrideWith(
              (ref) => Stream.value(testProfile),
            ),
          ],
          child: const MaterialApp(
            home: CustomerFormScreen(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.enterText(
        find.widgetWithText(TextFormField, 'Customer Name *'),
        'Valid Name',
      );
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Email (optional)'),
        'invalid-email',
      );

      await tester.ensureVisible(find.text('Save Customer'));
      await tester.tap(find.text('Save Customer'));
      await tester.pumpAndSettle();

      expect(find.text('Enter a valid email address'), findsOneWidget);
      expect(mockRepo.customers, isEmpty);
    });

    testWidgets('CustomerFormScreen saves new customer successfully', (tester) async {
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            customerRepositoryProvider.overrideWithValue(mockRepo),
            businessProfileStreamProvider.overrideWith(
              (ref) => Stream.value(testProfile),
            ),
          ],
          child: const MaterialApp(
            home: CustomerFormScreen(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.enterText(
        find.widgetWithText(TextFormField, 'Customer Name *'),
        'Star Enterprises',
      );
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Phone (optional)'),
        '9876543210',
      );
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Email (optional)'),
        'contact@starenterprises.com',
      );

      await tester.ensureVisible(find.text('Save Customer'));
      await tester.tap(find.text('Save Customer'));
      await tester.pumpAndSettle();

      expect(mockRepo.customers.length, 1);
      expect(mockRepo.customers.first.displayName, 'Star Enterprises');
      expect(mockRepo.customers.first.phone, '9876543210');
      expect(mockRepo.customers.first.email, 'contact@starenterprises.com');
    });
  });
}
