import 'package:flutter_test/flutter_test.dart';
import 'package:offline_bill/core/dates/app_date.dart';
import 'package:offline_bill/core/errors/app_failure.dart';
import 'package:offline_bill/core/money/money.dart';
import 'package:offline_bill/features/payments/domain/payment.dart';
import 'package:offline_bill/features/payments/domain/payment_allocation.dart';
import 'package:offline_bill/features/payments/domain/payment_method.dart';
import 'package:offline_bill/features/payments/domain/payment_status.dart';

void main() {
  group('Payment Domain Validation Tests', () {
    final now = DateTime.now().toUtc().millisecondsSinceEpoch;

    test('valid recorded payment constructs successfully', () {
      final payment = Payment(
        id: 'pay-1',
        businessId: 'biz-1',
        customerId: 'cust-1',
        paymentDate: const AppDate(2026, 11, 22),
        amount: Money.fromRupees(150),
        method: PaymentMethod.upi,
        reference: '  UPI-REF-9988  ',
        note: '  Initial installment  ',
        idempotencyKey: 'idemp-1',
        createdAt: now,
        updatedAt: now,
      );

      expect(payment.id, 'pay-1');
      expect(payment.amount, Money.fromRupees(150));
      expect(payment.method, PaymentMethod.upi);
      expect(payment.reference, 'UPI-REF-9988');
      expect(payment.note, 'Initial installment');
      expect(payment.status, PaymentStatus.recorded);
      expect(payment.isRecorded, isTrue);
      expect(payment.isVoided, isFalse);
    });

    test('rejects empty payment ID, business ID, or idempotency key', () {
      expect(
        () => Payment(
          id: '   ',
          businessId: 'biz-1',
          paymentDate: const AppDate(2026, 11, 22),
          amount: Money.fromRupees(100),
          method: PaymentMethod.cash,
          idempotencyKey: 'key-1',
          createdAt: now,
          updatedAt: now,
        ),
        throwsA(isA<ValidationFailure>().having((e) => e.code, 'code', 'EMPTY_PAYMENT_ID')),
      );

      expect(
        () => Payment(
          id: 'pay-1',
          businessId: '',
          paymentDate: const AppDate(2026, 11, 22),
          amount: Money.fromRupees(100),
          method: PaymentMethod.cash,
          idempotencyKey: 'key-1',
          createdAt: now,
          updatedAt: now,
        ),
        throwsA(isA<ValidationFailure>().having((e) => e.code, 'code', 'EMPTY_BUSINESS_ID')),
      );

      expect(
        () => Payment(
          id: 'pay-1',
          businessId: 'biz-1',
          paymentDate: const AppDate(2026, 11, 22),
          amount: Money.fromRupees(100),
          method: PaymentMethod.cash,
          idempotencyKey: '  ',
          createdAt: now,
          updatedAt: now,
        ),
        throwsA(isA<ValidationFailure>().having((e) => e.code, 'code', 'EMPTY_IDEMPOTENCY_KEY')),
      );
    });

    test('rejects zero or negative payment amount', () {
      expect(
        () => Payment(
          id: 'pay-1',
          businessId: 'biz-1',
          paymentDate: const AppDate(2026, 11, 22),
          amount: Money.zero,
          method: PaymentMethod.cash,
          idempotencyKey: 'key-1',
          createdAt: now,
          updatedAt: now,
        ),
        throwsA(isA<ValidationFailure>().having((e) => e.code, 'code', 'NON_POSITIVE_PAYMENT_AMOUNT')),
      );

      expect(
        () => Payment(
          id: 'pay-1',
          businessId: 'biz-1',
          paymentDate: const AppDate(2026, 11, 22),
          amount: const Money.fromPaise(-500),
          method: PaymentMethod.cash,
          idempotencyKey: 'key-1',
          createdAt: now,
          updatedAt: now,
        ),
        throwsA(isA<ValidationFailure>().having((e) => e.code, 'code', 'NON_POSITIVE_PAYMENT_AMOUNT')),
      );
    });

    test('active recorded payment cannot have voidedAt or voidReason', () {
      expect(
        () => Payment(
          id: 'pay-1',
          businessId: 'biz-1',
          paymentDate: const AppDate(2026, 11, 22),
          amount: Money.fromRupees(100),
          method: PaymentMethod.cash,
          status: PaymentStatus.recorded,
          voidedAt: now,
          idempotencyKey: 'key-1',
          createdAt: now,
          updatedAt: now,
        ),
        throwsA(isA<ValidationFailure>().having((e) => e.code, 'code', 'INVALID_VOIDED_AT_FOR_RECORDED')),
      );

      expect(
        () => Payment(
          id: 'pay-1',
          businessId: 'biz-1',
          paymentDate: const AppDate(2026, 11, 22),
          amount: Money.fromRupees(100),
          method: PaymentMethod.cash,
          status: PaymentStatus.recorded,
          voidReason: 'Mistake',
          idempotencyKey: 'key-1',
          createdAt: now,
          updatedAt: now,
        ),
        throwsA(isA<ValidationFailure>().having((e) => e.code, 'code', 'INVALID_VOID_REASON_FOR_RECORDED')),
      );
    });

    test('voided payment requires non-null voidedAt and non-blank voidReason', () {
      expect(
        () => Payment(
          id: 'pay-1',
          businessId: 'biz-1',
          paymentDate: const AppDate(2026, 11, 22),
          amount: Money.fromRupees(100),
          method: PaymentMethod.cash,
          status: PaymentStatus.voided,
          voidedAt: null,
          voidReason: 'Valid reason',
          idempotencyKey: 'key-1',
          createdAt: now,
          updatedAt: now,
        ),
        throwsA(isA<ValidationFailure>().having((e) => e.code, 'code', 'MISSING_VOIDED_AT')),
      );

      expect(
        () => Payment(
          id: 'pay-1',
          businessId: 'biz-1',
          paymentDate: const AppDate(2026, 11, 22),
          amount: Money.fromRupees(100),
          method: PaymentMethod.cash,
          status: PaymentStatus.voided,
          voidedAt: now,
          voidReason: '   ',
          idempotencyKey: 'key-1',
          createdAt: now,
          updatedAt: now,
        ),
        throwsA(isA<ValidationFailure>().having((e) => e.code, 'code', 'MISSING_VOID_REASON')),
      );

      final validVoided = Payment(
        id: 'pay-1',
        businessId: 'biz-1',
        paymentDate: const AppDate(2026, 11, 22),
        amount: Money.fromRupees(100),
        method: PaymentMethod.cash,
        status: PaymentStatus.voided,
        voidedAt: now,
        voidReason: 'Duplicate entry',
        idempotencyKey: 'key-1',
        createdAt: now,
        updatedAt: now,
      );

      expect(validVoided.isVoided, isTrue);
      expect(validVoided.voidReason, 'Duplicate entry');
    });

    test('payment method serialization and display names', () {
      expect(PaymentMethod.cash.wireValue, 'cash');
      expect(PaymentMethod.cash.displayName, 'Cash');
      expect(PaymentMethod.bankTransfer.wireValue, 'bank_transfer');
      expect(PaymentMethod.bankTransfer.displayName, 'Bank transfer');
      expect(PaymentMethod.upi.wireValue, 'upi');
      expect(PaymentMethod.upi.displayName, 'UPI');
      expect(PaymentMethod.other.wireValue, 'other');
      expect(PaymentMethod.other.displayName, 'Other');

      expect(PaymentMethod.fromWire('upi'), PaymentMethod.upi);
      expect(PaymentMethod.fromWire('bank_transfer'), PaymentMethod.bankTransfer);
      expect(PaymentMethod.fromWire('unknown'), PaymentMethod.other);
    });

    test('payment allocation entity validation', () {
      final alloc = PaymentAllocation(
        id: 'alloc-1',
        paymentId: 'pay-1',
        invoiceId: 'inv-1',
        amount: Money.fromRupees(50),
        createdAt: now,
      );

      expect(alloc.id, 'alloc-1');
      expect(alloc.amount, Money.fromRupees(50));

      expect(
        () => PaymentAllocation(
          id: '',
          paymentId: 'pay-1',
          invoiceId: 'inv-1',
          amount: Money.fromRupees(50),
          createdAt: now,
        ),
        throwsA(isA<ValidationFailure>()),
      );

      expect(
        () => PaymentAllocation(
          id: 'alloc-1',
          paymentId: 'pay-1',
          invoiceId: 'inv-1',
          amount: Money.zero,
          createdAt: now,
        ),
        throwsA(isA<ValidationFailure>()),
      );
    });
  });
}
