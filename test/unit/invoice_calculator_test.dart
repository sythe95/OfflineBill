import 'package:flutter_test/flutter_test.dart';
import 'package:offline_bill/core/dates/app_date.dart';
import 'package:offline_bill/core/errors/app_failure.dart';
import 'package:offline_bill/core/money/money.dart';
import 'package:offline_bill/core/quantity/quantity.dart';
import 'package:offline_bill/features/invoices/domain/additional_charge.dart';
import 'package:offline_bill/features/invoices/domain/discount.dart';
import 'package:offline_bill/features/invoices/domain/invoice_calculator.dart';
import 'package:offline_bill/features/invoices/domain/invoice_line.dart';
import 'package:offline_bill/features/invoices/domain/invoice_status.dart';
import 'package:offline_bill/features/invoices/domain/payment_allocation.dart';

void main() {
  group('InvoiceCalculator', () {
    // -------------------------------------------------------------------------
    // Worked Examples from INVOICE_ENGINE.md Section 7
    // -------------------------------------------------------------------------
    group('Section 7 Worked Examples', () {
      test('Example A: standard single service line (2.000 hrs @ ₹500.00)', () {
        final line = InvoiceLineInput(
          id: 'line-1',
          lineOrder: 1,
          name: 'Consulting',
          unitLabel: 'hours',
          quantity: Quantity.fromUnits(2), // 2.000
          unitPrice: Money.fromRupees(500),
        );

        final result = InvoiceCalculator.calculateInvoice(
          lines: [line],
          status: InvoiceStatus.issued,
        );

        expect(result.subtotal, Money.fromRupees(1000));
        expect(result.itemDiscountTotal, Money.zero);
        expect(result.invoiceDiscount, Money.zero);
        expect(result.chargesTotal, Money.zero);
        expect(result.taxTotal, Money.zero);
        expect(result.grandTotal, Money.fromRupees(1000));
        expect(result.amountPaid, Money.zero);
        expect(result.balanceDue, Money.fromRupees(1000));
        expect(result.derivedStatus, DerivedInvoiceStatus.unpaid);
      });

      test('Example B: decimal quantity and paise rounding (0.500 @ ₹1.01)', () {
        // Boundary case: 500 * 101 / 1000 = 50.5 paise -> half-up to 51 paise (₹0.51)
        final boundaryLine = InvoiceLineInput(
          id: 'line-boundary',
          lineOrder: 1,
          name: 'Sample Item',
          quantity: Quantity.fromMilli(500), // 0.500
          unitPrice: const Money.fromPaise(101), // ₹1.01
        );

        final result = InvoiceCalculator.calculateInvoice(
          lines: [boundaryLine],
        );

        expect(result.lines.first.grossAmount, const Money.fromPaise(51));
        expect(result.grandTotal, const Money.fromPaise(51));
      });

      test('Example C: multiple items (2 @ ₹12.50 + 1 @ ₹30.00 = ₹55.00)', () {
        final line1 = InvoiceLineInput(
          id: 'line-1',
          lineOrder: 1,
          name: 'Service A',
          quantity: Quantity.fromUnits(2),
          unitPrice: Money.fromRupees(12, 50),
        );
        final line2 = InvoiceLineInput(
          id: 'line-2',
          lineOrder: 2,
          name: 'Service B',
          quantity: Quantity.fromUnits(1),
          unitPrice: Money.fromRupees(30),
        );

        final result = InvoiceCalculator.calculateInvoice(
          lines: [line1, line2],
        );

        expect(result.subtotal, Money.fromRupees(55));
        expect(result.grandTotal, Money.fromRupees(55));
        expect(result.lines[0].grossAmount, Money.fromRupees(25));
        expect(result.lines[1].grossAmount, Money.fromRupees(30));
      });

      test('Example D: item percentage discount (₹15.00 line, 10% = ₹1.50 discount)', () {
        final line = InvoiceLineInput(
          id: 'line-1',
          lineOrder: 1,
          name: 'Service with discount',
          quantity: Quantity.fromUnits(1),
          unitPrice: Money.fromRupees(15),
          discount: Discount.percent(1000), // 10.00%
        );

        final result = InvoiceCalculator.calculateInvoice(
          lines: [line],
        );

        expect(result.subtotal, Money.fromRupees(15));
        expect(result.itemDiscountTotal, Money.fromRupees(1, 50));
        expect(result.netBeforeInvoiceDiscount, Money.fromRupees(13, 50));
        expect(result.grandTotal, Money.fromRupees(13, 50));
      });

      test('Example E: fixed invoice discount across lines (₹6 + ₹4, ₹2 discount)', () {
        final line1 = InvoiceLineInput(
          id: 'line-1',
          lineOrder: 1,
          name: 'Item 1',
          quantity: Quantity.fromUnits(1),
          unitPrice: Money.fromRupees(6), // ₹6.00
        );
        final line2 = InvoiceLineInput(
          id: 'line-2',
          lineOrder: 2,
          name: 'Item 2',
          quantity: Quantity.fromUnits(1),
          unitPrice: Money.fromRupees(4), // ₹4.00
        );

        final result = InvoiceCalculator.calculateInvoice(
          lines: [line1, line2],
          invoiceDiscount: Discount.fixed(Money.fromRupees(2)), // ₹2.00
        );

        // Shares: 6/10 * 2 = 1.20; 4/10 * 2 = 0.80
        expect(result.subtotal, Money.fromRupees(10));
        expect(result.invoiceDiscount, Money.fromRupees(2));
        expect(result.lines[0].allocatedInvoiceDiscount, Money.fromRupees(1, 20));
        expect(result.lines[0].taxableAmount, Money.fromRupees(4, 80));
        expect(result.lines[0].lineTotal, Money.fromRupees(4, 80));

        expect(result.lines[1].allocatedInvoiceDiscount, Money.fromRupees(0, 80));
        expect(result.lines[1].taxableAmount, Money.fromRupees(3, 20));
        expect(result.lines[1].lineTotal, Money.fromRupees(3, 20));

        expect(result.grandTotal, Money.fromRupees(8));
      });

      test('Example F: additional charge (₹1,000 − ₹100 discount + ₹50 charge = ₹950)', () {
        final line = InvoiceLineInput(
          id: 'line-1',
          lineOrder: 1,
          name: 'Consulting',
          quantity: Quantity.fromUnits(1),
          unitPrice: Money.fromRupees(1000),
          discount: Discount.fixed(Money.fromRupees(100)),
        );
        final charge = AdditionalCharge(
          id: 'charge-1',
          label: 'Travel charge',
          amount: Money.fromRupees(50),
        );

        final result = InvoiceCalculator.calculateInvoice(
          lines: [line],
          charges: [charge],
        );

        expect(result.subtotal, Money.fromRupees(1000));
        expect(result.itemDiscountTotal, Money.fromRupees(100));
        expect(result.netBeforeInvoiceDiscount, Money.fromRupees(900));
        expect(result.chargesTotal, Money.fromRupees(50));
        expect(result.grandTotal, Money.fromRupees(950));
      });

      test('Example G: zero-value invoice (1 line @ ₹0.00)', () {
        final line = InvoiceLineInput(
          id: 'line-1',
          lineOrder: 1,
          name: 'Free Consultation',
          quantity: Quantity.fromUnits(1),
          unitPrice: Money.zero,
        );

        final result = InvoiceCalculator.calculateInvoice(
          lines: [line],
          status: InvoiceStatus.issued,
          dueDate: const AppDate(2026, 1, 1),
          asOfDate: const AppDate(2026, 11, 20), // Past due date
        );

        expect(result.grandTotal, Money.zero);
        expect(result.amountPaid, Money.zero);
        expect(result.balanceDue, Money.zero);
        // Per Example G: state is Paid / zero balance, NOT Overdue
        expect(result.derivedStatus, DerivedInvoiceStatus.paid);

        // Attempting to allocate payments to a zero-value invoice must fail
        expect(
          () => InvoiceCalculator.calculateInvoice(
            lines: [line],
            paymentAllocations: [
              PaymentAllocationInput(
                paymentId: 'p-1',
                invoiceId: 'inv-1',
                amount: const Money.fromPaise(100),
              ),
            ],
          ),
          throwsA(isA<ValidationFailure>()),
        );
      });

      test('Example H: partial and full payments', () {
        final line = InvoiceLineInput(
          id: 'line-1',
          lineOrder: 1,
          name: 'Service',
          quantity: Quantity.fromUnits(1),
          unitPrice: Money.fromRupees(1000),
        );

        // Partial payment: ₹300
        final partialResult = InvoiceCalculator.calculateInvoice(
          lines: [line],
          status: InvoiceStatus.issued,
          paymentAllocations: [
            PaymentAllocationInput(
              paymentId: 'pay-1',
              invoiceId: 'inv-1',
              amount: Money.fromRupees(300),
            ),
          ],
        );

        expect(partialResult.grandTotal, Money.fromRupees(1000));
        expect(partialResult.amountPaid, Money.fromRupees(300));
        expect(partialResult.balanceDue, Money.fromRupees(700));
        expect(partialResult.derivedStatus, DerivedInvoiceStatus.partiallyPaid);

        // Additional ₹700 payment -> full payment: ₹1000
        final fullResult = InvoiceCalculator.calculateInvoice(
          lines: [line],
          status: InvoiceStatus.issued,
          paymentAllocations: [
            PaymentAllocationInput(
              paymentId: 'pay-1',
              invoiceId: 'inv-1',
              amount: Money.fromRupees(300),
            ),
            PaymentAllocationInput(
              paymentId: 'pay-2',
              invoiceId: 'inv-1',
              amount: Money.fromRupees(700),
            ),
          ],
        );

        expect(fullResult.grandTotal, Money.fromRupees(1000));
        expect(fullResult.amountPaid, Money.fromRupees(1000));
        expect(fullResult.balanceDue, Money.zero);
        expect(fullResult.derivedStatus, DerivedInvoiceStatus.paid);

        // Overpayment: total ₹1,000 with ₹1,000.01 allocation rejected
        expect(
          () => InvoiceCalculator.calculateInvoice(
            lines: [line],
            paymentAllocations: [
              PaymentAllocationInput(
                paymentId: 'pay-1',
                invoiceId: 'inv-1',
                amount: const Money.fromPaise(100001),
              ),
            ],
          ),
          throwsA(isA<ValidationFailure>()),
        );
      });

      test('Example I: invoice discount allocation rounding with remainders', () {
        // Line 1: 1 paise, Line 2: 2 paise. Invoice discount: 1 paise.
        // Line 2 gets the 1 paise leftover.
        final line1 = InvoiceLineInput(
          id: 'line-1',
          lineOrder: 1,
          name: 'Item 1',
          quantity: Quantity.fromUnits(1),
          unitPrice: const Money.fromPaise(1),
        );
        final line2 = InvoiceLineInput(
          id: 'line-2',
          lineOrder: 2,
          name: 'Item 2',
          quantity: Quantity.fromUnits(1),
          unitPrice: const Money.fromPaise(2),
        );

        final result = InvoiceCalculator.calculateInvoice(
          lines: [line1, line2],
          invoiceDiscount: Discount.fixed(const Money.fromPaise(1)),
        );

        expect(result.subtotal, const Money.fromPaise(3));
        expect(result.invoiceDiscount, const Money.fromPaise(1));
        expect(result.lines[0].allocatedInvoiceDiscount, Money.zero);
        expect(result.lines[1].allocatedInvoiceDiscount, const Money.fromPaise(1));
        expect(result.grandTotal, const Money.fromPaise(2));
      });
    });

    // -------------------------------------------------------------------------
    // Test Cases from INVOICE_ENGINE.md Section 8 Table
    // -------------------------------------------------------------------------
    group('Section 8 Acceptance Test Cases', () {
      test('Case: Basic invoice (1 × ₹100.00)', () {
        final line = InvoiceLineInput(
          id: 'line-1',
          lineOrder: 1,
          name: 'Consultation',
          quantity: Quantity.fromUnits(1),
          unitPrice: Money.fromRupees(100),
        );
        final result = InvoiceCalculator.calculateInvoice(lines: [line]);
        expect(result.subtotal, Money.fromRupees(100));
        expect(result.grandTotal, Money.fromRupees(100));
        expect(result.taxTotal, Money.zero);
      });

      test('Case: Decimal quantity (1.250 × ₹80.00 = ₹100.00)', () {
        final line = InvoiceLineInput(
          id: 'line-1',
          lineOrder: 1,
          name: 'Hourly Service',
          quantity: Quantity.fromMilli(1250),
          unitPrice: Money.fromRupees(80),
        );
        final result = InvoiceCalculator.calculateInvoice(lines: [line]);
        expect(result.lines.first.lineTotal, Money.fromRupees(100));
        expect(result.grandTotal, Money.fromRupees(100));
      });

      test('Case: Fractional paise boundary (0.500 × ₹1.01 = 51 paise)', () {
        final line = InvoiceLineInput(
          id: 'line-1',
          lineOrder: 1,
          name: 'Boundary Test',
          quantity: Quantity.fromMilli(500),
          unitPrice: const Money.fromPaise(101),
        );
        final result = InvoiceCalculator.calculateInvoice(lines: [line]);
        expect(result.lines.first.lineTotal, const Money.fromPaise(51));
      });

      test('Case: Multiple items (2 × ₹12.50; 1 × ₹30.00 = ₹55.00)', () {
        final line1 = InvoiceLineInput(
          id: 'l1',
          lineOrder: 1,
          name: 'Item 1',
          quantity: Quantity.fromUnits(2),
          unitPrice: Money.fromRupees(12, 50),
        );
        final line2 = InvoiceLineInput(
          id: 'l2',
          lineOrder: 2,
          name: 'Item 2',
          quantity: Quantity.fromUnits(1),
          unitPrice: Money.fromRupees(30),
        );
        final result = InvoiceCalculator.calculateInvoice(lines: [line1, line2]);
        expect(result.subtotal, Money.fromRupees(55));
        expect(result.grandTotal, Money.fromRupees(55));
      });

      test('Case: Item fixed discount (₹10.00 line, ₹2.50 discount = Net ₹7.50)', () {
        final line = InvoiceLineInput(
          id: 'l1',
          lineOrder: 1,
          name: 'Item',
          quantity: Quantity.fromUnits(1),
          unitPrice: Money.fromRupees(10),
          discount: Discount.fixed(Money.fromRupees(2, 50)),
        );
        final result = InvoiceCalculator.calculateInvoice(lines: [line]);
        expect(result.lines.first.discountAmount, Money.fromRupees(2, 50));
        expect(result.lines.first.lineTotal, Money.fromRupees(7, 50));
        expect(result.grandTotal, Money.fromRupees(7, 50));
      });

      test('Case: Item percent discount (₹15.00 line, 10% = ₹1.50 discount, Net ₹13.50)', () {
        final line = InvoiceLineInput(
          id: 'l1',
          lineOrder: 1,
          name: 'Item',
          quantity: Quantity.fromUnits(1),
          unitPrice: Money.fromRupees(15),
          discount: Discount.percent(1000), // 10%
        );
        final result = InvoiceCalculator.calculateInvoice(lines: [line]);
        expect(result.lines.first.discountAmount, Money.fromRupees(1, 50));
        expect(result.lines.first.lineTotal, Money.fromRupees(13, 50));
        expect(result.grandTotal, Money.fromRupees(13, 50));
      });

      test('Case: Invoice fixed discount (₹6 + ₹4 lines, ₹2 discount -> ₹1.20 / ₹0.80)', () {
        final line1 = InvoiceLineInput(
          id: 'l1',
          lineOrder: 1,
          name: 'L1',
          quantity: Quantity.fromUnits(1),
          unitPrice: Money.fromRupees(6),
        );
        final line2 = InvoiceLineInput(
          id: 'l2',
          lineOrder: 2,
          name: 'L2',
          quantity: Quantity.fromUnits(1),
          unitPrice: Money.fromRupees(4),
        );
        final result = InvoiceCalculator.calculateInvoice(
          lines: [line1, line2],
          invoiceDiscount: Discount.fixed(Money.fromRupees(2)),
        );
        expect(result.lines[0].allocatedInvoiceDiscount, Money.fromRupees(1, 20));
        expect(result.lines[1].allocatedInvoiceDiscount, Money.fromRupees(0, 80));
        expect(result.grandTotal, Money.fromRupees(8));
      });

      test('Case: Invoice percent discount (₹100, 12.5% = ₹12.50 discount, Total ₹87.50)', () {
        final line = InvoiceLineInput(
          id: 'l1',
          lineOrder: 1,
          name: 'L1',
          quantity: Quantity.fromUnits(1),
          unitPrice: Money.fromRupees(100),
        );
        final result = InvoiceCalculator.calculateInvoice(
          lines: [line],
          invoiceDiscount: Discount.percent(1250), // 12.50%
        );
        expect(result.invoiceDiscount, Money.fromRupees(12, 50));
        expect(result.grandTotal, Money.fromRupees(87, 50));
      });

      test('Case: Excess discount (₹10 base, ₹10.01 fixed discount -> Validation Failure)', () {
        final line = InvoiceLineInput(
          id: 'l1',
          lineOrder: 1,
          name: 'L1',
          quantity: Quantity.fromUnits(1),
          unitPrice: Money.fromRupees(10),
          discount: Discount.fixed(Money.fromRupees(10, 1)), // ₹10.01 > ₹10.00
        );
        expect(
          () => InvoiceCalculator.calculateInvoice(lines: [line]),
          throwsA(isA<ValidationFailure>()),
        );

        // Also test invoice-level excess discount
        final validLine = InvoiceLineInput(
          id: 'l1',
          lineOrder: 1,
          name: 'L1',
          quantity: Quantity.fromUnits(1),
          unitPrice: Money.fromRupees(10),
        );
        expect(
          () => InvoiceCalculator.calculateInvoice(
            lines: [validLine],
            invoiceDiscount: Discount.fixed(Money.fromRupees(10, 1)),
          ),
          throwsA(isA<ValidationFailure>()),
        );
      });

      test('Case: Void payment (Total ₹1000, recorded ₹300, voided -> active paid ₹0, balance ₹1000)', () {
        final line = InvoiceLineInput(
          id: 'l1',
          lineOrder: 1,
          name: 'Consulting',
          quantity: Quantity.fromUnits(1),
          unitPrice: Money.fromRupees(1000),
        );
        final voidedAllocation = PaymentAllocationInput(
          paymentId: 'pay-voided',
          invoiceId: 'inv-1',
          amount: Money.fromRupees(300),
          isVoided: true,
        );

        final result = InvoiceCalculator.calculateInvoice(
          lines: [line],
          status: InvoiceStatus.issued,
          paymentAllocations: [voidedAllocation],
        );

        expect(result.amountPaid, Money.zero);
        expect(result.balanceDue, Money.fromRupees(1000));
        expect(result.derivedStatus, DerivedInvoiceStatus.unpaid);
      });

      test('Case: Cancelled invoice with positive payments denied', () {
        final line = InvoiceLineInput(
          id: 'l1',
          lineOrder: 1,
          name: 'L1',
          quantity: Quantity.fromUnits(1),
          unitPrice: Money.fromRupees(1000),
        );
        final payment = PaymentAllocationInput(
          paymentId: 'pay-1',
          invoiceId: 'inv-1',
          amount: Money.fromRupees(200),
        );

        expect(
          () => InvoiceCalculator.calculateInvoice(
            lines: [line],
            status: InvoiceStatus.cancelled,
            paymentAllocations: [payment],
          ),
          throwsA(isA<ValidationFailure>()),
        );
      });

      test('Case: Cancelled invoice without payments succeeds', () {
        final line = InvoiceLineInput(
          id: 'l1',
          lineOrder: 1,
          name: 'L1',
          quantity: Quantity.fromUnits(1),
          unitPrice: Money.fromRupees(1000),
        );
        final result = InvoiceCalculator.calculateInvoice(
          lines: [line],
          status: InvoiceStatus.cancelled,
        );
        expect(result.derivedStatus, DerivedInvoiceStatus.cancelled);
      });

      test('Case: Overflow protection on enormous values', () {
        expect(
          () => Quantity.fromUnits(9223372036854775807),
          throwsA(isA<OverflowException>()),
        );
      });

      test('Case: Deterministic tie-breaker in invoice discount allocation', () {
        // Line 1 and Line 2 have equal weights (10 paise each). Discount is 1 paise.
        // Remainder will be 10 for both lines.
        // Line order is the tie-breaker: Line 1 (order 1) must receive the 1 paise.
        final line1 = InvoiceLineInput(
          id: 'id-b',
          lineOrder: 1,
          name: 'Item 1',
          quantity: Quantity.fromUnits(1),
          unitPrice: const Money.fromPaise(10),
        );
        final line2 = InvoiceLineInput(
          id: 'id-a',
          lineOrder: 2,
          name: 'Item 2',
          quantity: Quantity.fromUnits(1),
          unitPrice: const Money.fromPaise(10),
        );

        final result = InvoiceCalculator.calculateInvoice(
          lines: [line2, line1], // passed in reverse order
          invoiceDiscount: Discount.fixed(const Money.fromPaise(1)),
        );

        // Lines must be sorted deterministically by lineOrder
        expect(result.lines[0].id, 'id-b');
        expect(result.lines[0].lineOrder, 1);
        expect(result.lines[0].allocatedInvoiceDiscount, const Money.fromPaise(1));

        expect(result.lines[1].id, 'id-a');
        expect(result.lines[1].lineOrder, 2);
        expect(result.lines[1].allocatedInvoiceDiscount, Money.zero);

        expect(result.invoiceDiscount, const Money.fromPaise(1));
      });

      test('Lifecycle status: Overdue when past due date with outstanding balance', () {
        final line = InvoiceLineInput(
          id: 'l1',
          lineOrder: 1,
          name: 'Item',
          quantity: Quantity.fromUnits(1),
          unitPrice: Money.fromRupees(500),
        );

        final result = InvoiceCalculator.calculateInvoice(
          lines: [line],
          status: InvoiceStatus.issued,
          dueDate: const AppDate(2026, 11, 10),
          asOfDate: const AppDate(2026, 11, 20),
        );

        expect(result.derivedStatus, DerivedInvoiceStatus.overdue);
      });

      test('Lifecycle status: Unpaid when past due date is not set', () {
        final line = InvoiceLineInput(
          id: 'l1',
          lineOrder: 1,
          name: 'Item',
          quantity: Quantity.fromUnits(1),
          unitPrice: Money.fromRupees(500),
        );

        final result = InvoiceCalculator.calculateInvoice(
          lines: [line],
          status: InvoiceStatus.issued,
          dueDate: null, // No due date set
          asOfDate: const AppDate(2026, 11, 20),
        );

        expect(result.derivedStatus, DerivedInvoiceStatus.unpaid);
      });
    });
  });
}
