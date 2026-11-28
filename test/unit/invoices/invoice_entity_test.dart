import 'package:flutter_test/flutter_test.dart';
import 'package:offline_bill/core/dates/app_date.dart';
import 'package:offline_bill/core/errors/app_failure.dart';
import 'package:offline_bill/core/money/money.dart';
import 'package:offline_bill/core/quantity/quantity.dart';
import 'package:offline_bill/features/invoices/domain/invoice.dart';
import 'package:offline_bill/features/invoices/domain/invoice_item.dart';
import 'package:offline_bill/features/invoices/domain/invoice_status.dart';

void main() {
  group('Invoice and InvoiceItem Domain Entity Tests', () {
    final now = DateTime.now().toUtc().millisecondsSinceEpoch;
    const testDate = AppDate(2026, 11, 21);

    test('valid draft constructs with defaults and zero amounts', () {
      final draft = Invoice(
        id: 'inv-1',
        businessId: 'biz-1',
        invoiceDate: testDate,
        customerNameSnapshot: 'Acme Corp',
        createdAt: now,
        updatedAt: now,
      );

      expect(draft.status, InvoiceStatus.draft);
      expect(draft.isDraft, isTrue);
      expect(draft.isIssued, isFalse);
      expect(draft.grandTotal, Money.zero);
      expect(draft.amountPaid, Money.zero);
      expect(draft.balanceDue, Money.zero);
      expect(draft.derivedStatus, DerivedInvoiceStatus.draft);
    });

    test('rejects due date that precedes invoice date', () {
      expect(
        () => Invoice(
          id: 'inv-1',
          businessId: 'biz-1',
          invoiceDate: const AppDate(2026, 11, 21),
          dueDate: const AppDate(2026, 11, 20),
          customerNameSnapshot: 'Acme',
          createdAt: now,
          updatedAt: now,
        ),
        throwsA(
          isA<ValidationFailure>().having(
            (e) => e.code,
            'code',
            'DUE_DATE_PRECEDES_INVOICE_DATE',
          ),
        ),
      );
    });

    test('issued invoice enforces required issue fields', () {
      final validItem = InvoiceItem(
        id: 'item-1',
        invoiceId: 'inv-1',
        lineOrder: 0,
        nameSnapshot: 'Consulting',
        quantity: Quantity.fromUnits(1),
        unitPrice: Money.fromRupees(1000),
        grossAmount: Money.fromRupees(1000),
        discountAmount: Money.zero,
        netBeforeInvoiceDiscount: Money.fromRupees(1000),
        taxableAmount: Money.fromRupees(1000),
        lineTotal: Money.fromRupees(1000),
        createdAt: now,
        updatedAt: now,
      );

      // Missing invoice number
      expect(
        () => Invoice(
          id: 'inv-1',
          businessId: 'biz-1',
          status: InvoiceStatus.issued,
          invoiceDate: testDate,
          customerNameSnapshot: 'Acme',
          sellerNameSnapshot: 'My Agency',
          sequenceNumber: 1,
          items: [validItem],
          issuedAt: now,
          createdAt: now,
          updatedAt: now,
        ),
        throwsA(isA<ValidationFailure>().having((e) => e.code, 'code', 'MISSING_INVOICE_NUMBER')),
      );

      // Missing sequence number
      expect(
        () => Invoice(
          id: 'inv-1',
          businessId: 'biz-1',
          status: InvoiceStatus.issued,
          invoiceNumber: 'INV-000001',
          invoiceDate: testDate,
          customerNameSnapshot: 'Acme',
          sellerNameSnapshot: 'My Agency',
          items: [validItem],
          issuedAt: now,
          createdAt: now,
          updatedAt: now,
        ),
        throwsA(isA<ValidationFailure>().having((e) => e.code, 'code', 'INVALID_SEQUENCE_NUMBER')),
      );

      // Missing seller name snapshot
      expect(
        () => Invoice(
          id: 'inv-1',
          businessId: 'biz-1',
          status: InvoiceStatus.issued,
          invoiceNumber: 'INV-000001',
          sequenceNumber: 1,
          invoiceDate: testDate,
          customerNameSnapshot: 'Acme',
          sellerNameSnapshot: '',
          items: [validItem],
          issuedAt: now,
          createdAt: now,
          updatedAt: now,
        ),
        throwsA(isA<ValidationFailure>().having((e) => e.code, 'code', 'MISSING_SELLER_NAME_SNAPSHOT')),
      );

      // Empty items
      expect(
        () => Invoice(
          id: 'inv-1',
          businessId: 'biz-1',
          status: InvoiceStatus.issued,
          invoiceNumber: 'INV-000001',
          sequenceNumber: 1,
          invoiceDate: testDate,
          customerNameSnapshot: 'Acme',
          sellerNameSnapshot: 'My Agency',
          items: const [],
          issuedAt: now,
          createdAt: now,
          updatedAt: now,
        ),
        throwsA(isA<ValidationFailure>().having((e) => e.code, 'code', 'EMPTY_INVOICE_ITEMS')),
      );
    });

    test('cancelled invoice enforces cancellation reason and timestamp', () {
      expect(
        () => Invoice(
          id: 'inv-1',
          businessId: 'biz-1',
          status: InvoiceStatus.cancelled,
          invoiceDate: testDate,
          customerNameSnapshot: 'Acme',
          createdAt: now,
          updatedAt: now,
        ),
        throwsA(isA<ValidationFailure>().having((e) => e.code, 'code', 'MISSING_CANCELLATION_REASON')),
      );

      expect(
        () => Invoice(
          id: 'inv-1',
          businessId: 'biz-1',
          status: InvoiceStatus.cancelled,
          cancellationReason: 'Mistaken duplicate entry',
          invoiceDate: testDate,
          customerNameSnapshot: 'Acme',
          createdAt: now,
          updatedAt: now,
        ),
        throwsA(isA<ValidationFailure>().having((e) => e.code, 'code', 'MISSING_CANCELLED_AT')),
      );
    });

    test('InvoiceItem validates non-empty name and positive quantity', () {
      expect(
        () => InvoiceItem(
          id: 'i-1',
          invoiceId: 'inv-1',
          lineOrder: 0,
          nameSnapshot: '   ',
          quantity: Quantity.fromUnits(1),
          unitPrice: Money.fromRupees(100),
          grossAmount: Money.fromRupees(100),
          discountAmount: Money.zero,
          netBeforeInvoiceDiscount: Money.fromRupees(100),
          taxableAmount: Money.fromRupees(100),
          lineTotal: Money.fromRupees(100),
          createdAt: now,
          updatedAt: now,
        ),
        throwsA(isA<ValidationFailure>().having((e) => e.code, 'code', 'EMPTY_LINE_NAME')),
      );

      expect(
        () => InvoiceItem(
          id: 'i-1',
          invoiceId: 'inv-1',
          lineOrder: 0,
          nameSnapshot: 'Design',
          quantity: Quantity.zero,
          unitPrice: Money.fromRupees(100),
          grossAmount: Money.zero,
          discountAmount: Money.zero,
          netBeforeInvoiceDiscount: Money.zero,
          taxableAmount: Money.zero,
          lineTotal: Money.zero,
          createdAt: now,
          updatedAt: now,
        ),
        throwsA(isA<ValidationFailure>().having((e) => e.code, 'code', 'NON_POSITIVE_QUANTITY')),
      );
    });
  });
}
