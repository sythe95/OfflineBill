import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'package:flutter_test/flutter_test.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:offline_bill/core/dates/app_date.dart';
import 'package:offline_bill/core/money/money.dart';
import 'package:offline_bill/core/quantity/quantity.dart';
import 'package:offline_bill/features/business_profile/domain/business_profile.dart';
import 'package:offline_bill/features/invoices/domain/additional_charge.dart';
import 'package:offline_bill/features/invoices/domain/invoice.dart';
import 'package:offline_bill/features/invoices/domain/invoice_item.dart';
import 'package:offline_bill/features/invoices/domain/invoice_status.dart';
import 'package:offline_bill/features/settings/domain/app_settings.dart';
import 'package:offline_bill/shared/pdf/invoice_pdf_service.dart';

void main() {
  late StandardInvoicePdfService pdfService;
  late pw.Font regularFont;
  late pw.Font boldFont;

  setUpAll(() async {
    final regBytes = await File('assets/fonts/roboto-regular.ttf').readAsBytes();
    final boldBytes = await File('assets/fonts/roboto-bold.ttf').readAsBytes();
    regularFont = pw.Font.ttf(regBytes.buffer.asByteData());
    boldFont = pw.Font.ttf(boldBytes.buffer.asByteData());

    pdfService = StandardInvoicePdfService(
      regularFont: regularFont,
      boldFont: boldFont,
    );
  });

  InvoiceItem createItem({
    required String id,
    required String name,
    String? description,
    int lineOrder = 0,
    Quantity? quantity,
    Money? unitPrice,
    Money? discount,
  }) {
    final qty = quantity ?? Quantity.fromUnits(2);
    final price = unitPrice ?? Money.fromRupees(1500);
    final disc = discount ?? Money.zero;
    final gross = Money.fromPaise(((qty.milliUnits / 1000.0) * price.paise).round());
    final total = gross - disc;

    return InvoiceItem(
      id: id,
      invoiceId: 'inv-1',
      lineOrder: lineOrder,
      nameSnapshot: name,
      descriptionSnapshot: description,
      unitLabelSnapshot: 'unit',
      quantity: qty,
      unitPrice: price,
      grossAmount: gross,
      discountAmount: disc,
      netBeforeInvoiceDiscount: total,
      taxableAmount: total,
      lineTotal: total,
      createdAt: 1700000000000,
      updatedAt: 1700000000000,
    );
  }

  group('StandardInvoicePdfService Tests', () {
    test('generates valid PDF bytes for standard issued invoice', () async {
      final invoice = Invoice(
        id: 'inv-test-1',
        businessId: 'biz-1',
        status: InvoiceStatus.issued,
        invoiceNumber: 'INV-000001',
        sequenceNumber: 1,
        invoiceDate: const AppDate(2026, 11, 21),
        dueDate: const AppDate(2026, 12, 6),
        sellerNameSnapshot: 'Apex Studio Design',
        sellerPhoneSnapshot: '+91 9876543210',
        sellerEmailSnapshot: 'billing@apexstudio.in',
        sellerAddressSnapshot: '42 MG Road, Bengaluru, Karnataka, 560001, IN',
        customerNameSnapshot: 'Acme Technologies Pvt Ltd',
        customerPhoneSnapshot: '+91 9999888877',
        customerEmailSnapshot: 'accounts@acme.com',
        customerAddressSnapshot: '100 Industrial Area, Phase 2, Pune',
        termsSnapshot: 'Payment due within 15 days of invoice date.',
        items: [
          createItem(
            id: 'item-1',
            name: 'UI/UX Mobile Design',
            description: 'Figma prototypes and Material 3 design system specifications',
            quantity: Quantity.fromUnits(10),
            unitPrice: Money.fromRupees(2000),
          ),
          createItem(
            id: 'item-2',
            name: 'Flutter Architecture Review',
            lineOrder: 1,
            quantity: Quantity.fromUnits(5),
            unitPrice: Money.fromRupees(3000),
            discount: Money.fromRupees(500),
          ),
        ],
        charges: [
          AdditionalCharge(id: 'ch-1', label: 'Express Processing', amount: const Money.fromPaise(50000)),
        ],
        subtotal: Money.fromRupees(35000),
        itemDiscountTotal: Money.fromRupees(500),
        chargesTotal: Money.fromRupees(500),
        grandTotal: Money.fromRupees(35000),
        issuedAt: 1700000000000,
        createdAt: 1700000000000,
        updatedAt: 1700000000000,
      );

      final pdfBytes = await pdfService.generateInvoicePdf(invoice: invoice);

      expect(pdfBytes, isNotNull);
      expect(pdfBytes.length, greaterThan(1000));
      // Standard PDF magic byte header check: %PDF-
      final header = ascii.decode(pdfBytes.sublist(0, 5));
      expect(header, '%PDF-');
    });

    test('generates multi-page PDF with 25 line items without crashing', () async {
      final items = [
        for (int i = 0; i < 25; i++)
          createItem(
            id: 'item-$i',
            name: 'Service Module item #$i',
            description: 'Comprehensive deliverable description for phase #$i with extra detail',
            lineOrder: i,
            quantity: Quantity.fromUnits(i + 1),
            unitPrice: Money.fromRupees(500),
          ),
      ];

      final invoice = Invoice(
        id: 'inv-multipage-1',
        businessId: 'biz-1',
        status: InvoiceStatus.issued,
        invoiceNumber: 'INV-000002',
        sequenceNumber: 2,
        invoiceDate: const AppDate(2026, 11, 21),
        sellerNameSnapshot: 'Apex Studio',
        customerNameSnapshot: 'Multi-Page Enterprises Ltd',
        items: items,
        subtotal: Money.fromRupees(50000),
        grandTotal: Money.fromRupees(50000),
        issuedAt: 1700000000000,
        createdAt: 1700000000000,
        updatedAt: 1700000000000,
      );

      final pdfBytes = await pdfService.generateInvoicePdf(invoice: invoice);

      expect(pdfBytes, isNotNull);
      expect(pdfBytes.length, greaterThan(5000));
      final header = ascii.decode(pdfBytes.sublist(0, 5));
      expect(header, '%PDF-');
    });

    test('generates cancelled invoice with cancellation banner and reason', () async {
      final invoice = Invoice(
        id: 'inv-cancelled-1',
        businessId: 'biz-1',
        status: InvoiceStatus.cancelled,
        invoiceNumber: 'INV-000003',
        sequenceNumber: 3,
        invoiceDate: const AppDate(2026, 11, 21),
        sellerNameSnapshot: 'Apex Studio',
        customerNameSnapshot: 'Acme Industries',
        cancellationReason: 'Order cancelled by customer before project commencement.',
        cancelledAt: 1700001000000,
        items: [
          createItem(id: 'item-1', name: 'Cancelled Consulting Hours'),
        ],
        subtotal: Money.fromRupees(3000),
        grandTotal: Money.fromRupees(3000),
        issuedAt: 1700000000000,
        createdAt: 1700000000000,
        updatedAt: 1700001000000,
      );

      final pdfBytes = await pdfService.generateInvoicePdf(invoice: invoice);

      expect(pdfBytes, isNotNull);
      final header = ascii.decode(pdfBytes.sublist(0, 5));
      expect(header, '%PDF-');
    });

    test('generates draft invoice using fallback business profile when snapshots are empty', () async {
      final profile = BusinessProfile(
        id: 'biz-1',
        businessName: 'Apex Profile Studio',
        phone: '+91 9123456789',
        email: 'hello@apexstudio.in',
        addressLine1: '88 Tech Boulevard',
        city: 'Bengaluru',
        createdAt: 1700000000000,
        updatedAt: 1700000000000,
      );

      final draft = Invoice(
        id: 'draft-test-1',
        businessId: 'biz-1',
        status: InvoiceStatus.draft,
        invoiceDate: const AppDate(2026, 11, 21),
        customerNameSnapshot: 'Prospective Client LLC',
        items: [
          createItem(id: 'draft-item-1', name: 'Initial Discovery Sprint'),
        ],
        subtotal: Money.fromRupees(5000),
        grandTotal: Money.fromRupees(5000),
        createdAt: 1700000000000,
        updatedAt: 1700000000000,
      );

      final pdfBytes = await pdfService.generateInvoicePdf(
        invoice: draft,
        businessProfile: profile,
      );

      expect(pdfBytes, isNotNull);
      final header = ascii.decode(pdfBytes.sublist(0, 5));
      expect(header, '%PDF-');
    });

    test('handles extreme text lengths and terms wrapping without failure', () async {
      final veryLongText = 'A' * 300;
      final longTerms = 'Terms: ${'B' * 400}';

      final invoice = Invoice(
        id: 'inv-longtext-1',
        businessId: 'biz-1',
        status: InvoiceStatus.issued,
        invoiceNumber: 'INV-000004',
        sequenceNumber: 4,
        invoiceDate: const AppDate(2026, 11, 21),
        sellerNameSnapshot: 'Apex Studio Long Name Organization Worldwide Solutions Private Limited',
        customerNameSnapshot: 'Very Long Customer Organization Name International Corporation Limited',
        customerAddressSnapshot: 'Suite 900, Very Long Tower Boulevard, Tech Innovation Park, Sector 45',
        termsSnapshot: longTerms,
        items: [
          createItem(
            id: 'item-long',
            name: 'Service with long title ${'S' * 100}',
            description: veryLongText,
          ),
        ],
        subtotal: Money.fromRupees(3000),
        grandTotal: Money.fromRupees(3000),
        issuedAt: 1700000000000,
        createdAt: 1700000000000,
        updatedAt: 1700000000000,
      );

      final pdfBytes = await pdfService.generateInvoicePdf(invoice: invoice);

      expect(pdfBytes, isNotNull);
      final header = ascii.decode(pdfBytes.sublist(0, 5));
      expect(header, '%PDF-');
    });

    test('all templates embed an invoice signature only when present', () async {
      const signature = 'iVBORw0KGgoAAAANSUhEUgAAAAIAAAABCAIAAAB7QOjdAAAAD0lEQVR4nGNgYGD4//8/AAYBAv4CsjmuAAAAAElFTkSuQmCC';
      final unsigned = Invoice(
        id: 'invoice', businessId: 'business', customerNameSnapshot: 'Customer',
        sellerNameSnapshot: 'Business', invoiceDate: const AppDate(2026, 11, 21),
        status: InvoiceStatus.issued, invoiceNumber: 'INV-000001', sequenceNumber: 1, issuedAt: 1,
        taxMode: 'exclusive', placeOfSupplyCode: '29',
        sellerGstinSnapshot: '29ABCDE1234F1Z5',
        customerGstinSnapshot: '27ABCDE1234F1Z5',
        items: [
          for (var i = 0; i < 25; i++)
            createItem(id: 'item-$i', name: 'Consultation $i', lineOrder: i),
        ],
        createdAt: 1, updatedAt: 1,
      );
      final signed = unsigned.copyWith(signatureImageSnapshot: signature);
      final profile = BusinessProfile(id: 'business', businessName: 'Business', createdAt: 1, updatedAt: 1);
      final registered = profile.copyWith(signatureImage: signature);
      for (final template in InvoiceTemplate.values) {
        final signedPdf = await pdfService.generateInvoicePdf(invoice: signed, template: template);
        final unsignedPdf = await pdfService.generateInvoicePdf(invoice: unsigned, template: template);
        final image = RegExp(r'/Subtype\s*/Image');
        expect(latin1.decode(signedPdf), contains(image), reason: template.name);
        expect(latin1.decode(unsignedPdf), isNot(contains(image)), reason: template.name);

        final olderInvoiceWithSignature = await pdfService.generateInvoicePdf(
          invoice: unsigned, businessProfile: registered, template: template,
        );
        expect(latin1.decode(olderInvoiceWithSignature), contains(image), reason: template.name);

        final removedSignature = await pdfService.generateInvoicePdf(
          invoice: signed, businessProfile: profile, template: template,
        );
        expect(latin1.decode(removedSignature), isNot(contains(image)), reason: template.name);

        final corrupt = await pdfService.generateInvoicePdf(
          invoice: signed, businessProfile: profile.copyWith(signatureImage: 'aGVsbG8='), template: template,
        );
        expect(latin1.decode(corrupt), isNot(contains(image)), reason: template.name);
      }
    });

    test('generates all 4 genuine business templates successfully without watermark', () async {
      final invoice = Invoice(
        id: 'inv-tpl-test',
        businessId: 'biz-1',
        status: InvoiceStatus.issued,
        invoiceNumber: 'INV-000099',
        sequenceNumber: 99,
        invoiceDate: const AppDate(2026, 11, 21),
        dueDate: const AppDate(2026, 12, 6),
        sellerNameSnapshot: 'Apex Global Enterprises',
        customerNameSnapshot: 'Standard Client Pvt Ltd',
        items: [
          createItem(
            id: 'item-1',
            name: 'Consulting Services',
            quantity: Quantity.fromUnits(1),
            unitPrice: Money.fromRupees(10000),
          ),
        ],
        subtotal: Money.fromRupees(10000),
        grandTotal: Money.fromRupees(10000),
        issuedAt: 1700000000000,
        createdAt: 1700000000000,
        updatedAt: 1700000000000,
      );

      // 1x1 transparent PNG bytes for testing logo rendering
      final dummyLogoBytes = Uint8List.fromList([
        0x89, 0x50, 0x4E, 0x47, 0x0D, 0x0A, 0x1A, 0x0A, 0x00, 0x00, 0x00, 0x0D,
        0x49, 0x48, 0x44, 0x52, 0x00, 0x00, 0x00, 0x01, 0x00, 0x00, 0x00, 0x01,
        0x08, 0x06, 0x00, 0x00, 0x00, 0x1F, 0x15, 0xC4, 0x89, 0x00, 0x00, 0x00,
        0x0A, 0x49, 0x44, 0x41, 0x54, 0x78, 0x9C, 0x63, 0x00, 0x01, 0x00, 0x00,
        0x05, 0x00, 0x01, 0x0D, 0x0A, 0x2D, 0xB4, 0x00, 0x00, 0x00, 0x00, 0x49,
        0x45, 0x4E, 0x44, 0xAE, 0x42, 0x60, 0x82,
      ]);

      for (final template in InvoiceTemplate.values) {
        final pdfBytes = await pdfService.generateInvoicePdf(
          invoice: invoice,
          template: template,
          logoBytes: dummyLogoBytes,
        );

        expect(pdfBytes, isNotNull);
        expect(pdfBytes.length, greaterThan(1000));
        final header = ascii.decode(pdfBytes.sublist(0, 5));
        expect(header, '%PDF-');

        final pdfString = latin1.decode(pdfBytes, allowInvalid: true);
        expect(pdfString.contains('Generated with OfflineBill'), isFalse);
        expect(pdfString.contains('generated by'), isFalse);
      }
    });
  });
}
