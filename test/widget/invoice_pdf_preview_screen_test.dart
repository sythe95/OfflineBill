import 'dart:typed_data';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:offline_bill/core/dates/app_date.dart';
import 'package:offline_bill/core/money/money.dart';
import 'package:offline_bill/core/quantity/quantity.dart';
import 'package:offline_bill/features/business_profile/application/business_profile_providers.dart';
import 'package:offline_bill/features/business_profile/domain/business_profile.dart';
import 'package:offline_bill/features/invoices/application/invoice_providers.dart';
import 'package:offline_bill/features/invoices/domain/invoice.dart';
import 'package:offline_bill/features/invoices/domain/invoice_item.dart';
import 'package:offline_bill/features/invoices/domain/invoice_status.dart';
import 'package:offline_bill/features/invoices/presentation/invoice_pdf_preview_screen.dart';
import 'package:offline_bill/features/settings/domain/app_settings.dart';
import 'package:offline_bill/shared/pdf/invoice_pdf_service.dart';
import 'package:offline_bill/shared/pdf/pdf_providers.dart';
import 'package:offline_bill/shared/pdf/share_service.dart';

class MockShareService implements ShareService {
  Uint8List? sharedBytes;
  String? sharedFilename;
  Uint8List? printedBytes;
  String? printedName;

  @override
  Future<void> sharePdf({
    required Uint8List bytes,
    required String filename,
    String? subject,
  }) async {
    sharedBytes = bytes;
    sharedFilename = filename;
  }

  @override
  Future<void> printPdf({
    required Uint8List bytes,
    required String name,
  }) async {
    printedBytes = bytes;
    printedName = name;
  }
}

class FakeInvoicePdfService implements InvoicePdfService {
  @override
  Future<Uint8List> generateInvoicePdf({
    required Invoice invoice,
    BusinessProfile? businessProfile,
    InvoiceTemplate template = InvoiceTemplate.business,
    Uint8List? logoBytes,
  }) async {
    final pdf = pw.Document();
    pdf.addPage(
      pw.Page(
        build: (context) => pw.Text('Mock Invoice PDF: ${invoice.invoiceNumber}'),
      ),
    );
    return pdf.save();
  }
}

void main() {
  const bizId = 'biz-test-1';
  final now = DateTime.now().toUtc().millisecondsSinceEpoch;
  const testDate = AppDate(2026, 11, 21);

  final testProfile = BusinessProfile(
    id: bizId,
    businessName: 'Apex Studio',
    phone: '+91 9876543210',
    email: 'billing@apexstudio.in',
    addressLine1: '42 MG Road',
    city: 'Bengaluru',
    stateRegion: 'Karnataka',
    postalCode: '560001',
    countryCode: 'IN',
    invoicePrefix: 'INV',
    defaultTerms: 'Payment due in 15 days',
    createdAt: 1700000000000,
    updatedAt: 1700000000000,
  );

  final testInvoice = Invoice(
    id: 'inv-101',
    businessId: bizId,
    customerId: 'cust-1',
    status: InvoiceStatus.issued,
    invoiceNumber: 'INV-000042',
    sequenceNumber: 42,
    invoiceDate: testDate,
    sellerNameSnapshot: 'Apex Studio',
    customerNameSnapshot: 'Acme Industries',
    items: [
      InvoiceItem(
        id: 'item-1',
        invoiceId: 'inv-101',
        lineOrder: 0,
        nameSnapshot: 'Design Consultation',
        quantity: Quantity.fromUnits(2),
        unitPrice: Money.fromRupees(1500),
        grossAmount: Money.fromRupees(3000),
        discountAmount: Money.zero,
        netBeforeInvoiceDiscount: const Money.fromPaise(300000),
        taxableAmount: const Money.fromPaise(300000),
        lineTotal: const Money.fromPaise(300000),
        createdAt: now,
        updatedAt: now,
      ),
    ],
    subtotal: Money.fromRupees(3000),
    grandTotal: Money.fromRupees(3000),
    issuedAt: now,
    createdAt: now,
    updatedAt: now,
  );

  Widget createSubject({
    Invoice? invoice,
    bool isLoading = false,
    bool hasError = false,
    ShareService? shareService,
    InvoicePdfService? pdfService,
  }) {
    return ProviderScope(
      overrides: [
        businessProfileStreamProvider.overrideWith((ref) => Stream.value(testProfile)),
        invoiceByIdProvider('inv-101').overrideWith((ref) {
          if (isLoading) {
            return const Stream.empty();
          }
          if (hasError) {
            return Stream.error(Exception('Database disk failure'));
          }
          return Stream.value(invoice);
        }),
        invoicePdfServiceProvider.overrideWithValue(pdfService ?? FakeInvoicePdfService()),
        shareServiceProvider.overrideWithValue(shareService ?? MockShareService()),
      ],
      child: const MaterialApp(
        home: InvoicePdfPreviewScreen(invoiceId: 'inv-101'),
      ),
    );
  }

  group('InvoicePdfPreviewScreen Widget Tests', () {
    testWidgets('shows loading indicator when invoice is loading', (tester) async {
      await tester.pumpWidget(createSubject(isLoading: true));
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      expect(find.text('Loading Document...'), findsOneWidget);
    });

    testWidgets('shows error state when invoice fails to load', (tester) async {
      await tester.pumpWidget(createSubject(hasError: true));
      await tester.pumpAndSettle();
      expect(find.textContaining('Failed to load invoice'), findsOneWidget);
      expect(find.text('Retry'), findsOneWidget);
    });

    testWidgets('shows not found when invoice does not exist', (tester) async {
      await tester.pumpWidget(createSubject(invoice: null));
      await tester.pumpAndSettle();
      expect(find.text('Invoice document not found.'), findsOneWidget);
    });

    testWidgets('renders preview screen with invoice title and share/print actions', (tester) async {
      final mockShare = MockShareService();
      await tester.pumpWidget(createSubject(invoice: testInvoice, shareService: mockShare));
      await tester.pump();

      expect(find.text('Invoice INV-000042'), findsOneWidget);
      expect(find.byIcon(Icons.share_outlined), findsOneWidget);
      expect(find.byIcon(Icons.print_outlined), findsOneWidget);

      // Tap Share action in app bar
      await tester.tap(find.byIcon(Icons.share_outlined));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));

      expect(mockShare.sharedBytes, isNotNull);
      expect(mockShare.sharedFilename, 'Invoice_INV-000042.pdf');

      // Tap Print action in app bar
      await tester.tap(find.byIcon(Icons.print_outlined));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));

      expect(mockShare.printedBytes, isNotNull);
      expect(mockShare.printedName, 'Invoice_INV-000042.pdf');
    });
  });
}
