import 'package:meta/meta.dart';
import 'package:offline_bill/core/errors/app_failure.dart';
import 'package:offline_bill/core/money/money.dart';
import 'package:offline_bill/core/quantity/quantity.dart';
import 'package:offline_bill/features/invoices/domain/discount.dart';
import 'package:offline_bill/features/invoices/domain/invoice_line.dart';

/// Line item for an invoice, representing a persisted row in `invoice_items`.
///
/// Follows DATABASE_SCHEMA.md and INVOICE_ENGINE.md:
/// - Represents line items for both draft and issued invoices.
/// - Stores immutable snapshots of service name, description, unit label, rate, and totals.
@immutable
class InvoiceItem {
  InvoiceItem({
    required this.id,
    required this.invoiceId,
    this.hsnSac,
    this.gstRateBps = 0,
    this.productServiceId,
    required this.lineOrder,
    required String nameSnapshot,
    String? descriptionSnapshot,
    String unitLabelSnapshot = 'service',
    required this.quantity,
    required this.unitPrice,
    required this.grossAmount,
    this.discount = const Discount.none(),
    required this.discountAmount,
    required this.netBeforeInvoiceDiscount,
    this.invoiceDiscountShare = Money.zero,
    required this.taxableAmount,
    this.taxAmount = Money.zero,
    required this.lineTotal,
    required this.createdAt,
    required this.updatedAt,
  })  : nameSnapshot = nameSnapshot.trim(),
        descriptionSnapshot = _trimOrNull(descriptionSnapshot),
        unitLabelSnapshot = unitLabelSnapshot.trim().isEmpty
            ? 'service'
            : unitLabelSnapshot.trim() {
    if (this.nameSnapshot.isEmpty) {
      throw const ValidationFailure(
        message: 'Line item name cannot be empty',
        code: 'EMPTY_LINE_NAME',
      );
    }
    if (this.nameSnapshot.length > 200) {
      throw const ValidationFailure(
        message: 'Line item name cannot exceed 200 characters',
        code: 'LINE_NAME_TOO_LONG',
      );
    }
    if (lineOrder < 0) {
      throw ValidationFailure(
        message: 'Line order must be non-negative: $lineOrder',
        code: 'NEGATIVE_LINE_ORDER',
      );
    }
    if (!quantity.isPositive) {
      throw const ValidationFailure(
        message: 'Line item quantity must be positive (> 0)',
        code: 'NON_POSITIVE_QUANTITY',
      );
    }
    if (unitPrice.isNegative) {
      throw ValidationFailure(
        message: 'Unit price cannot be negative: $unitPrice',
        code: 'NEGATIVE_UNIT_PRICE',
      );
    }
    if (grossAmount.isNegative ||
        discountAmount.isNegative ||
        netBeforeInvoiceDiscount.isNegative ||
        invoiceDiscountShare.isNegative ||
        taxableAmount.isNegative ||
        taxAmount.isNegative ||
        lineTotal.isNegative) {
      throw const ValidationFailure(
        message: 'Computed financial amounts cannot be negative',
        code: 'NEGATIVE_FINANCIAL_AMOUNT',
      );
    }
  }

  static String? _trimOrNull(String? value) {
    if (value == null) return null;
    final trimmed = value.trim();
    return trimmed.isEmpty ? null : trimmed;
  }

  /// Creates an [InvoiceItem] from a [CalculatedLineItem] and context.
  factory InvoiceItem.fromCalculatedLine({
    required String id,
    required String invoiceId,
    String? productServiceId,
    required CalculatedLineItem line,
    required int now,
  }) {
    return InvoiceItem(
      id: id,
      invoiceId: invoiceId,
      hsnSac: line.hsnSac,
      gstRateBps: line.gstRateBps,
      productServiceId: productServiceId,
      lineOrder: line.lineOrder,
      nameSnapshot: line.name,
      descriptionSnapshot: line.description,
      unitLabelSnapshot: line.unitLabel,
      quantity: line.quantity,
      unitPrice: line.unitPrice,
      grossAmount: line.grossAmount,
      discount: line.discount,
      discountAmount: line.discountAmount,
      netBeforeInvoiceDiscount: line.netBeforeInvoiceDiscount,
      invoiceDiscountShare: line.allocatedInvoiceDiscount,
      taxableAmount: line.taxableAmount,
      taxAmount: line.taxAmount,
      lineTotal: line.lineTotal,
      createdAt: now,
      updatedAt: now,
    );
  }

