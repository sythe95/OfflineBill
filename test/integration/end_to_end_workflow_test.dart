import 'dart:convert';
import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:offline_bill/core/dates/app_date.dart';
import 'package:offline_bill/core/money/money.dart';
import 'package:offline_bill/core/quantity/quantity.dart';
import 'package:offline_bill/database/app_database.dart';
import 'package:offline_bill/features/backup/data/cryptography_backup_crypto.dart';
import 'package:offline_bill/features/backup/data/drift_backup_repository.dart';
import 'package:offline_bill/features/business_profile/data/drift_business_profile_repository.dart';
import 'package:offline_bill/features/business_profile/domain/business_profile.dart';
import 'package:offline_bill/features/customers/data/drift_customer_repository.dart';
import 'package:offline_bill/features/customers/domain/customer.dart';
import 'package:offline_bill/features/dashboard/domain/dashboard_summary.dart';
import 'package:offline_bill/features/invoices/data/drift_invoice_repository.dart';
import 'package:offline_bill/features/invoices/domain/additional_charge.dart';
import 'package:offline_bill/features/invoices/domain/discount.dart';
import 'package:offline_bill/features/invoices/domain/invoice.dart';
import 'package:offline_bill/features/invoices/domain/invoice_calculator.dart';
import 'package:offline_bill/features/invoices/domain/invoice_item.dart';
import 'package:offline_bill/features/invoices/domain/invoice_line.dart';
import 'package:offline_bill/features/invoices/domain/invoice_status.dart';
import 'package:offline_bill/features/services/data/drift_product_service_repository.dart';
import 'package:offline_bill/features/services/domain/product_service.dart';
import 'package:offline_bill/shared/pdf/invoice_pdf_service.dart';
import 'package:pdf/widgets.dart' as pw;

