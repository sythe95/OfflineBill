import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:offline_bill/app/app.dart';
import 'package:offline_bill/app/router.dart';
import 'package:offline_bill/features/business_profile/application/business_profile_providers.dart';
import 'package:offline_bill/features/customers/application/customer_providers.dart';
import 'package:offline_bill/features/invoices/application/invoice_providers.dart';
import 'package:offline_bill/features/services/application/service_providers.dart';

void main() {
  group('OfflineBillApp Smoke and Navigation Tests', () {
    final defaultOverrides = [
      businessProfileStreamProvider.overrideWith(
        (ref) => Stream.value(null),
      ),
      invoicesStreamProvider.overrideWith(
        (ref) => Stream.value(const []),
      ),
      customersStreamProvider.overrideWith(
        (ref) => Stream.value(const []),
      ),
      servicesStreamProvider.overrideWith(
        (ref) => Stream.value(const []),
      ),
    ];

    setUp(() {
      appRouter.go('/home');
    });

    testWidgets('App launches with ProviderScope and displays initial Home screen', (tester) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: defaultOverrides,
          child: const OfflineBillApp(),
        ),
      );
      await tester.pumpAndSettle();

      // App bar title
      expect(find.text('OfflineBill'), findsOneWidget);

      // Home dashboard content
      expect(find.text('New Invoice'), findsOneWidget);
      expect(find.text('Total Billed'), findsOneWidget);
      expect(find.text('Recent Invoices'), findsOneWidget);
      expect(find.text('No invoices created yet'), findsOneWidget);
      expect(find.text('Create First Invoice'), findsOneWidget);

      // Navigation bar destinations
      expect(find.text('Home'), findsOneWidget);
      expect(find.text('Invoices'), findsOneWidget);
      expect(find.text('Customers'), findsOneWidget);
      expect(find.text('Items'), findsOneWidget);
    });

    testWidgets('Bottom navigation switches between primary destinations', (tester) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: defaultOverrides,
          child: const OfflineBillApp(),
        ),
      );
      await tester.pumpAndSettle();

      // Tap 'Invoices' tab
      await tester.tap(find.text('Invoices'));
      await tester.pumpAndSettle();

      expect(find.text('No invoices yet'), findsOneWidget);

      // Tap 'Customers' tab
      await tester.tap(find.text('Customers'));
      await tester.pumpAndSettle();

      expect(find.text('No customers yet'), findsOneWidget);

      // Tap 'Items' tab
      await tester.tap(find.text('Items'));
      await tester.pumpAndSettle();

      expect(find.text('No items yet'), findsOneWidget);
    });

    testWidgets('Settings affordance navigates to Settings screen', (tester) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: defaultOverrides,
          child: const OfflineBillApp(),
        ),
      );
      await tester.pumpAndSettle();

      // Tap settings action in app bar
      await tester.tap(find.byTooltip('Settings'));
      await tester.pumpAndSettle();

      expect(find.text('Settings'), findsWidgets);
      expect(find.text('Business'), findsOneWidget);
    });
  });
}
