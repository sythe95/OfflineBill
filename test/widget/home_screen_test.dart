import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:offline_bill/core/dates/app_date.dart';
import 'package:offline_bill/core/money/money.dart';
import 'package:offline_bill/core/quantity/quantity.dart';
import 'package:offline_bill/features/business_profile/application/business_profile_providers.dart';
import 'package:offline_bill/features/business_profile/domain/business_profile.dart';
import 'package:offline_bill/features/dashboard/presentation/home_screen.dart';
import 'package:offline_bill/features/invoices/application/invoice_providers.dart';
import 'package:offline_bill/features/invoices/domain/invoice.dart';
import 'package:offline_bill/features/invoices/domain/invoice_item.dart';
import 'package:offline_bill/features/invoices/domain/invoice_repository.dart';
import 'package:offline_bill/features/invoices/domain/invoice_status.dart';

class _MockInvoiceRepository implements InvoiceRepository {
  _MockInvoiceRepository(this.invoices);
  final List<Invoice> invoices;

  @override
  Stream<List<Invoice>> watchInvoices({
    required String businessId,
    InvoiceStatus? statusFilter,
    String? searchQuery,
  }) {
    return Stream.value(invoices);
  }

  @override
  Future<Invoice> saveDraft(Invoice invoice) async => invoice;
  @override
  Future<void> deleteDraft(String id) async {}
  @override
  Future<Invoice> issueInvoice({required String draftId, required BusinessProfile sellerProfile}) async =>
      throw UnimplementedError();
  @override
  Future<void> cancelInvoice({required String id, required String reason}) async {}
  @override
  Future<Invoice?> getInvoiceById(String id) async => null;
  @override
  Stream<Invoice?> watchInvoiceById(String id) => Stream.value(null);
  @override
  Future<List<Invoice>> getInvoices({required String businessId, InvoiceStatus? statusFilter, String? searchQuery}) async =>
      invoices;
}

