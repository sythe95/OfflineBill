import 'package:offline_bill/core/dates/app_date.dart';
import 'package:offline_bill/core/errors/app_failure.dart';
import 'package:offline_bill/core/money/money.dart';
import 'package:offline_bill/features/invoices/domain/additional_charge.dart';
import 'package:offline_bill/features/invoices/domain/discount.dart';
import 'package:offline_bill/features/invoices/domain/invoice_calculation_result.dart';
import 'package:offline_bill/features/invoices/domain/invoice_line.dart';
import 'package:offline_bill/features/invoices/domain/invoice_status.dart';
import 'package:offline_bill/features/invoices/domain/payment_allocation.dart';

/// Single source of truth for invoice and line financial calculations.
///
/// Principles from INVOICE_ENGINE.md:
/// - Pure Dart domain service with zero Flutter or database dependencies.
/// - Accepts validated integer-based inputs and returns immutable calculation results.
/// - Financial calculations use strict integer arithmetic (integer paise, milli-quantities).
/// - No floating-point (`double`) calculations.
/// - Half-up rounding for integer division: `roundHalfUp(n / d) = floor((2*n + d) / (2*d))`.
/// - Deterministic proportional invoice discount allocation using largest remainder in paise.
class InvoiceCalculator {
  const InvoiceCalculator();

  /// Calculates an individual line item before invoice-level discount allocation.
  ///
  /// Formula:
  /// 1. `gross = roundHalfUp(quantityMilli * unitPricePaise / 1000)`
  /// 2. `itemDiscount = discount.calculateDiscount(gross)`
  /// 3. `lineNet = gross - itemDiscount`
  static CalculatedLineItem calculateLine(InvoiceLineInput input) {
    final product = BigInt.from(input.quantity.milliUnits) *
        BigInt.from(input.unitPrice.paise);
    final grossPaise = Money.roundHalfUp(product, BigInt.from(1000));
    final gross = Money.fromPaise(grossPaise);

    final discountAmount = input.discount.calculateDiscount(gross);
    final net = gross - discountAmount;

    return CalculatedLineItem(
      id: input.id,
      lineOrder: input.lineOrder,
      name: input.name,
      description: input.description,
      unitLabel: input.unitLabel,
      quantity: input.quantity,
      unitPrice: input.unitPrice,
      grossAmount: gross,
      discount: input.discount,
      discountAmount: discountAmount,
      netBeforeInvoiceDiscount: net,
      allocatedInvoiceDiscount: Money.zero,
      taxableAmount: net,
      taxAmount: Money.zero,
      lineTotal: net,
      productServiceId: input.productServiceId,
      gstRateBps: input.gstRateBps,
      hsnSac: input.hsnSac,
    );
  }

  /// Allocates invoice-level discount proportionally across lines using largest remainder in paise.
  ///
  /// Follows INVOICE_ENGINE.md Section 4:
  /// 1. `baseShare_i = floor(D * w_i / sum(w))` and `remainder_i = (D * w_i) mod sum(w)`
  /// 2. Compute leftover paise: `D - sum(baseShare_i)`
  /// 3. Distribute 1 paise to lines sorted by:
  ///    - descending remainder
  ///    - ascending lineOrder (tie-breaker)
  ///    - ascending stable ID (tie-breaker)
  /// 4. Resulting allocations sum exactly to `invoiceDiscount`.
  static Map<String, Money> allocateInvoiceDiscount({
    required List<CalculatedLineItem> lines,
    required Money invoiceDiscount,
    required Money netBeforeInvoiceDiscount,
  }) {
    if (invoiceDiscount.isZero || lines.isEmpty) {
      return {for (final line in lines) line.id: Money.zero};
    }

    if (netBeforeInvoiceDiscount.isZero) {
      if (invoiceDiscount > Money.zero) {
        throw const ValidationFailure(
          message:
              'A zero net base cannot have a non-zero invoice discount',
          code: 'ZERO_BASE_INVOICE_DISCOUNT',
        );
      }
      return {for (final line in lines) line.id: Money.zero};
    }

    if (invoiceDiscount > netBeforeInvoiceDiscount) {
      throw ValidationFailure(
        message:
            'Invoice discount ($invoiceDiscount) cannot exceed net base ($netBeforeInvoiceDiscount)',
        code: 'EXCESS_INVOICE_DISCOUNT',
      );
    }

    final bigD = BigInt.from(invoiceDiscount.paise);
    final bigSumW = BigInt.from(netBeforeInvoiceDiscount.paise);

    final shares = <_LineShare>[];
    var totalBaseShare = BigInt.zero;

    for (final line in lines) {
      final w = BigInt.from(line.netBeforeInvoiceDiscount.paise);
      final product = bigD * w;
      final baseShare = product ~/ bigSumW;
      final remainder = product % bigSumW;
      totalBaseShare += baseShare;
      shares.add(_LineShare(
        line: line,
        baseShare: baseShare,
        remainder: remainder,
      ));
    }

    final leftover = (bigD - totalBaseShare).toInt();

    // Sort to distribute leftover paise deterministically
    shares.sort((a, b) {
      final remCmp = b.remainder.compareTo(a.remainder);
      if (remCmp != 0) return remCmp;
      final orderCmp = a.line.lineOrder.compareTo(b.line.lineOrder);
      if (orderCmp != 0) return orderCmp;
      return a.line.id.compareTo(b.line.id);
    });

    final allocationMap = <String, Money>{};
    for (int i = 0; i < shares.length; i++) {
      final extra = i < leftover ? BigInt.one : BigInt.zero;
      final totalAllocated = shares[i].baseShare + extra;
      if (!totalAllocated.isValidInt) {
        throw const OverflowException('Discount allocation overflow');
      }
      allocationMap[shares[i].line.id] =
          Money.fromPaise(totalAllocated.toInt());
    }

    return allocationMap;
  }

