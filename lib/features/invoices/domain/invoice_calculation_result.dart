import 'package:meta/meta.dart';
import 'package:offline_bill/core/money/money.dart';
import 'package:offline_bill/features/invoices/domain/additional_charge.dart';
import 'package:offline_bill/features/invoices/domain/discount.dart';
import 'package:offline_bill/features/invoices/domain/invoice_line.dart';
import 'package:offline_bill/features/invoices/domain/invoice_status.dart';

/// Immutable calculation result for an invoice.
///
/// Principles from INVOICE_ENGINE.md:
/// - Single source of truth for financial calculations.
/// - Single, immutable result returned by [InvoiceCalculator].
/// - All monetary values are integer paise [Money].
@immutable
class CalculatedInvoice {
  const CalculatedInvoice({
    required this.lines,
    required this.subtotal,
    required this.itemDiscountTotal,
    required this.netBeforeInvoiceDiscount,
    required this.invoiceDiscountInput,
    required this.invoiceDiscount,
    required this.charges,
    required this.chargesTotal,
    required this.taxTotal,
    required this.roundingAdjustment,
    required this.grandTotal,
    required this.amountPaid,
    required this.balanceDue,
    required this.derivedStatus,
  });

  /// All calculated line items in stable line order, with allocated invoice discounts.
  final List<CalculatedLineItem> lines;

  /// Sum of all line item gross amounts (`roundHalfUp(quantity * unitPrice)`).
  final Money subtotal;

  /// Sum of all line item discounts.
  final Money itemDiscountTotal;

  /// Total net amount before invoice discount (`subtotal - itemDiscountTotal`).
  final Money netBeforeInvoiceDiscount;

  /// The input discount definition applied at the invoice level.
  final Discount invoiceDiscountInput;

  /// Total applied invoice-level discount (`sum(line.allocatedInvoiceDiscount)`).
  final Money invoiceDiscount;

  /// Additional charges applied to the invoice.
  final List<AdditionalCharge> charges;

  /// Sum of all labeled additional charges.
  final Money chargesTotal;

  /// Total tax amount (always [Money.zero] in MVP).
  final Money taxTotal;

  /// Rounding adjustment (always [Money.zero] in MVP).
  final Money roundingAdjustment;

  /// Grand total: `netBeforeInvoiceDiscount - invoiceDiscount + chargesTotal + taxTotal + roundingAdjustment`.
  final Money grandTotal;

  /// Total active (non-voided) payments allocated to this invoice.
  final Money amountPaid;

  /// Remaining balance due: `grandTotal - amountPaid`.
  final Money balanceDue;

  /// Derived status reflecting payment state, due date, and invoice lifecycle.
  final DerivedInvoiceStatus derivedStatus;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is CalculatedInvoice &&
          subtotal == other.subtotal &&
          itemDiscountTotal == other.itemDiscountTotal &&
          netBeforeInvoiceDiscount == other.netBeforeInvoiceDiscount &&
          invoiceDiscountInput == other.invoiceDiscountInput &&
          invoiceDiscount == other.invoiceDiscount &&
          chargesTotal == other.chargesTotal &&
          taxTotal == other.taxTotal &&
          roundingAdjustment == other.roundingAdjustment &&
          grandTotal == other.grandTotal &&
          amountPaid == other.amountPaid &&
          balanceDue == other.balanceDue &&
          derivedStatus == other.derivedStatus;

  @override
  int get hashCode => Object.hash(
        subtotal,
        itemDiscountTotal,
        netBeforeInvoiceDiscount,
        invoiceDiscountInput,
        invoiceDiscount,
        chargesTotal,
        taxTotal,
        roundingAdjustment,
        grandTotal,
        amountPaid,
        balanceDue,
        derivedStatus,
      );

  @override
  String toString() =>
      'CalculatedInvoice(subtotal: $subtotal, discount: $invoiceDiscount, grandTotal: $grandTotal, paid: $amountPaid, balance: $balanceDue, status: ${derivedStatus.displayName})';
}