void main() {
  group('HomeScreen Widget Tests', () {
    final now = DateTime.now().toUtc().millisecondsSinceEpoch;
    final testProfile = BusinessProfile(
      id: 'biz-1',
      businessName: 'Apex Studio',
      invoicePrefix: 'INV',
      createdAt: now,
      updatedAt: now,
    );

    Invoice buildInvoice({
      required String id,
      InvoiceStatus status = InvoiceStatus.issued,
      String? invoiceNumber,
      int grandTotalRupees = 1000,
      String customerName = 'Customer',
      AppDate invoiceDate = const AppDate(2026, 11, 1),
      AppDate? dueDate,
      int createdAt = 1000,
    }) {
      final items = status == InvoiceStatus.draft
          ? const <InvoiceItem>[]
          : [
              InvoiceItem(
                id: 'item-$id',
                invoiceId: id,
                lineOrder: 0,
                nameSnapshot: 'Service Item',
                quantity: Quantity.fromUnits(1),
                unitPrice: Money.fromRupees(grandTotalRupees),
                grossAmount: Money.fromRupees(grandTotalRupees),
                discountAmount: Money.zero,
                netBeforeInvoiceDiscount: Money.fromRupees(grandTotalRupees),
                taxableAmount: Money.fromRupees(grandTotalRupees),
                lineTotal: Money.fromRupees(grandTotalRupees),
                createdAt: createdAt,
                updatedAt: createdAt,
              ),
            ];

      return Invoice(
        id: id,
        businessId: 'biz-1',
        invoiceNumber: status == InvoiceStatus.draft ? null : (invoiceNumber ?? 'INV-$id'),
        sequenceNumber: status == InvoiceStatus.draft ? null : 1,
        status: status,
        invoiceDate: invoiceDate,
        dueDate: dueDate,
        customerNameSnapshot: customerName,
        sellerNameSnapshot: 'Apex Studio',
        items: items,
        grandTotal: Money.fromRupees(grandTotalRupees),
        cancelledAt: status == InvoiceStatus.cancelled ? now : null,
        cancellationReason: status == InvoiceStatus.cancelled ? 'Mistake' : null,
        issuedAt: status != InvoiceStatus.draft ? now : null,
        createdAt: createdAt,
        updatedAt: now,
      );
    }

    Widget createTestApp({
      required List<Invoice> invoices,
      required void Function(String path) onNavigate,
    }) {
      final router = GoRouter(
        initialLocation: '/home',
        routes: [
          GoRoute(
            path: '/home',
            builder: (context, state) => const HomeScreen(),
          ),
          GoRoute(
            path: '/invoices',
            builder: (context, state) {
              onNavigate('/invoices');
              return const Scaffold(body: Text('InvoicesScreen'));
            },
          ),
          GoRoute(
            path: '/invoices/new',
            builder: (context, state) {
              onNavigate('/invoices/new');
              return const Scaffold(body: Text('NewInvoiceScreen'));
            },
          ),
          GoRoute(
            path: '/invoices/:id',
            builder: (context, state) {
              onNavigate('/invoices/${state.pathParameters['id']}');
              return Scaffold(body: Text('InvoiceDetailScreen: ${state.pathParameters['id']}'));
            },
          ),
          GoRoute(
            path: '/settings',
            builder: (context, state) {
              onNavigate('/settings');
              return const Scaffold(body: Text('SettingsScreen'));
            },
          ),
        ],
      );

      return ProviderScope(
        overrides: [
          businessProfileStreamProvider.overrideWith((ref) => Stream.value(testProfile)),
          invoiceRepositoryProvider.overrideWithValue(_MockInvoiceRepository(invoices)),
        ],
        child: MaterialApp.router(
          routerConfig: router,
        ),
      );
    }

    testWidgets('Empty state displays first-use card and zero total billed', (tester) async {
      String lastNavigated = '';
      await tester.pumpWidget(
        createTestApp(
          invoices: [],
          onNavigate: (path) => lastNavigated = path,
        ),
      );
      await tester.pumpAndSettle();

      // Business name in app bar
      expect(find.text('Apex Studio'), findsOneWidget);

      // Primary action
      expect(find.text('New Invoice'), findsOneWidget);

      // Total billed summary (no payment/unpaid wording)
      expect(find.text('Total Billed'), findsOneWidget);
      expect(find.text('₹0.00'), findsOneWidget);
      expect(find.text('0 issued'), findsOneWidget);
      expect(find.text('Unpaid'), findsNothing);

      // First use empty state
      expect(find.text('No invoices created yet'), findsOneWidget);
      expect(find.text('Create First Invoice'), findsOneWidget);

      // Tap New Invoice
      await tester.tap(find.text('New Invoice'));
      await tester.pumpAndSettle();
      expect(lastNavigated, '/invoices/new');
    });

    testWidgets('Populated dashboard displays Total Billed and recent invoices with clean status badges',
        (tester) async {
      String lastNavigated = '';
      final invoices = [
        buildInvoice(
          id: '1',
          invoiceNumber: 'INV-000001',
          grandTotalRupees: 3000,
          customerName: 'Acme Corp',
          invoiceDate: const AppDate(2026, 10, 1),
          createdAt: 100,
        ),
        buildInvoice(
          id: '2',
          invoiceNumber: 'INV-000002',
          grandTotalRupees: 5000,
          customerName: 'Globex Inc',
          invoiceDate: const AppDate(2026, 11, 10),
          createdAt: 200,
        ),
        buildInvoice(
          id: '3',
          status: InvoiceStatus.draft,
          grandTotalRupees: 2000,
          customerName: 'Initech LLC',
          invoiceDate: const AppDate(2026, 11, 5),
          createdAt: 300,
        ),
      ];

      await tester.pumpWidget(
        createTestApp(
          invoices: invoices,
          onNavigate: (path) => lastNavigated = path,
        ),
      );
      await tester.pumpAndSettle();

      // Total billed excludes draft: 3000 + 5000 = 8000
      expect(find.text('₹8000.00'), findsOneWidget);
      expect(find.text('2 issued'), findsOneWidget);
      expect(find.text('1 draft'), findsOneWidget);

      // Recent invoices
      expect(find.text('Recent Invoices'), findsOneWidget);
      expect(find.text('View all'), findsOneWidget);
      expect(find.text('Acme Corp'), findsOneWidget);
      expect(find.text('Globex Inc'), findsOneWidget);
      expect(find.text('Initech LLC'), findsOneWidget);

      // Clean status badges (never Unpaid/Overdue/Paid)
      expect(find.text('Issued'), findsNWidgets(2));
      expect(find.text('Draft'), findsOneWidget);
      expect(find.text('Unpaid'), findsNothing);
      expect(find.text('Overdue'), findsNothing);

      // Tap a recent invoice card navigates to detail
      await tester.ensureVisible(find.text('Acme Corp'));
      await tester.tap(find.text('Acme Corp'));
      await tester.pumpAndSettle();
      expect(lastNavigated, '/invoices/1');
    });

    testWidgets('Tapping Total Billed card sets issued filter and navigates to /invoices', (tester) async {
      String lastNavigated = '';
      late WidgetRef capturedRef;

      final invoices = [
        buildInvoice(
          id: '1',
          invoiceNumber: 'INV-000001',
          grandTotalRupees: 3000,
          createdAt: 100,
        ),
      ];

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            businessProfileStreamProvider.overrideWith((ref) => Stream.value(testProfile)),
            invoiceRepositoryProvider.overrideWithValue(_MockInvoiceRepository(invoices)),
          ],
          child: Consumer(
            builder: (context, ref, child) {
              capturedRef = ref;
              final router = GoRouter(
                initialLocation: '/home',
                routes: [
                  GoRoute(
                    path: '/home',
                    builder: (context, state) => const HomeScreen(),
                  ),
                  GoRoute(
                    path: '/invoices',
                    builder: (context, state) {
                      lastNavigated = '/invoices';
                      return const Scaffold(body: Text('InvoicesScreen'));
                    },
                  ),
                ],
              );
              return MaterialApp.router(routerConfig: router);
            },
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Total Billed'));
      await tester.pumpAndSettle();

      expect(lastNavigated, '/invoices');
      expect(capturedRef.read(invoiceStatusFilterProvider), InvoiceStatusFilter.issued);
    });
  });
}
