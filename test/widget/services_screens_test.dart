import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:offline_bill/core/money/money.dart';
import 'package:offline_bill/features/business_profile/application/business_profile_providers.dart';
import 'package:offline_bill/features/business_profile/domain/business_profile.dart';
import 'package:offline_bill/features/services/application/service_providers.dart';
import 'package:offline_bill/features/services/domain/product_service.dart';
import 'package:offline_bill/features/services/domain/product_service_repository.dart';
import 'package:offline_bill/features/services/presentation/service_form_screen.dart';
import 'package:offline_bill/features/services/presentation/services_list_screen.dart';

class _MockProductServiceRepository implements ProductServiceRepository {
  final List<ProductService> services = [];

  @override
  Future<ProductService> createProductService(ProductService item) async {
    services.add(item);
    return item;
  }

  @override
  Future<void> updateProductService(ProductService item) async {
    final idx = services.indexWhere((s) => s.id == item.id);
    if (idx != -1) {
      services[idx] = item;
    }
  }

  @override
  Future<void> archiveProductService(String id) async {
    final idx = services.indexWhere((s) => s.id == id);
    if (idx != -1) {
      services[idx] = services[idx].copyWith(isArchived: true);
    }
  }

  @override
  Future<void> unarchiveProductService(String id) async {
    final idx = services.indexWhere((s) => s.id == id);
    if (idx != -1) {
      services[idx] = services[idx].copyWith(isArchived: false);
    }
  }

  @override
  Future<ProductService?> getProductServiceById(String id) async {
    try {
      return services.firstWhere((s) => s.id == id);
    } catch (_) {
      return null;
    }
  }

  @override
  Future<List<ProductService>> getProductServices({
    required String businessId,
    bool includeArchived = false,
    String? searchQuery,
  }) async {
    return services.where((s) {
      if (s.businessId != businessId) return false;
      if (!includeArchived && s.isArchived) return false;
      if (searchQuery != null && searchQuery.isNotEmpty) {
        return s.name.toLowerCase().contains(searchQuery.toLowerCase());
      }
      return true;
    }).toList();
  }

  @override
  Stream<List<ProductService>> watchProductServices({
    required String businessId,
    bool includeArchived = false,
    String? searchQuery,
  }) {
    return Stream.value(
      services.where((s) {
        if (s.businessId != businessId) return false;
        if (!includeArchived && s.isArchived) return false;
        if (searchQuery != null && searchQuery.isNotEmpty) {
          return s.name.toLowerCase().contains(searchQuery.toLowerCase());
        }
        return true;
      }).toList(),
    );
  }

  @override
  Future<bool> hasDuplicateName({
    required String businessId,
    required String name,
    String? excludeId,
  }) async {
    return services.any(
      (s) =>
          s.businessId == businessId &&
          s.name.toLowerCase() == name.toLowerCase() &&
          s.id != excludeId,
    );
  }
}

void main() {
  group('Services Screen Tests', () {
    late _MockProductServiceRepository mockRepo;
    final now = DateTime.now().toUtc().millisecondsSinceEpoch;

    final testProfile = BusinessProfile(
      id: 'biz-1',
      businessName: 'My Agency',
      createdAt: now,
      updatedAt: now,
    );

    setUp(() {
      mockRepo = _MockProductServiceRepository();
    });

    testWidgets('ServicesListScreen shows empty state when no services exist', (tester) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            productServiceRepositoryProvider.overrideWithValue(mockRepo),
            businessProfileStreamProvider.overrideWith(
              (ref) => Stream.value(testProfile),
            ),
          ],
          child: const MaterialApp(
            home: ServicesListScreen(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Items'), findsOneWidget);
      expect(find.text('No items yet'), findsOneWidget);
      expect(find.text('Add Item'), findsWidgets);
    });

    testWidgets('ServicesListScreen lists services with details and rates', (tester) async {
      mockRepo.services.add(
        ProductService(
          id: 's-1',
          businessId: 'biz-1',
          name: 'SEO Consultation',
          description: 'Search engine optimization audit and strategy',
          unitLabel: 'session',
          defaultUnitPrice: Money.fromRupees(4500),
          createdAt: now,
          updatedAt: now,
        ),
      );

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            productServiceRepositoryProvider.overrideWithValue(mockRepo),
            businessProfileStreamProvider.overrideWith(
              (ref) => Stream.value(testProfile),
            ),
          ],
          child: const MaterialApp(
            home: ServicesListScreen(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('SEO Consultation'), findsOneWidget);
      expect(find.text('session • Search engine optimization audit and strategy'), findsOneWidget);
      expect(find.text('₹4500.00'), findsOneWidget);
      expect(find.text('No items yet'), findsNothing);
    });

    testWidgets('ServiceFormScreen validates required service name', (tester) async {
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            productServiceRepositoryProvider.overrideWithValue(mockRepo),
            businessProfileStreamProvider.overrideWith(
              (ref) => Stream.value(testProfile),
            ),
          ],
          child: const MaterialApp(
            home: ServiceFormScreen(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.ensureVisible(find.text('Save Item'));
      await tester.tap(find.text('Save Item'));
      await tester.pumpAndSettle();

      expect(find.text('Item name is required'), findsOneWidget);
      expect(mockRepo.services, isEmpty);
    });

    testWidgets('ServiceFormScreen validates invalid rate', (tester) async {
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            productServiceRepositoryProvider.overrideWithValue(mockRepo),
            businessProfileStreamProvider.overrideWith(
              (ref) => Stream.value(testProfile),
            ),
          ],
          child: const MaterialApp(
            home: ServiceFormScreen(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.enterText(
        find.widgetWithText(TextFormField, 'Item Name *'),
        'Web Design',
      );
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Default Rate (₹) *'),
        'invalid-rate',
      );

      await tester.ensureVisible(find.text('Save Item'));
      await tester.tap(find.text('Save Item'));
      await tester.pumpAndSettle();

      expect(find.text('Enter a valid amount (e.g. 500.00)'), findsOneWidget);
      expect(mockRepo.services, isEmpty);
    });

    testWidgets('ServiceFormScreen saves new service successfully', (tester) async {
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            productServiceRepositoryProvider.overrideWithValue(mockRepo),
            businessProfileStreamProvider.overrideWith(
              (ref) => Stream.value(testProfile),
            ),
          ],
          child: const MaterialApp(
            home: ServiceFormScreen(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.enterText(
        find.widgetWithText(TextFormField, 'Item Name *'),
        'App UI Design',
      );
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Description (optional)'),
        'Figma wireframes and prototypes',
      );
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Default Rate (₹) *'),
        '12500.50',
      );
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Unit Label'),
        'screen',
      );

      await tester.ensureVisible(find.text('Save Item'));
      await tester.tap(find.text('Save Item'));
      await tester.pumpAndSettle();

      expect(mockRepo.services.length, 1);
      final saved = mockRepo.services.first;
      expect(saved.name, 'App UI Design');
      expect(saved.description, 'Figma wireframes and prototypes');
      expect(saved.unitLabel, 'screen');
      expect(saved.defaultUnitPrice, const Money.fromPaise(1250050));
    });
  });
}
