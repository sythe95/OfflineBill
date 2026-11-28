import 'package:flutter_test/flutter_test.dart';
import 'package:offline_bill/core/money/money.dart';
import 'package:offline_bill/core/quantity/quantity.dart';
import 'package:offline_bill/features/invoices/domain/discount.dart';
import 'package:offline_bill/features/invoices/domain/gst.dart';
import 'package:offline_bill/features/invoices/domain/invoice_calculator.dart';
import 'package:offline_bill/features/invoices/domain/invoice_line.dart';

void main() {
  InvoiceLineInput line(int amount, int rate, {int order = 0}) =>
      InvoiceLineInput(
        id: 'line-$order',
        lineOrder: order,
        name: 'Item $order',
        unitPrice: Money.fromPaise(amount),
        quantity: Quantity.fromUnits(1),
        gstRateBps: rate,
      );

  test('exclusive GST applies each rate after allocating the invoice discount',
      () {
    final result = InvoiceCalculator.calculateInvoice(
      lines: [line(20000, 1800), line(10000, 500, order: 1)],
      invoiceDiscount: Discount.fixed(const Money.fromPaise(3000)),
      taxMode: 'exclusive',
    );
    expect(result.lines.map((item) => item.taxableAmount.paise), [18000, 9000]);
    expect(result.lines.map((item) => item.taxAmount.paise), [3240, 450]);
    expect(result.taxTotal.paise, 3690);
    expect(result.grandTotal.paise, 30690);
  });

  test(
      'inclusive GST is backed out of the entered price and is never added again',
      () {
    final result = InvoiceCalculator.calculateInvoice(
      lines: [line(11800, 1800)],
      taxMode: 'inclusive',
    );
    expect(result.lines.single.taxableAmount.paise, 10000);
    expect(result.taxTotal.paise, 1800);
    expect(result.grandTotal.paise, 11800);
  });

  test('no GST preserves existing invoice totals', () {
    final result =
        InvoiceCalculator.calculateInvoice(lines: [line(11800, 1800)]);
    expect(result.taxTotal, Money.zero);
    expect(result.grandTotal.paise, 11800);
  });

  test('place of supply determines the GST components and they reconcile', () {
    const tax = Money.fromPaise(1801);
    expect(gstComponents('27ABCDE1234F1Z5', '27', tax), {
      'CGST': const Money.fromPaise(901),
      'SGST': const Money.fromPaise(900),
    });
    expect(gstComponents('27ABCDE1234F1Z5', '29', tax), {'IGST': tax});
    expect(gstComponents('04ABCDE1234F1Z5', '04', tax).keys, ['CGST', 'UTGST']);
  });
}