void main() {
  group('End-to-End Local MVP Workflow Integration Test', () {
    late AppDatabase db;
    late DriftBusinessProfileRepository profileRepo;
    late DriftCustomerRepository customerRepo;
    late DriftProductServiceRepository serviceRepo;
    late DriftInvoiceRepository invoiceRepo;
    late DriftBackupRepository backupRepo;
    late StandardInvoicePdfService pdfService;

    setUp(() async {
      db = AppDatabase.inMemory();
      profileRepo = DriftBusinessProfileRepository(db);
      customerRepo = DriftCustomerRepository(db);
      serviceRepo = DriftProductServiceRepository(db);
      invoiceRepo = DriftInvoiceRepository(db);
      backupRepo = DriftBackupRepository(
        db: db,
        crypto: const CryptographyBackupCrypto(iterations: 1000),
      );

      final regBytes = await File('assets/fonts/roboto-regular.ttf').readAsBytes();
      final boldBytes = await File('assets/fonts/roboto-bold.ttf').readAsBytes();
      pdfService = StandardInvoicePdfService(
        regularFont: pw.Font.ttf(regBytes.buffer.asByteData()),
        boldFont: pw.Font.ttf(boldBytes.buffer.asByteData()),
      );
    });

    tearDown(() async {
      await db.close();
    });

    test('complete offline lifecycle: setup -> invoice -> PDF -> dashboard -> encrypted backup/restore',
        () async {
      final now = DateTime.now().toUtc().millisecondsSinceEpoch;
      const bizId = 'biz_e2e_1';
      const today = AppDate(2026, 11, 25);
      const due = AppDate(2026, 12, 5);

      // 1. Setup business profile
      final profile = await profileRepo.createProfile(
        BusinessProfile(
          id: bizId,
          businessName: 'Bharat Technical Services',
          phone: '+91 9876543210',
          email: 'billing@bharattech.in',
          invoicePrefix: 'BTS',
          defaultTerms: 'Thank you for your business.',
          createdAt: now,
          updatedAt: now,
        ),
      );

      // 2. Create customer & service master records
      final customer = await customerRepo.createCustomer(
        Customer(
          id: 'cust_e2e_1',
          businessId: bizId,
          displayName: 'Mehta Logistics',
          phone: '+91 9123456789',
          city: 'Pune',
          createdAt: now,
          updatedAt: now,
        ),
      );

      final service = await serviceRepo.createProductService(
        ProductService(
          id: 'svc_e2e_1',
          businessId: bizId,
          name: 'Annual HVAC Maintenance',
          unitLabel: 'visit',
          defaultUnitPrice: Money.fromRupees(2500),
          createdAt: now,
          updatedAt: now,
        ),
      );

      // 3. Calculate and save draft invoice (2 visits * ₹2,500 - 10% invoice discount + ₹500 travel charge)
      //    5000 - 500 + 500 = ₹5,000 exact total
      final lineInputs = [
        InvoiceLineInput(
          id: 'line_e2e_1',
          lineOrder: 0,
          productServiceId: service.id,
          name: service.name,
          unitLabel: service.unitLabel,
          quantity: Quantity.fromUnits(2),
          unitPrice: service.defaultUnitPrice,
        ),
      ];
      final charges = [
        AdditionalCharge(
          id: 'chg_e2e_1',
          label: 'Site Travel Charge',
          amount: Money.fromRupees(500),
        ),
      ];

      final calc = InvoiceCalculator.calculateInvoice(
        lines: lineInputs,
        invoiceDiscount: Discount.percent(1000), // 10.00%
        charges: charges,
        dueDate: due,
        asOfDate: today,
      );

      expect(calc.grandTotal, equals(Money.fromRupees(5000)));

      final draftInvoice = Invoice(
        id: 'inv_e2e_1',
        businessId: bizId,
        customerId: customer.id,
        status: InvoiceStatus.draft,
        invoiceDate: today,
        dueDate: due,
        sellerNameSnapshot: profile.businessName,
        customerNameSnapshot: customer.displayName,
        customerPhoneSnapshot: customer.phone,
        termsSnapshot: profile.defaultTerms,
        items: calc.lines
            .map(
              (l) => InvoiceItem(
                id: l.id,
                invoiceId: 'inv_e2e_1',
                productServiceId: l.productServiceId,
                lineOrder: l.lineOrder,
                nameSnapshot: l.name,
                unitLabelSnapshot: l.unitLabel,
                quantity: l.quantity,
                unitPrice: l.unitPrice,
                grossAmount: l.grossAmount,
                discount: l.discount,
                discountAmount: l.discountAmount,
                netBeforeInvoiceDiscount: l.netBeforeInvoiceDiscount,
                invoiceDiscountShare: l.allocatedInvoiceDiscount,
                taxableAmount: l.taxableAmount,
                taxAmount: l.taxAmount,
                lineTotal: l.lineTotal,
                createdAt: now,
                updatedAt: now,
              ),
            )
            .toList(),
        charges: charges,
        subtotal: calc.subtotal,
        itemDiscountTotal: calc.itemDiscountTotal,
        invoiceDiscountInput: Discount.percent(1000),
        invoiceDiscount: calc.invoiceDiscount,
        chargesTotal: calc.chargesTotal,
        taxTotal: calc.taxTotal,
        roundingAdjustment: calc.roundingAdjustment,
        grandTotal: calc.grandTotal,
        createdAt: now,
        updatedAt: now,
      );

      await invoiceRepo.saveDraft(draftInvoice);

      // 4. Issue invoice -> verify immutable numbering & snapshot isolation
      final issued = await invoiceRepo.issueInvoice(
        draftId: draftInvoice.id,
        sellerProfile: profile,
      );

      expect(issued.isIssued, isTrue);
      expect(issued.invoiceNumber, equals('BTS-000001'));
      expect(issued.grandTotal, equals(Money.fromRupees(5000)));
      expect(issued.status, equals(InvoiceStatus.issued));

      // Mutate master profile & customer -> verify issued invoice snapshot stays frozen
      await profileRepo.updateProfile(
        profile.copyWith(businessName: 'Bharat Technical Corp', updatedAt: now + 10),
      );
      await customerRepo.updateCustomer(
        customer.copyWith(displayName: 'Mehta Global Pvt Ltd', updatedAt: now + 10),
      );

      final reloadedIssued = await invoiceRepo.getInvoiceById(issued.id);
      expect(reloadedIssued?.sellerNameSnapshot, equals('Bharat Technical Services'));
      expect(reloadedIssued?.customerNameSnapshot, equals('Mehta Logistics'));

      // 5. Generate offline PDF bytes
      final pdfBytes = await pdfService.generateInvoicePdf(
        invoice: reloadedIssued!,
        businessProfile: profile,
      );
      expect(pdfBytes.length, greaterThan(500));
      expect(utf8.decode(pdfBytes.sublist(0, 5), allowMalformed: true), equals('%PDF-'));

      // 6. Verify dashboard summary totalBilled
      final summary = calculateDashboardSummary(
        await invoiceRepo.getInvoices(businessId: bizId),
      );
      expect(summary.totalBilled, equals(Money.fromRupees(5000)));
      expect(summary.issuedCount, equals(1));

      // 7. Export encrypted backup and restore into a brand new empty database
      const passphrase = 'EndToEndPassphrase!2026';
      final archiveBytes = await backupRepo.createEncryptedBackup(passphrase: passphrase);

      final cleanDb = AppDatabase.inMemory();
      try {
        final cleanBackupRepo = DriftBackupRepository(
          db: cleanDb,
          crypto: const CryptographyBackupCrypto(iterations: 1000),
        );

        final inspection = await cleanBackupRepo.inspectEncryptedBackup(
          archiveBytes: archiveBytes,
          passphrase: passphrase,
        );
        expect(inspection.businessName, equals('Bharat Technical Corp'));
        expect(inspection.invoiceCount, equals(1));
        expect(inspection.customerCount, equals(1));
        expect(inspection.serviceCount, equals(1));

        await cleanBackupRepo.restoreFromEncryptedBackup(
          archiveBytes: archiveBytes,
          passphrase: passphrase,
        );

        // Verify restored state in cleanDb matches identically
        final restoredProfileRepo = DriftBusinessProfileRepository(cleanDb);
        final restoredInvoiceRepo = DriftInvoiceRepository(cleanDb);

        final restoredSeq = await restoredProfileRepo.getSequence(bizId);
        expect(restoredSeq.nextValue, equals(2));

        final restoredInv = await restoredInvoiceRepo.getInvoiceById(issued.id);
        expect(restoredInv, isNotNull);
        expect(restoredInv!.invoiceNumber, equals('BTS-000001'));
        expect(restoredInv.grandTotal, equals(Money.fromRupees(5000)));
        expect(restoredInv.status, equals(InvoiceStatus.issued));
      } finally {
        await cleanDb.close();
      }
    });
  });
}
