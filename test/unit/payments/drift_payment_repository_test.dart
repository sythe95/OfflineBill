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
import 'package:offline_bill/features/invoices/data/drift_invoice_repository.dart';
import 'package:offline_bill/features/invoices/domain/invoice.dart';
import 'package:offline_bill/features/invoices/domain/invoice_item.dart';
import 'package:offline_bill/features/invoices/domain/invoice_status.dart';
import 'package:offline_bill/features/payments/data/drift_payment_repository.dart';
import 'package:offline_bill/features/payments/domain/payment_method.dart';
import 'package:offline_bill/features/payments/domain/payment_status.dart';

void main() {
  late AppDatabase db;
  late DriftInvoiceRepository invoiceRepo;
  late DriftBusinessProfileRepository profileRepo;
  late DriftCustomerRepository customerRepo;
  late DriftPaymentRepository paymentRepo;

  const bizId = 'biz-test-1';
  late BusinessProfile testProfile;
  final now = DateTime.now().toUtc().millisecondsSinceEpoch;
  const testDate = AppDate(2026, 11, 22);

  setUp(() async {
    db = AppDatabase(NativeDatabase.memory());
    invoiceRepo = DriftInvoiceRepository(db);
    profileRepo = DriftBusinessProfileRepository(db);
    customerRepo = DriftCustomerRepository(db);
    paymentRepo = DriftPaymentRepository(db);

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
        city: 'Mumbai',
        createdAt: now,
        updatedAt: now,
      ),
    );
  });

  tearDown(() async {
    await db.close();
  });

  InvoiceItem createTestItem(String invoiceId, {int lineOrder = 0, int rupees = 5000}) {
    return InvoiceItem(
      id: 'item-$invoiceId-$lineOrder',
      invoiceId: invoiceId,
      lineOrder: lineOrder,
      nameSnapshot: 'Consulting Service',
      quantity: Quantity.fromUnits(1),
      unitPrice: Money.fromRupees(rupees),
      grossAmount: Money.fromRupees(rupees),
      discountAmount: Money.zero,
      netBeforeInvoiceDiscount: Money.fromRupees(rupees),
      invoiceDiscountShare: Money.zero,
      taxableAmount: Money.fromRupees(rupees),
      taxAmount: Money.zero,
      lineTotal: Money.fromRupees(rupees),
      createdAt: now,
      updatedAt: now,
    );
  }

  Future<Invoice> createAndIssueInvoice({
    required String id,
    int amountRupees = 5000,
    AppDate? dueDate,
  }) async {
    final draft = Invoice(
      id: id,
      businessId: bizId,
      customerId: 'cust-1',
      customerNameSnapshot: 'Acme Industries',
      invoiceDate: testDate,
      dueDate: dueDate,
      items: [createTestItem(id, rupees: amountRupees)],
      subtotal: Money.fromRupees(amountRupees),
      grandTotal: Money.fromRupees(amountRupees),
      createdAt: now,
      updatedAt: now,
    );

    await invoiceRepo.saveDraft(draft);
    return invoiceRepo.issueInvoice(draftId: id, sellerProfile: testProfile);
  }

  group('DriftPaymentRepository Tests', () {
    test('atomic payment and allocation recording for issued invoice', () async {
      final invoice = await createAndIssueInvoice(id: 'inv-1', amountRupees: 5000);

      final payment = await paymentRepo.recordInvoicePayment(
        businessId: bizId,
        invoiceId: invoice.id,
        customerId: invoice.customerId,
        paymentDate: testDate,
        amount: Money.fromRupees(2000),
        method: PaymentMethod.bankTransfer,
        reference: 'NEFT-123456',
        note: 'First installment',
        idempotencyKey: 'idemp-1',
      );

      expect(payment.id, isNotEmpty);
      expect(payment.amount, Money.fromRupees(2000));
      expect(payment.method, PaymentMethod.bankTransfer);
      expect(payment.reference, 'NEFT-123456');
      expect(payment.note, 'First installment');
      expect(payment.status, PaymentStatus.recorded);

      // Verify active amount paid and balance on invoice
      final activePaid = await paymentRepo.getActiveAmountPaidForInvoice(invoice.id);
      expect(activePaid, Money.fromRupees(2000));

      final updatedInvoice = await invoiceRepo.getInvoiceById(invoice.id);
      expect(updatedInvoice, isNotNull);
      expect(updatedInvoice!.amountPaid, Money.fromRupees(2000));
      expect(updatedInvoice.balanceDue, Money.fromRupees(3000));
      expect(updatedInvoice.derivedStatus, DerivedInvoiceStatus.partiallyPaid);
    });

    test('full payment updates derived status to paid', () async {
      final invoice = await createAndIssueInvoice(id: 'inv-full', amountRupees: 3000);

      await paymentRepo.recordInvoicePayment(
        businessId: bizId,
        invoiceId: invoice.id,
        paymentDate: testDate,
        amount: Money.fromRupees(3000),
        method: PaymentMethod.upi,
        idempotencyKey: 'idemp-full',
      );

      final updatedInvoice = await invoiceRepo.getInvoiceById(invoice.id);
      expect(updatedInvoice!.amountPaid, Money.fromRupees(3000));
      expect(updatedInvoice.balanceDue, Money.zero);
      expect(updatedInvoice.derivedStatus, DerivedInvoiceStatus.paid);
    });

    test('overpayment is strictly rejected without partial record', () async {
      final invoice = await createAndIssueInvoice(id: 'inv-over', amountRupees: 2000);

      // Attempt payment of 2500 on 2000 balance
      expect(
        () => paymentRepo.recordInvoicePayment(
          businessId: bizId,
          invoiceId: invoice.id,
          paymentDate: testDate,
          amount: Money.fromRupees(2500),
          method: PaymentMethod.cash,
          idempotencyKey: 'idemp-over',
        ),
        throwsA(isA<ValidationFailure>().having((e) => e.code, 'code', 'OVERPAYMENT_REJECTED')),
      );

      // Verify no payment or allocation was saved
      final activePaid = await paymentRepo.getActiveAmountPaidForInvoice(invoice.id);
      expect(activePaid, Money.zero);

      final payments = await paymentRepo.getPaymentsForInvoice(invoice.id);
      expect(payments, isEmpty);
    });

    test('zero or negative payment amounts are rejected', () async {
      final invoice = await createAndIssueInvoice(id: 'inv-neg', amountRupees: 1000);

      expect(
        () => paymentRepo.recordInvoicePayment(
          businessId: bizId,
          invoiceId: invoice.id,
          paymentDate: testDate,
          amount: Money.zero,
          method: PaymentMethod.cash,
          idempotencyKey: 'idemp-zero',
        ),
        throwsA(isA<ValidationFailure>().having((e) => e.code, 'code', 'NON_POSITIVE_PAYMENT_AMOUNT')),
      );

      expect(
        () => paymentRepo.recordInvoicePayment(
          businessId: bizId,
          invoiceId: invoice.id,
          paymentDate: testDate,
          amount: const Money.fromPaise(-100),
          method: PaymentMethod.cash,
          idempotencyKey: 'idemp-neg',
        ),
        throwsA(isA<ValidationFailure>().having((e) => e.code, 'code', 'NON_POSITIVE_PAYMENT_AMOUNT')),
      );
    });

    test('duplicate idempotency key is rejected per business', () async {
      final invoice = await createAndIssueInvoice(id: 'inv-dup', amountRupees: 5000);

      await paymentRepo.recordInvoicePayment(
        businessId: bizId,
        invoiceId: invoice.id,
        paymentDate: testDate,
        amount: Money.fromRupees(1000),
        method: PaymentMethod.cash,
        idempotencyKey: 'duplicate-key-1',
      );

      // Attempt second payment with identical idempotency key
      expect(
        () => paymentRepo.recordInvoicePayment(
          businessId: bizId,
          invoiceId: invoice.id,
          paymentDate: testDate,
          amount: Money.fromRupees(1000),
          method: PaymentMethod.cash,
          idempotencyKey: 'duplicate-key-1',
        ),
        throwsA(isA<ValidationFailure>().having((e) => e.code, 'code', 'DUPLICATE_IDEMPOTENCY_KEY')),
      );
    });

    test('payment on draft or cancelled invoice is rejected', () async {
      // 1. Draft invoice
      const draftId = 'draft-test';
      final draft = Invoice(
        id: draftId,
        businessId: bizId,
        customerNameSnapshot: 'Acme',
        invoiceDate: testDate,
        items: [createTestItem(draftId)],
        subtotal: Money.fromRupees(5000),
        grandTotal: Money.fromRupees(5000),
        createdAt: now,
        updatedAt: now,
      );
      await invoiceRepo.saveDraft(draft);

      expect(
        () => paymentRepo.recordInvoicePayment(
          businessId: bizId,
          invoiceId: draftId,
          paymentDate: testDate,
          amount: Money.fromRupees(500),
          method: PaymentMethod.cash,
          idempotencyKey: 'draft-pay-key',
        ),
        throwsA(isA<ValidationFailure>().having((e) => e.code, 'code', 'CANNOT_PAY_DRAFT')),
      );

      // 2. Cancelled invoice
      final issued = await createAndIssueInvoice(id: 'inv-to-cancel', amountRupees: 1000);
      await invoiceRepo.cancelInvoice(id: issued.id, reason: 'Agreement terminated');

      expect(
        () => paymentRepo.recordInvoicePayment(
          businessId: bizId,
          invoiceId: issued.id,
          paymentDate: testDate,
          amount: Money.fromRupees(500),
          method: PaymentMethod.cash,
          idempotencyKey: 'cancelled-pay-key',
        ),
        throwsA(isA<ValidationFailure>().having((e) => e.code, 'code', 'CANNOT_PAY_CANCELLED')),
      );
    });

    test('business mismatch between payment and invoice is rejected', () async {
      final invoice = await createAndIssueInvoice(id: 'inv-biz-mismatch', amountRupees: 2000);

      expect(
        () => paymentRepo.recordInvoicePayment(
          businessId: 'other-biz-999',
          invoiceId: invoice.id,
          paymentDate: testDate,
          amount: Money.fromRupees(500),
          method: PaymentMethod.cash,
          idempotencyKey: 'biz-mismatch-key',
        ),
        throwsA(isA<ValidationFailure>().having((e) => e.code, 'code', 'BUSINESS_MISMATCH')),
      );
    });

    test('voiding payment requires non-blank reason, marks voided, and reopens balance', () async {
      final invoice = await createAndIssueInvoice(id: 'inv-void-test', amountRupees: 5000);

      final payment = await paymentRepo.recordInvoicePayment(
        businessId: bizId,
        invoiceId: invoice.id,
        paymentDate: testDate,
        amount: Money.fromRupees(2000),
        method: PaymentMethod.upi,
        idempotencyKey: 'pay-to-void-1',
      );

      var inv = await invoiceRepo.getInvoiceById(invoice.id);
      expect(inv!.amountPaid, Money.fromRupees(2000));
      expect(inv.balanceDue, Money.fromRupees(3000));

      // Attempt void without reason
      expect(
        () => paymentRepo.voidPayment(paymentId: payment.id, reason: '   '),
        throwsA(isA<ValidationFailure>().having((e) => e.code, 'code', 'MISSING_VOID_REASON')),
      );

      // Void with valid reason
      final voided = await paymentRepo.voidPayment(
        paymentId: payment.id,
        reason: 'Client cancelled UPI transfer; charge refunded',
      );

      expect(voided.status, PaymentStatus.voided);
      expect(voided.isVoided, isTrue);
      expect(voided.voidReason, 'Client cancelled UPI transfer; charge refunded');
      expect(voided.voidedAt, isNotNull);

      // Verify active amount paid is now 0 and balance restored to 5000
      final activePaid = await paymentRepo.getActiveAmountPaidForInvoice(invoice.id);
      expect(activePaid, Money.zero);

      inv = await invoiceRepo.getInvoiceById(invoice.id);
      expect(inv!.amountPaid, Money.zero);
      expect(inv.balanceDue, Money.fromRupees(5000));
      expect(inv.derivedStatus, DerivedInvoiceStatus.unpaid);

      // Audit row is preserved in payment history
      final history = await paymentRepo.getPaymentsForInvoice(invoice.id);
      expect(history.length, 1);
      expect(history.first.status, PaymentStatus.voided);
      expect(history.first.amount, Money.fromRupees(2000));

      // Cannot void an already voided payment
      expect(
        () => paymentRepo.voidPayment(paymentId: payment.id, reason: 'Another reason'),
        throwsA(isA<ValidationFailure>().having((e) => e.code, 'code', 'ALREADY_VOIDED')),
      );
    });

    test('issued invoice can be cancelled freely even when legacy payment history exists', () async {
      final invoice = await createAndIssueInvoice(id: 'inv-cancel-allowed', amountRupees: 4000);

      await paymentRepo.recordInvoicePayment(
        businessId: bizId,
        invoiceId: invoice.id,
        paymentDate: testDate,
        amount: Money.fromRupees(1000),
        method: PaymentMethod.cash,
        idempotencyKey: 'cancel-allow-key',
      );

      await invoiceRepo.cancelInvoice(
        id: invoice.id,
        reason: 'Cancelled without payment blocker',
      );
      final cancelled = await invoiceRepo.getInvoiceById(invoice.id);
      expect(cancelled, isNotNull);
      expect(cancelled!.status, InvoiceStatus.cancelled);
      expect(cancelled.cancellationReason, 'Cancelled without payment blocker');
    });

    test('real-time stream watchPaymentsForInvoice and watchActiveAmountPaidForInvoice', () async {
      final invoice = await createAndIssueInvoice(id: 'inv-stream', amountRupees: 6000);

      final paymentsStream = paymentRepo.watchPaymentsForInvoice(invoice.id);
      final activePaidStream = paymentRepo.watchActiveAmountPaidForInvoice(invoice.id);

      expect(
        activePaidStream,
        emitsInOrder([
          Money.zero, // initial
          Money.fromRupees(2000), // after payment 1
          Money.fromRupees(5000), // after payment 2
          Money.fromRupees(2000), // after payment 2 voided
        ]),
      );

      await paymentRepo.recordInvoicePayment(
        businessId: bizId,
        invoiceId: invoice.id,
        paymentDate: testDate,
        amount: Money.fromRupees(2000),
        method: PaymentMethod.bankTransfer,
        idempotencyKey: 'stream-key-1',
      );

      final p2 = await paymentRepo.recordInvoicePayment(
        businessId: bizId,
        invoiceId: invoice.id,
        paymentDate: testDate,
        amount: Money.fromRupees(3000),
        method: PaymentMethod.upi,
        idempotencyKey: 'stream-key-2',
      );

      await paymentRepo.voidPayment(
        paymentId: p2.id,
        reason: 'Payment failed at bank',
      );

      final history = await paymentsStream.first;
      expect(history.length, 2);
    });
  });
}