  /// Calculates complete invoice totals, line distributions, payments, and derived status.
  static CalculatedInvoice calculateInvoice({
    required List<InvoiceLineInput> lines,
    Discount invoiceDiscount = const Discount.none(),
    List<AdditionalCharge> charges = const [],
    String taxMode = 'none',
    List<PaymentAllocationInput> paymentAllocations = const [],
    InvoiceStatus status = InvoiceStatus.draft,
    AppDate? dueDate,
    AppDate? asOfDate,
  }) {
    // 1. Sort line inputs by lineOrder then id to guarantee deterministic processing
    final sortedInputs = List<InvoiceLineInput>.from(lines)
      ..sort((a, b) {
        final orderCmp = a.lineOrder.compareTo(b.lineOrder);
        if (orderCmp != 0) return orderCmp;
        return a.id.compareTo(b.id);
      });

    // 2. Calculate initial line items
    final calculatedLines = sortedInputs.map(calculateLine).toList();

    // 3. Compute subtotal, item discount total, and net before invoice discount
    var subtotalPaise = BigInt.zero;
    var itemDiscountPaise = BigInt.zero;
    var netBeforeInvoiceDiscountPaise = BigInt.zero;

    for (final line in calculatedLines) {
      subtotalPaise += BigInt.from(line.grossAmount.paise);
      itemDiscountPaise += BigInt.from(line.discountAmount.paise);
      netBeforeInvoiceDiscountPaise +=
          BigInt.from(line.netBeforeInvoiceDiscount.paise);
    }

    if (!subtotalPaise.isValidInt ||
        !itemDiscountPaise.isValidInt ||
        !netBeforeInvoiceDiscountPaise.isValidInt) {
      throw const OverflowException('Subtotal calculation overflow');
    }

    final subtotal = Money.fromPaise(subtotalPaise.toInt());
    final itemDiscountTotal = Money.fromPaise(itemDiscountPaise.toInt());
    final netBeforeInvoiceDiscount =
        Money.fromPaise(netBeforeInvoiceDiscountPaise.toInt());

    // 4. Calculate invoice discount
    final invoiceDiscountAmount =
        invoiceDiscount.calculateDiscount(netBeforeInvoiceDiscount);

    // 5. Allocate invoice discount across lines
    final allocationMap = allocateInvoiceDiscount(
      lines: calculatedLines,
      invoiceDiscount: invoiceDiscountAmount,
      netBeforeInvoiceDiscount: netBeforeInvoiceDiscount,
    );

    // 6. Update lines with allocated discount and final line total
    final finalLines = calculatedLines.map((line) {
      final allocated = allocationMap[line.id] ?? Money.zero;
      final net = line.netBeforeInvoiceDiscount - allocated;
      final rate = taxMode == 'none' ? 0 : line.gstRateBps;
      final inclusive = taxMode == 'inclusive';
      final taxable = inclusive
          ? Money.fromPaise(Money.roundHalfUp(
              BigInt.from(net.paise) * BigInt.from(10000),
              BigInt.from(10000 + rate),
            ))
          : net;
      final tax = inclusive
          ? net - taxable
          : Money.fromPaise(Money.roundHalfUp(
              BigInt.from(taxable.paise) * BigInt.from(rate),
              BigInt.from(10000),
            ));
      final total = taxable + tax;
      return line.copyWith(
        allocatedInvoiceDiscount: allocated,
        taxableAmount: taxable,
        taxAmount: tax,
        lineTotal: total,
      );
    }).toList();

    // 7. Sum additional charges
    var chargesTotalPaise = BigInt.zero;
    for (final charge in charges) {
      chargesTotalPaise += BigInt.from(charge.amount.paise);
    }
    if (!chargesTotalPaise.isValidInt) {
      throw const OverflowException('Additional charges overflow');
    }
    final chargesTotal = Money.fromPaise(chargesTotalPaise.toInt());

    // 8. Grand total
    final taxTotal = finalLines.fold(Money.zero, (sum, line) => sum + line.taxAmount);
    const roundingAdjustment = Money.zero;

    final grandTotalBig = BigInt.from(netBeforeInvoiceDiscount.paise) -
        BigInt.from(invoiceDiscountAmount.paise) +
        BigInt.from(chargesTotal.paise) +
        BigInt.from(taxMode == 'inclusive' ? 0 : taxTotal.paise) +
        BigInt.from(roundingAdjustment.paise);

    if (!grandTotalBig.isValidInt) {
      throw const OverflowException('Grand total calculation overflow');
    }
    if (grandTotalBig < BigInt.zero) {
      throw ValidationFailure(
        message: 'Invoice grand total cannot be negative: $grandTotalBig',
        code: 'NEGATIVE_GRAND_TOTAL',
      );
    }
    final grandTotal = Money.fromPaise(grandTotalBig.toInt());

    // 9. Process payment allocations
    var amountPaidPaise = BigInt.zero;
    for (final allocation in paymentAllocations) {
      if (!allocation.isVoided) {
        amountPaidPaise += BigInt.from(allocation.amount.paise);
      }
    }
    if (!amountPaidPaise.isValidInt) {
      throw const OverflowException('Payments calculation overflow');
    }
    final amountPaid = Money.fromPaise(amountPaidPaise.toInt());

    // Overpayment validation
    if (amountPaid > grandTotal) {
      throw ValidationFailure(
        message:
            'Total active payments ($amountPaid) exceed invoice grand total ($grandTotal)',
        code: 'OVERPAYMENT',
      );
    }

    // Cancellation invariant check (MVP blocks cancellation with active payments)
    if (status == InvoiceStatus.cancelled && amountPaid > Money.zero) {
      throw const ValidationFailure(
        message: 'Cannot cancel an invoice with active payments',
        code: 'CANCEL_WITH_PAYMENTS_DENIED',
      );
    }

    final balanceDue = grandTotal - amountPaid;

    // 10. Derived lifecycle status
    final derivedStatus = deriveInvoiceStatus(
      status: status,
      grandTotal: grandTotal,
      amountPaid: amountPaid,
      dueDate: dueDate,
      asOfDate: asOfDate,
    );

    return CalculatedInvoice(
      lines: finalLines,
      subtotal: subtotal,
      itemDiscountTotal: itemDiscountTotal,
      netBeforeInvoiceDiscount: netBeforeInvoiceDiscount,
      invoiceDiscountInput: invoiceDiscount,
      invoiceDiscount: invoiceDiscountAmount,
      charges: List.unmodifiable(charges),
      chargesTotal: chargesTotal,
      taxTotal: taxTotal,
      roundingAdjustment: roundingAdjustment,
      grandTotal: grandTotal,
      amountPaid: amountPaid,
      balanceDue: balanceDue,
      derivedStatus: derivedStatus,
    );
  }
}

class _LineShare {
  const _LineShare({
    required this.line,
    required this.baseShare,
    required this.remainder,
  });

  final CalculatedLineItem line;
  final BigInt baseShare;
  final BigInt remainder;
}
