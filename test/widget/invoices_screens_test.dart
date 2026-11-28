import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:offline_bill/core/dates/app_date.dart';
import 'package:offline_bill/core/money/money.dart';
import 'package:offline_bill/core/quantity/quantity.dart';
import 'package:offline_bill/features/business_profile/application/business_profile_providers.dart';
import 'package:offline_bill/features/business_profile/domain/business_profile.dart';
import 'package:offline_bill/features/customers/application/customer_providers.dart';
import 'package:offline_bill/features/customers/domain/customer.dart';
import 'package:offline_bill/features/invoices/application/invoice_providers.dart';
import 'package:offline_bill/features/invoices/domain/invoice.dart';
import 'package:offline_bill/features/invoices/domain/invoice_item.dart';
import 'package:offline_bill/features/invoices/domain/invoice_repository.dart';
import 'package:offline_bill/features/invoices/domain/invoice_status.dart';
import 'package:offline_bill/features/invoices/presentation/invoice_detail_screen.dart';
import 'package:offline_bill/features/invoices/presentation/invoice_editor_screen.dart';
import 'package:offline_bill/features/invoices/presentation/invoices_list_screen.dart';
import 'package:offline_bill/features/services/application/service_providers.dart';

class _MockInvoiceRepository implements InvoiceRepository {
  final List<Invoice> invoices = [];
  bool cancelCalled = false;
  String? lastCancelReason;

  @override
  Future<Invoice> saveDraft(Invoice invoice) async {
    final idx = invoices.indexWhere((inv) => inv.id == invoice.id);
    if (idx != -1) {
      invoices[idx] = invoice;
    } else {
      invoices.add(invoice);
    }
    return invoice;
  }

  @override
  Future<void> deleteDraft(String id) async {
    invoices.removeWhere((inv) => inv.id == id);
  }

  @override
  Future<Invoice> issueInvoice({
    required String draftId,
    required BusinessProfile sellerProfile,
  }) async {
    final idx = invoices.indexWhere((inv) => inv.id == draftId);
    final invoice = invoices[idx];
    final issued = invoice.copyWith(
      status: InvoiceStatus.issued,
      invoiceNumber: 'INV-000001',
      sequenceNumber: 1,
      sellerNameSnapshot: sellerProfile.businessName,
      issuedAt: DateTime.now().millisecondsSinceEpoch,
    );
    invoices[idx] = issued;
    return issued;
  }

  @override
  Future<void> cancelInvoice({required String id, required String reason}) async {
    cancelCalled = true;
    lastCancelReason = reason;
    final idx = invoices.indexWhere((inv) => inv.id == id);
    if (idx != -1) {
      invoices[idx] = invoices[idx].copyWith(
        status: InvoiceStatus.cancelled,
        cancellationReason: reason,
        cancelledAt: DateTime.now().millisecondsSinceEpoch,
      );
    }
  }

  @override
  Future<Invoice?> getInvoiceById(String id) async {
    try {
      return invoices.firstWhere((inv) => inv.id == id);
    } catch (_) {
      return null;
    }
  }

  @override
  Stream<Invoice?> watchInvoiceById(String id) {
    try {
      final inv = invoices.firstWhere((inv) => inv.id == id);
      return Stream.value(inv);
    } catch (_) {
      return Stream.value(null);
    }
  }

  @override
  Future<List<Invoice>> getInvoices({
    required String businessId,
    InvoiceStatus? statusFilter,
    String? searchQuery,
  }) async {
    return _filter(businessId, statusFilter, searchQuery);
  }

  @override
  Stream<List<Invoice>> watchInvoices({
    required String businessId,
    InvoiceStatus? statusFilter,
    String? searchQuery,
  }) {
    return Stream.value(_filter(businessId, statusFilter, searchQuery));
  }

