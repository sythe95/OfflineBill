import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:offline_bill/core/dates/app_date.dart';
import 'package:offline_bill/core/errors/app_failure.dart';
import 'package:offline_bill/core/money/money.dart';
import 'package:offline_bill/core/quantity/quantity.dart';
import 'package:offline_bill/database/app_database.dart';
import 'package:offline_bill/features/business_profile/data/drift_business_profile_repository.dart';
import 'package:offline_bill/features/business_profile/domain/business_profile.dart';
import 'package:offline_bill/features/customers/data/drift_customer_repository.dart';
import 'package:offline_bill/features/customers/domain/customer.dart';
import 'package:offline_bill/features/customers/data/drift_customer_statement.dart';
import 'package:offline_bill/features/customers/domain/customer_statement.dart';
import 'package:offline_bill/features/payments/data/drift_payment_repository.dart';
import 'package:offline_bill/features/payments/domain/payment_method.dart';
import 'package:offline_bill/features/invoices/data/drift_invoice_repository.dart';
import 'package:offline_bill/features/invoices/domain/additional_charge.dart';
import 'package:offline_bill/features/invoices/domain/invoice.dart';
import 'package:offline_bill/features/invoices/domain/invoice_item.dart';
import 'package:offline_bill/features/invoices/domain/invoice_status.dart';