  final String id;
  final String invoiceId;
  final String? hsnSac;
  final int gstRateBps;
  final String? productServiceId;
  final int lineOrder;
  final String nameSnapshot;
  final String? descriptionSnapshot;
  final String unitLabelSnapshot;
  final Quantity quantity;
  final Money unitPrice;
  final Money grossAmount;
  final Discount discount;
  final Money discountAmount;
  final Money netBeforeInvoiceDiscount;
  final Money invoiceDiscountShare;
  final Money taxableAmount;
  final Money taxAmount;
  final Money lineTotal;
  final int createdAt;
  final int updatedAt;

  /// Converts this item back into an [InvoiceLineInput] for editing or recalculating.
  InvoiceLineInput toLineInput({String? replacementId}) {
    return InvoiceLineInput(
      id: replacementId ?? id,
      lineOrder: lineOrder,
      name: nameSnapshot,
      description: descriptionSnapshot,
      unitLabel: unitLabelSnapshot,
      quantity: quantity,
      unitPrice: unitPrice,
      discount: discount,
      hsnSac: hsnSac,
      gstRateBps: gstRateBps,
      productServiceId: productServiceId,
    );
  }

  InvoiceItem copyWith({
    String? invoiceId,
    String? productServiceId,
    int? lineOrder,
    String? nameSnapshot,
    String? descriptionSnapshot,
    String? unitLabelSnapshot,
    Quantity? quantity,
    Money? unitPrice,
    Money? grossAmount,
    Discount? discount,
    Money? discountAmount,
    Money? netBeforeInvoiceDiscount,
    Money? invoiceDiscountShare,
    Money? taxableAmount,
    Money? taxAmount,
    Money? lineTotal,
    int? updatedAt,
  }) {
    return InvoiceItem(
      id: id,
      invoiceId: invoiceId ?? this.invoiceId,
      hsnSac: hsnSac,
      gstRateBps: gstRateBps,
      productServiceId: productServiceId ?? this.productServiceId,
      lineOrder: lineOrder ?? this.lineOrder,
      nameSnapshot: nameSnapshot ?? this.nameSnapshot,
      descriptionSnapshot: descriptionSnapshot ?? this.descriptionSnapshot,
      unitLabelSnapshot: unitLabelSnapshot ?? this.unitLabelSnapshot,
      quantity: quantity ?? this.quantity,
      unitPrice: unitPrice ?? this.unitPrice,
      grossAmount: grossAmount ?? this.grossAmount,
      discount: discount ?? this.discount,
      discountAmount: discountAmount ?? this.discountAmount,
      netBeforeInvoiceDiscount:
          netBeforeInvoiceDiscount ?? this.netBeforeInvoiceDiscount,
      invoiceDiscountShare: invoiceDiscountShare ?? this.invoiceDiscountShare,
      taxableAmount: taxableAmount ?? this.taxableAmount,
      taxAmount: taxAmount ?? this.taxAmount,
      lineTotal: lineTotal ?? this.lineTotal,
      createdAt: createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is InvoiceItem &&
          id == other.id &&
          invoiceId == other.invoiceId &&
          hsnSac == other.hsnSac &&
          gstRateBps == other.gstRateBps &&
          productServiceId == other.productServiceId &&
          lineOrder == other.lineOrder &&
          nameSnapshot == other.nameSnapshot &&
          descriptionSnapshot == other.descriptionSnapshot &&
          unitLabelSnapshot == other.unitLabelSnapshot &&
          quantity == other.quantity &&
          unitPrice == other.unitPrice &&
          grossAmount == other.grossAmount &&
          discount == other.discount &&
          discountAmount == other.discountAmount &&
          netBeforeInvoiceDiscount == other.netBeforeInvoiceDiscount &&
          invoiceDiscountShare == other.invoiceDiscountShare &&
          taxableAmount == other.taxableAmount &&
          taxAmount == other.taxAmount &&
          lineTotal == other.lineTotal &&
          createdAt == other.createdAt &&
          updatedAt == other.updatedAt;

  @override
  int get hashCode => Object.hash(
        id,
        invoiceId,
        productServiceId,
        lineOrder,
        nameSnapshot,
        descriptionSnapshot,
        unitLabelSnapshot,
        quantity,
        unitPrice,
        grossAmount,
        discount,
        discountAmount,
        netBeforeInvoiceDiscount,
        invoiceDiscountShare,
        taxableAmount,
        taxAmount,
        lineTotal,
      );

  @override
  String toString() =>
      'InvoiceItem(id: $id, order: $lineOrder, name: $nameSnapshot, qty: $quantity, price: $unitPrice, total: $lineTotal)';
}