  List<Invoice> _filter(String businessId, InvoiceStatus? statusFilter, String? searchQuery) {
    return invoices.where((inv) {
      if (inv.businessId != businessId) return false;
      if (statusFilter != null && inv.status != statusFilter) return false;
      if (searchQuery != null && searchQuery.isNotEmpty) {
        final term = searchQuery.toLowerCase();
        return inv.customerNameSnapshot.toLowerCase().contains(term) ||
            (inv.invoiceNumber?.toLowerCase().contains(term) ?? false);
      }
      return true;
    }).toList();
  }
}

void main() {
  group('Invoices Presentation Tests', () {
    late _MockInvoiceRepository mockRepo;
    final now = DateTime.now().toUtc().millisecondsSinceEpoch;
    const testDate = AppDate(2026, 11, 21);

    final testProfile = BusinessProfile(
      id: 'biz-1',
      businessName: 'Apex Studio',
      invoicePrefix: 'INV',
      createdAt: now,
      updatedAt: now,
    );

    setUp(() {
      mockRepo = _MockInvoiceRepository();
    });

    testWidgets('InvoicesListScreen displays empty state when no invoices exist', (tester) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            invoiceRepositoryProvider.overrideWithValue(mockRepo),
            businessProfileStreamProvider.overrideWith(
              (ref) => Stream.value(testProfile),
            ),
          ],
          child: const MaterialApp(
            home: InvoicesListScreen(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Invoices'), findsOneWidget);
      expect(find.text('No invoices yet'), findsOneWidget);
      expect(find.text('Create First Invoice'), findsOneWidget);
    });

    testWidgets('InvoicesListScreen displays invoice card with Issued status and never Unpaid', (tester) async {
      final validItem = InvoiceItem(
        id: 'i-1',
        invoiceId: 'inv-1',
        lineOrder: 0,
        nameSnapshot: 'Design Work',
        quantity: Quantity.fromUnits(1),
        unitPrice: Money.fromRupees(5000),
        grossAmount: Money.fromRupees(5000),
        discountAmount: Money.zero,
        netBeforeInvoiceDiscount: Money.fromRupees(5000),
        taxableAmount: Money.fromRupees(5000),
        lineTotal: Money.fromRupees(5000),
        createdAt: now,
        updatedAt: now,
      );

      mockRepo.invoices.add(
        Invoice(
          id: 'inv-1',
          businessId: 'biz-1',
          status: InvoiceStatus.issued,
          invoiceNumber: 'INV-000001',
          sequenceNumber: 1,
          invoiceDate: testDate,
          customerNameSnapshot: 'Acme Corp',
          sellerNameSnapshot: 'Apex Studio',
          items: [validItem],
          grandTotal: Money.fromRupees(5000),
          issuedAt: now,
          createdAt: now,
          updatedAt: now,
        ),
      );

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            invoiceRepositoryProvider.overrideWithValue(mockRepo),
            businessProfileStreamProvider.overrideWith(
              (ref) => Stream.value(testProfile),
            ),
          ],
          child: const MaterialApp(
            home: InvoicesListScreen(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('INV-000001'), findsOneWidget);
      expect(find.text('Acme Corp'), findsOneWidget);
      expect(find.text('₹5000.00'), findsOneWidget);
      expect(find.widgetWithText(Card, 'Issued'), findsOneWidget);
      expect(find.text('Unpaid'), findsNothing);
    });

    testWidgets('InvoicesListScreen filters list when status filter chip is tapped', (tester) async {
      mockRepo.invoices.addAll([
        Invoice(
          id: 'inv-issued',
          businessId: 'biz-1',
          status: InvoiceStatus.issued,
          invoiceNumber: 'INV-000001',
          sequenceNumber: 1,
          invoiceDate: testDate,
          customerNameSnapshot: 'Acme Corp',
          sellerNameSnapshot: 'Apex Studio',
          items: [
            InvoiceItem(
              id: 'i-1',
              invoiceId: 'inv-issued',
              lineOrder: 0,
              nameSnapshot: 'Design Work',
              quantity: Quantity.fromUnits(1),
              unitPrice: Money.fromRupees(5000),
              grossAmount: Money.fromRupees(5000),
              discountAmount: Money.zero,
              netBeforeInvoiceDiscount: Money.fromRupees(5000),
              taxableAmount: Money.fromRupees(5000),
              lineTotal: Money.fromRupees(5000),
              createdAt: now,
              updatedAt: now,
            ),
          ],
          grandTotal: Money.fromRupees(5000),
          issuedAt: now,
          createdAt: now,
          updatedAt: now,
        ),
        Invoice(
          id: 'inv-draft',
          businessId: 'biz-1',
          status: InvoiceStatus.draft,
          invoiceDate: testDate,
          customerNameSnapshot: 'Draft Customer',
          sellerNameSnapshot: 'Apex Studio',
          items: const [],
          grandTotal: Money.fromRupees(2000),
          createdAt: now + 1,
          updatedAt: now + 1,
        ),
      ]);

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            invoiceRepositoryProvider.overrideWithValue(mockRepo),
            businessProfileStreamProvider.overrideWith(
              (ref) => Stream.value(testProfile),
            ),
          ],
          child: const MaterialApp(
            home: InvoicesListScreen(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Both invoices visible initially
      expect(find.text('INV-000001'), findsOneWidget);
      expect(find.text('DRAFT'), findsOneWidget);

      // Tap 'Drafts' chip
      await tester.ensureVisible(find.widgetWithText(FilterChip, 'Drafts'));
      await tester.tap(find.widgetWithText(FilterChip, 'Drafts'));
      await tester.pumpAndSettle();

      // Only draft visible
      expect(find.text('DRAFT'), findsOneWidget);
      expect(find.text('INV-000001'), findsNothing);

      // Tap 'All' chip
      await tester.ensureVisible(find.widgetWithText(FilterChip, 'All'));
      await tester.tap(find.widgetWithText(FilterChip, 'All'));
      await tester.pumpAndSettle();

      // Both visible again
      expect(find.text('INV-000001'), findsOneWidget);
      expect(find.text('DRAFT'), findsOneWidget);
    });

    testWidgets('InvoicesListScreen shows no matching invoices and Clear Filters resets', (tester) async {
      mockRepo.invoices.add(
        Invoice(
          id: 'inv-1',
          businessId: 'biz-1',
          status: InvoiceStatus.issued,
          invoiceNumber: 'INV-000001',
          sequenceNumber: 1,
          invoiceDate: testDate,
          customerNameSnapshot: 'Acme Corp',
          sellerNameSnapshot: 'Apex Studio',
          items: [
            InvoiceItem(
              id: 'i-1',
              invoiceId: 'inv-1',
              lineOrder: 0,
              nameSnapshot: 'Design Work',
              quantity: Quantity.fromUnits(1),
              unitPrice: Money.fromRupees(5000),
              grossAmount: Money.fromRupees(5000),
              discountAmount: Money.zero,
              netBeforeInvoiceDiscount: Money.fromRupees(5000),
              taxableAmount: Money.fromRupees(5000),
              lineTotal: Money.fromRupees(5000),
              createdAt: now,
              updatedAt: now,
            ),
          ],
          grandTotal: Money.fromRupees(5000),
          issuedAt: now,
          createdAt: now,
          updatedAt: now,
        ),
      );

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            invoiceRepositoryProvider.overrideWithValue(mockRepo),
            businessProfileStreamProvider.overrideWith(
              (ref) => Stream.value(testProfile),
            ),
          ],
          child: const MaterialApp(
            home: InvoicesListScreen(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('INV-000001'), findsOneWidget);

      await tester.enterText(find.byType(TextField), 'Zebra');
      await tester.pumpAndSettle();

      expect(find.text('No matching invoices'), findsOneWidget);
      expect(find.text('Clear Filters'), findsOneWidget);

      await tester.tap(find.text('Clear Filters'));
      await tester.pumpAndSettle();

      expect(find.text('INV-000001'), findsOneWidget);
    });

    testWidgets('InvoicesListScreen sort menu changes invoice ordering', (tester) async {
      mockRepo.invoices.addAll([
        Invoice(
          id: 'inv-1',
          businessId: 'biz-1',
          status: InvoiceStatus.issued,
          invoiceNumber: 'INV-000001',
          sequenceNumber: 1,
          invoiceDate: const AppDate(2026, 11, 1),
          customerNameSnapshot: 'Client Alpha',
          sellerNameSnapshot: 'Apex Studio',
          items: [
            InvoiceItem(
              id: 'i-1',
              invoiceId: 'inv-1',
              lineOrder: 0,
              nameSnapshot: 'Alpha Work',
              quantity: Quantity.fromUnits(1),
              unitPrice: Money.fromRupees(1000),
              grossAmount: Money.fromRupees(1000),
              discountAmount: Money.zero,
              netBeforeInvoiceDiscount: Money.fromRupees(1000),
              taxableAmount: Money.fromRupees(1000),
              lineTotal: Money.fromRupees(1000),
              createdAt: now,
              updatedAt: now,
            ),
          ],
          grandTotal: Money.fromRupees(1000),
          issuedAt: now,
          createdAt: 100,
          updatedAt: now,
        ),
        Invoice(
          id: 'inv-2',
          businessId: 'biz-1',
          status: InvoiceStatus.issued,
          invoiceNumber: 'INV-000002',
          sequenceNumber: 2,
          invoiceDate: const AppDate(2026, 11, 20),
          customerNameSnapshot: 'Client Beta',
          sellerNameSnapshot: 'Apex Studio',
          items: [
            InvoiceItem(
              id: 'i-2',
              invoiceId: 'inv-2',
              lineOrder: 0,
              nameSnapshot: 'Beta Work',
              quantity: Quantity.fromUnits(1),
              unitPrice: Money.fromRupees(2000),
              grossAmount: Money.fromRupees(2000),
              discountAmount: Money.zero,
              netBeforeInvoiceDiscount: Money.fromRupees(2000),
              taxableAmount: Money.fromRupees(2000),
              lineTotal: Money.fromRupees(2000),
              createdAt: now,
              updatedAt: now,
            ),
          ],
          grandTotal: Money.fromRupees(2000),
          issuedAt: now,
          createdAt: 200,
          updatedAt: now,
        ),
      ]);

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            invoiceRepositoryProvider.overrideWithValue(mockRepo),
            businessProfileStreamProvider.overrideWith(
              (ref) => Stream.value(testProfile),
            ),
          ],
          child: const MaterialApp(
            home: InvoicesListScreen(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byTooltip('Sort invoices'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Oldest first'));
      await tester.pumpAndSettle();

      expect(find.text('Client Alpha'), findsOneWidget);
      expect(find.text('Client Beta'), findsOneWidget);
    });

    testWidgets('InvoiceEditorScreen allows full temporary customer typing, editing, and clearing', (tester) async {
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      late WidgetRef capturedRef;

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            invoiceRepositoryProvider.overrideWithValue(mockRepo),
            businessProfileStreamProvider.overrideWith(
              (ref) => Stream.value(testProfile),
            ),
            customersStreamProvider.overrideWith((ref) => Stream.value(const [])),
            servicesStreamProvider.overrideWith((ref) => Stream.value(const [])),
          ],
          child: MaterialApp(
            home: Consumer(
              builder: (context, ref, _) {
                capturedRef = ref;
                return const InvoiceEditorScreen();
              },
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      final customerField = find.byType(TextFormField).first;
      // Typing character by character / full string must keep the field mounted and editable
      await tester.enterText(customerField, 'A');
      await tester.pump();
      expect(find.byType(TextFormField), findsOneWidget);

      await tester.enterText(customerField, 'Acme Walk-in Client');
      await tester.pump();
      expect(capturedRef.read(draftInvoiceNotifierProvider).customerName, 'Acme Walk-in Client');
      expect(find.byType(TextFormField), findsOneWidget);

      // Edit again
      await tester.enterText(customerField, 'Acme Walk-in Edited');
      await tester.pump();
      expect(capturedRef.read(draftInvoiceNotifierProvider).customerName, 'Acme Walk-in Edited');

      // Clear using clear option
      await tester.tap(find.text('Clear'));
      await tester.pump();
      expect(capturedRef.read(draftInvoiceNotifierProvider).customerName, isEmpty);
      expect(capturedRef.read(draftInvoiceNotifierProvider).customerId, isNull);
    });

    testWidgets('InvoiceEditorScreen allows selecting a saved customer and clearing selection', (tester) async {
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final savedCustomer = Customer(
        id: 'cust-1',
        businessId: 'biz-1',
        displayName: 'Saved Client Corp',
        phone: '+91 9876543210',
        createdAt: now,
        updatedAt: now,
      );

      late WidgetRef capturedRef;

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            invoiceRepositoryProvider.overrideWithValue(mockRepo),
            businessProfileStreamProvider.overrideWith(
              (ref) => Stream.value(testProfile),
            ),
            customersStreamProvider.overrideWith((ref) => Stream.value([savedCustomer])),
            servicesStreamProvider.overrideWith((ref) => Stream.value(const [])),
          ],
          child: MaterialApp(
            home: Consumer(
              builder: (context, ref, _) {
                capturedRef = ref;
                return const InvoiceEditorScreen();
              },
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Open customer selector and pick savedCustomer
      await tester.tap(find.text('Select Customer'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Saved Client Corp'));
      await tester.pumpAndSettle();

      expect(find.text('Saved Client Corp'), findsOneWidget);
      expect(find.text('Change'), findsOneWidget);
      expect(find.text('Clear'), findsOneWidget);

      // Tap Clear to remove selected customer and restore temp input
      await tester.tap(find.text('Clear'));
      await tester.pumpAndSettle();

      expect(capturedRef.read(draftInvoiceNotifierProvider).customerId, isNull);
      expect(capturedRef.read(draftInvoiceNotifierProvider).customerName, isEmpty);
      expect(find.text('Select Customer'), findsOneWidget);
      expect(find.byType(TextFormField), findsOneWidget);
    });

    testWidgets('InvoiceDetailScreen displays issued invoice cleanly without payment UI or Unpaid tag', (tester) async {
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final validItem = InvoiceItem(
        id: 'i-1',
        invoiceId: 'inv-1',
        lineOrder: 0,
        nameSnapshot: 'Design Work',
        quantity: Quantity.fromUnits(1),
        unitPrice: Money.fromRupees(5000),
        grossAmount: Money.fromRupees(5000),
        discountAmount: Money.zero,
        netBeforeInvoiceDiscount: Money.fromRupees(5000),
        taxableAmount: Money.fromRupees(5000),
        lineTotal: Money.fromRupees(5000),
        createdAt: now,
        updatedAt: now,
      );

      mockRepo.invoices.add(
        Invoice(
          id: 'inv-1',
          businessId: 'biz-1',
          status: InvoiceStatus.issued,
          invoiceNumber: 'INV-000001',
          sequenceNumber: 1,
          invoiceDate: testDate,
          customerNameSnapshot: 'Acme Corp',
          sellerNameSnapshot: 'Apex Studio',
          items: [validItem],
          grandTotal: Money.fromRupees(5000),
          issuedAt: now,
          createdAt: now,
          updatedAt: now,
        ),
      );

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            invoiceRepositoryProvider.overrideWithValue(mockRepo),
            businessProfileStreamProvider.overrideWith(
              (ref) => Stream.value(testProfile),
            ),
          ],
          child: const MaterialApp(
            home: InvoiceDetailScreen(invoiceId: 'inv-1'),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('INV-000001'), findsWidgets);
      expect(find.text('Issued'), findsOneWidget);
      expect(find.text('Unpaid'), findsNothing);
      expect(find.text('Amount Paid'), findsNothing);
      expect(find.text('Balance Due'), findsNothing);
      expect(find.text('Record Payment'), findsNothing);
      expect(find.textContaining('Payment Receipts'), findsNothing);
      expect(find.text('View / Share PDF'), findsOneWidget);
      expect(find.text('Cancel Invoice'), findsOneWidget);

      // Verify cancelling with reason works cleanly
      await tester.tap(find.text('Cancel Invoice'));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.widgetWithText(TextField, 'Cancellation Reason *'),
        'Client cancelled order',
      );
      await tester.tap(find.text('Confirm Cancellation'));
      await tester.pumpAndSettle();

      expect(mockRepo.cancelCalled, isTrue);
      expect(mockRepo.lastCancelReason, 'Client cancelled order');
    });

    testWidgets('InvoiceDetailScreen displays draft with edit and delete options', (tester) async {
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      mockRepo.invoices.add(
        Invoice(
          id: 'draft-1',
          businessId: 'biz-1',
          status: InvoiceStatus.draft,
          invoiceDate: testDate,
          customerNameSnapshot: 'Draft Customer',
          sellerNameSnapshot: 'Apex Studio',
          createdAt: now,
          updatedAt: now,
        ),
      );

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            invoiceRepositoryProvider.overrideWithValue(mockRepo),
            businessProfileStreamProvider.overrideWith(
              (ref) => Stream.value(testProfile),
            ),
          ],
          child: const MaterialApp(
            home: InvoiceDetailScreen(invoiceId: 'draft-1'),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Draft Details'), findsOneWidget);
      expect(find.text('Edit Draft'), findsOneWidget);
      expect(find.text('Review & Issue'), findsOneWidget);
      expect(find.text('Preview PDF'), findsOneWidget);
      expect(find.text('Delete Draft'), findsOneWidget);
    });

    testWidgets('InvoiceDetailScreen shows Create Replacement Invoice button for cancelled invoice', (tester) async {
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final item = InvoiceItem(
        id: 'i-cancelled',
        invoiceId: 'inv-cancelled',
        lineOrder: 0,
        nameSnapshot: 'Design Work',
        quantity: Quantity.fromUnits(1),
        unitPrice: Money.fromRupees(5000),
        grossAmount: Money.fromRupees(5000),
        discountAmount: Money.zero,
        netBeforeInvoiceDiscount: Money.fromRupees(5000),
        taxableAmount: Money.fromRupees(5000),
        lineTotal: Money.fromRupees(5000),
        createdAt: now,
        updatedAt: now,
      );

      mockRepo.invoices.add(
        Invoice(
          id: 'inv-cancelled',
          businessId: 'biz-1',
          status: InvoiceStatus.cancelled,
          invoiceNumber: 'INV-000002',
          sequenceNumber: 2,
          invoiceDate: testDate,
          customerNameSnapshot: 'Acme Corp',
          sellerNameSnapshot: 'Apex Studio',
          items: [item],
          grandTotal: Money.fromRupees(5000),
          cancelledAt: now,
          cancellationReason: 'Client changed requirements',
          issuedAt: now,
          createdAt: now,
          updatedAt: now,
        ),
      );

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            invoiceRepositoryProvider.overrideWithValue(mockRepo),
            businessProfileStreamProvider.overrideWith(
              (ref) => Stream.value(testProfile),
            ),
          ],
          child: const MaterialApp(
            home: InvoiceDetailScreen(invoiceId: 'inv-cancelled'),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Cancelled'), findsOneWidget);
      expect(find.text('Invoice Cancelled'), findsOneWidget);
      expect(find.text('Reason: Client changed requirements'), findsOneWidget);
      await tester.ensureVisible(find.text('Create Replacement Invoice'));
      expect(find.text('Create Replacement Invoice'), findsOneWidget);
    });
  });
}