void main() {
  late AppDatabase db;
  late DriftInvoiceRepository invoiceRepo;
  late DriftBusinessProfileRepository profileRepo;
  late DriftCustomerRepository customerRepo;

  const bizId = 'biz-test-1';
  late BusinessProfile testProfile;
  final now = DateTime.now().toUtc().millisecondsSinceEpoch;
  const testDate = AppDate(2026, 11, 21);

  setUp(() async {
    db = AppDatabase(NativeDatabase.memory());
    invoiceRepo = DriftInvoiceRepository(db);
    profileRepo = DriftBusinessProfileRepository(db);
    customerRepo = DriftCustomerRepository(db);

    testProfile = await profileRepo.createProfile(
      BusinessProfile(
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
        createdAt: now,
        updatedAt: now,
      ),
    );

    await customerRepo.createCustomer(
      Customer(
        id: 'cust-1',
        businessId: bizId,
        displayName: 'Acme Industries',
        phone: '+91 9999888877',
        email: 'accounts@acme.com',
        addressLine1: '11 Hill Road',
        city: 'Mumbai',
        postalCode: '400050',
        createdAt: now,
        updatedAt: now,
      ),
    );
  });

  tearDown(() async {
    await db.close();
  });

  InvoiceItem createTestItem(String invoiceId, {int lineOrder = 0}) {
    return InvoiceItem(
      id: 'item-$invoiceId-$lineOrder',
      invoiceId: invoiceId,
      lineOrder: lineOrder,
      nameSnapshot: 'Design Service $lineOrder',
      quantity: Quantity.fromUnits(2),
      unitPrice: Money.fromRupees(1500),
      grossAmount: Money.fromRupees(3000),
      discountAmount: Money.zero,
      netBeforeInvoiceDiscount: Money.fromRupees(3000),
      taxableAmount: Money.fromRupees(3000),
      lineTotal: Money.fromRupees(3000),
      createdAt: now,
      updatedAt: now,
    );
  }

  group('DriftInvoiceRepository Draft Operations', () {
    test('saveDraft creates new draft with lines and adjustments', () async {
      final draft = Invoice(
        id: 'draft-1',
        businessId: bizId,
        customerId: 'cust-1',
        invoiceDate: testDate,
        customerNameSnapshot: 'Acme Industries',
        items: [createTestItem('draft-1', lineOrder: 0)],
        charges: [
          AdditionalCharge(id: 'ch-1', label: 'Delivery', amount: Money.fromRupees(200)),
        ],
        subtotal: Money.fromRupees(3000),
        chargesTotal: Money.fromRupees(200),
        grandTotal: Money.fromRupees(3200),
        createdAt: now,
        updatedAt: now,
      );

      await invoiceRepo.saveDraft(draft);
      final retrieved = await invoiceRepo.getInvoiceById('draft-1');

      expect(retrieved, isNotNull);
      expect(retrieved!.id, 'draft-1');
      expect(retrieved.status, InvoiceStatus.draft);
      expect(retrieved.items.length, 1);
      expect(retrieved.items.first.nameSnapshot, 'Design Service 0');
      expect(retrieved.charges.length, 1);
      expect(retrieved.charges.first.label, 'Delivery');
      expect(retrieved.grandTotal, Money.fromRupees(3200));
    });

    test('saveDraft updates existing draft and replaces lines', () async {
      final draft = Invoice(
        id: 'draft-1',
        businessId: bizId,
        customerId: 'cust-1',
        invoiceDate: testDate,
        customerNameSnapshot: 'Acme Industries',
        items: [createTestItem('draft-1', lineOrder: 0)],
        subtotal: Money.fromRupees(3000),
        grandTotal: Money.fromRupees(3000),
        createdAt: now,
        updatedAt: now,
      );
      await invoiceRepo.saveDraft(draft);

      final updatedDraft = draft.copyWith(
        items: [
          createTestItem('draft-1', lineOrder: 0),
          createTestItem('draft-1', lineOrder: 1),
        ],
        subtotal: Money.fromRupees(6000),
        grandTotal: Money.fromRupees(6000),
        updatedAt: now + 1000,
      );
      await invoiceRepo.saveDraft(updatedDraft);

      final retrieved = await invoiceRepo.getInvoiceById('draft-1');
      expect(retrieved!.items.length, 2);
      expect(retrieved.grandTotal, Money.fromRupees(6000));
    });

    test('deleteDraft removes draft and cascade items', () async {
      final draft = Invoice(
        id: 'draft-1',
        businessId: bizId,
        customerId: 'cust-1',
        invoiceDate: testDate,
        customerNameSnapshot: 'Acme Industries',
        items: [createTestItem('draft-1', lineOrder: 0)],
        createdAt: now,
        updatedAt: now,
      );
      await invoiceRepo.saveDraft(draft);

      await invoiceRepo.deleteDraft('draft-1');
      final retrieved = await invoiceRepo.getInvoiceById('draft-1');
      expect(retrieved, isNull);
    });

    test('deleteDraft throws if trying to delete an issued invoice', () async {
      final draft = Invoice(
        id: 'draft-1',
        businessId: bizId,
        customerId: 'cust-1',
        invoiceDate: testDate,
        customerNameSnapshot: 'Acme Industries',
        items: [createTestItem('draft-1', lineOrder: 0)],
        createdAt: now,
        updatedAt: now,
      );
      await invoiceRepo.saveDraft(draft);
      await invoiceRepo.issueInvoice(draftId: 'draft-1', sellerProfile: testProfile);

      expect(
        () => invoiceRepo.deleteDraft('draft-1'),
        throwsA(isA<ValidationFailure>().having((e) => e.code, 'code', 'CANNOT_DELETE_NON_DRAFT')),
      );
    });
  });

  group('DriftInvoiceRepository Issue and Sequence Operations', () {
    test('issueInvoice atomically assigns invoice number and freezes snapshots', () async {
      final draft = Invoice(
        id: 'draft-1',
        businessId: bizId,
        customerId: 'cust-1',
        invoiceDate: testDate,
        customerNameSnapshot: 'Acme Industries',
        items: [createTestItem('draft-1', lineOrder: 0)],
        subtotal: Money.fromRupees(3000),
        grandTotal: Money.fromRupees(3000),
        createdAt: now,
        updatedAt: now,
      );
      await invoiceRepo.saveDraft(draft);

      final issued = await invoiceRepo.issueInvoice(
        draftId: 'draft-1',
        sellerProfile: testProfile,
      );

      expect(issued.status, InvoiceStatus.issued);
      expect(issued.sequenceNumber, 1);
      expect(issued.invoiceNumber, 'INV-000001');
      expect(issued.sellerNameSnapshot, 'Apex Studio');
      expect(issued.sellerPhoneSnapshot, '+91 9876543210');
      expect(issued.sellerEmailSnapshot, 'billing@apexstudio.in');
      expect(issued.sellerAddressSnapshot, contains('42 MG Road, Bengaluru'));
      expect(issued.termsSnapshot, 'Payment due in 15 days');
      expect(issued.issuedAt, isNotNull);

      // Verify sequence was incremented to 2 in DB
      final seq = await (db.select(db.invoiceSequencesTable)
            ..where((tbl) => tbl.businessId.equals(bizId)))
          .getSingle();
      expect(seq.nextValue, 2);
    });

    test('fills missing customer contact snapshots and freezes them on issue', () async {
      await invoiceRepo.saveDraft(Invoice(
        id: 'contact', businessId: bizId, customerId: 'cust-1',
        invoiceDate: testDate, customerNameSnapshot: 'Acme Industries',
        items: [createTestItem('contact')], createdAt: now, updatedAt: now,
      ));
      final invoice = await invoiceRepo.issueInvoice(draftId: 'contact', sellerProfile: testProfile);
      expect(invoice.customerPhoneSnapshot, '+91 9999888877');
      expect(invoice.customerEmailSnapshot, 'accounts@acme.com');
      expect(invoice.customerAddressSnapshot, '11 Hill Road, Mumbai, 400050');

      final customer = (await customerRepo.getCustomerById('cust-1'))!;
      await customerRepo.updateCustomer(customer.copyWith(addressLine1: '22 New Road'));
      expect((await invoiceRepo.getInvoiceById('contact'))!.customerAddressSnapshot,
          '11 Hill Road, Mumbai, 400050');
    });

    test('customer statement includes payments and reversals on their own dates', () async {
      const billedOn = AppDate(2024, 1, 2);
      const paidOn = AppDate(2024, 1, 5);
      for (final (id, customerId) in [
        ('billed', 'cust-1'), ('unlinked', null), ('draft', 'cust-1'),
      ]) {
        await invoiceRepo.saveDraft(Invoice(
          id: id, businessId: bizId, customerId: customerId, invoiceDate: billedOn,
          customerNameSnapshot: 'Acme Industries', items: [createTestItem(id)],
          grandTotal: const Money.fromPaise(300000), createdAt: now, updatedAt: now,
        ));
        if (id != 'draft') await invoiceRepo.issueInvoice(draftId: id, sellerProfile: testProfile);
      }

      final payments = DriftPaymentRepository(db);
      final payment = await payments.recordInvoicePayment(
        businessId: bizId, invoiceId: 'billed', paymentDate: paidOn,
        amount: const Money.fromPaise(100000), method: PaymentMethod.upi,
        reference: 'TRANSFER-42', idempotencyKey: 'statement-payment',
      );
      await payments.voidPayment(paymentId: payment.id, reason: 'Duplicate entry');
      await invoiceRepo.cancelInvoice(id: 'billed', reason: 'Reissued');

      final transactions = await watchCustomerTransactions(
        db, businessId: bizId, customerId: 'cust-1',
      ).first;
      expect(transactions, hasLength(4));
      expect(transactions.map((t) => t.invoiceId).toSet(), {'billed'});

      final paymentDay = CustomerStatement(transactions, from: paidOn, through: paidOn);
      expect(paymentDay.openingBalance.paise, 300000);
      expect(paymentDay.netBilled.paise, 0);
      expect(paymentDay.netReceived.paise, 100000);
      expect(paymentDay.entries.single.transaction.method, PaymentMethod.upi);
      expect(paymentDay.entries.single.transaction.matches('transfer-42'), isTrue);
      expect(paymentDay.closingBalance.paise, 200000);

      final all = CustomerStatement(transactions);
      expect(all.entries.map((e) => e.transaction.kind), [
        StatementTransactionKind.invoice, StatementTransactionKind.payment,
        StatementTransactionKind.voidedPayment, StatementTransactionKind.cancellation,
      ]);
      expect(all.closingBalance, Money.zero);
    });

    test('subsequent issued invoice receives incremented sequence number', () async {
      final draft1 = Invoice(
        id: 'draft-1',
        businessId: bizId,
        invoiceDate: testDate,
        customerNameSnapshot: 'Acme',
        items: [createTestItem('draft-1')],
        createdAt: now,
        updatedAt: now,
      );
      final draft2 = Invoice(
        id: 'draft-2',
        businessId: bizId,
        invoiceDate: testDate,
        customerNameSnapshot: 'Beta Corp',
        items: [createTestItem('draft-2')],
        createdAt: now,
        updatedAt: now,
      );

      await invoiceRepo.saveDraft(draft1);
      await invoiceRepo.saveDraft(draft2);

      final inv1 = await invoiceRepo.issueInvoice(draftId: 'draft-1', sellerProfile: testProfile);
      final inv2 = await invoiceRepo.issueInvoice(draftId: 'draft-2', sellerProfile: testProfile);

      expect(inv1.invoiceNumber, 'INV-000001');
      expect(inv2.invoiceNumber, 'INV-000002');
      expect(inv2.sequenceNumber, 2);
    });

    test('snapshot isolation: profile updates do not mutate existing issued invoice snapshot', () async {
      final draft = Invoice(
        id: 'draft-1',
        businessId: bizId,
        invoiceDate: testDate,
        customerNameSnapshot: 'Acme',
        items: [createTestItem('draft-1')],
        createdAt: now,
        updatedAt: now,
      );
      await invoiceRepo.saveDraft(draft);
      await invoiceRepo.issueInvoice(draftId: 'draft-1', sellerProfile: testProfile);

      // Update business profile
      await profileRepo.updateProfile(
        testProfile.copyWith(businessName: 'Changed Business Name Inc'),
      );

      // Re-fetch issued invoice
      final refetched = await invoiceRepo.getInvoiceById('draft-1');
      expect(refetched!.sellerNameSnapshot, 'Apex Studio');
      expect(refetched.sellerNameSnapshot, isNot('Changed Business Name Inc'));
    });

    test('saveDraft rejects editing an issued invoice', () async {
      final draft = Invoice(
        id: 'draft-1',
        businessId: bizId,
        invoiceDate: testDate,
        customerNameSnapshot: 'Acme',
        items: [createTestItem('draft-1')],
        createdAt: now,
        updatedAt: now,
      );
      await invoiceRepo.saveDraft(draft);
      final issued = await invoiceRepo.issueInvoice(draftId: 'draft-1', sellerProfile: testProfile);

      expect(
        () => invoiceRepo.saveDraft(issued.copyWith(subtotal: Money.fromRupees(9999))),
        throwsA(isA<ValidationFailure>().having((e) => e.code, 'code', 'INVOICE_NOT_EDITABLE')),
      );
    });
  });

  group('DriftInvoiceRepository Cancellation Operations', () {
    test('cancelInvoice marks issued invoice as cancelled and preserves number and reason', () async {
      final draft = Invoice(
        id: 'draft-1',
        businessId: bizId,
        invoiceDate: testDate,
        customerNameSnapshot: 'Acme',
        items: [createTestItem('draft-1')],
        createdAt: now,
        updatedAt: now,
      );
      await invoiceRepo.saveDraft(draft);
      await invoiceRepo.issueInvoice(draftId: 'draft-1', sellerProfile: testProfile);

      await invoiceRepo.cancelInvoice(
        id: 'draft-1',
        reason: 'Client cancelled contract before work began',
      );

      final cancelled = await invoiceRepo.getInvoiceById('draft-1');
      expect(cancelled!.status, InvoiceStatus.cancelled);
      expect(cancelled.isCancelled, isTrue);
      expect(cancelled.invoiceNumber, 'INV-000001'); // Number preserved!
      expect(cancelled.cancellationReason, 'Client cancelled contract before work began');
      expect(cancelled.cancelledAt, isNotNull);
    });

    test('cancelInvoice throws if cancelling a draft or already cancelled invoice', () async {
      final draft = Invoice(
        id: 'draft-1',
        businessId: bizId,
        invoiceDate: testDate,
        customerNameSnapshot: 'Acme',
        items: [createTestItem('draft-1')],
        createdAt: now,
        updatedAt: now,
      );
      await invoiceRepo.saveDraft(draft);

      expect(
        () => invoiceRepo.cancelInvoice(id: 'draft-1', reason: 'Some reason'),
        throwsA(isA<ValidationFailure>().having((e) => e.code, 'code', 'CANNOT_CANCEL_DRAFT')),
      );

      await invoiceRepo.issueInvoice(draftId: 'draft-1', sellerProfile: testProfile);
      await invoiceRepo.cancelInvoice(id: 'draft-1', reason: 'First cancel');

      expect(
        () => invoiceRepo.cancelInvoice(id: 'draft-1', reason: 'Second cancel'),
        throwsA(isA<ValidationFailure>().having((e) => e.code, 'code', 'ALREADY_CANCELLED')),
      );
    });
  });
}
