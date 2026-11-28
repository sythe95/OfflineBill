import 'package:meta/meta.dart';
import 'package:offline_bill/core/errors/app_failure.dart';
import 'package:offline_bill/core/money/money.dart';
import 'package:offline_bill/core/quantity/quantity.dart';
import 'package:offline_bill/features/invoices/domain/discount.dart';

/// Input data for an invoice line item.
@immutable
class InvoiceLineInput {
  InvoiceLineInput({
    required this.id,
    required this.lineOrder,
    required String name,
    this.description,
    this.unitLabel = 'service',
    required this.quantity,
    required this.unitPrice,
    this.discount = const Discount.none(),
    this.hsnSac,
    this.gstRateBps = 0,
    this.productServiceId,
  }) : name = name.trim() {
    if (gstRateBps < 0 || gstRateBps > 10000) {
      throw const ValidationFailure(message: 'Enter a GST rate between 0 and 100%');
    }
    if (this.name.isEmpty) {
      throw const ValidationFailure(
        message: 'Line item name cannot be empty',
        code: 'EMPTY_LINE_NAME',
      );
    }
    if (this.name.length > 200) {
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
    if (unitPrice < Money.zero) {
      throw ValidationFailure(
        message: 'Unit price cannot be negative: $unitPrice',
        code: 'NEGATIVE_UNIT_PRICE',
      );
    }
  }

  final String id;
  final int lineOrder;
  final String name;
  final String? description;
  final String unitLabel;
  final Quantity quantity;
  final Money unitPrice;
  final Discount discount;
  final String? hsnSac;
  final int gstRateBps;
  final String? productServiceId;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is InvoiceLineInput &&
          id == other.id &&
          lineOrder == other.lineOrder &&
          name == other.name &&
          description == other.description &&
          unitLabel == other.unitLabel &&
          quantity == other.quantity &&
          unitPrice == other.unitPrice &&
          discount == other.discount &&
          hsnSac == other.hsnSac &&
          gstRateBps == other.gstRateBps &&
          productServiceId == other.productServiceId;

  @override
  int get hashCode => Object.hash(
        id,
        lineOrder,
        name,
        description,
        unitLabel,
        quantity,
        unitPrice,
        discount,
        productServiceId,
      );

  @override
  String toString() =>
      'InvoiceLineInput(id: $id, order: $lineOrder, name: $name, qty: $quantity, price: $unitPrice, disc: $discount)';
}

/// Calculated, immutable result for a line item.
@immutable
class CalculatedLineItem {
  const CalculatedLineItem({
    required this.id,
    required this.lineOrder,
    required this.name,
    this.description,
    required this.unitLabel,
    required this.quantity,
    required this.unitPrice,
    required this.grossAmount,
    required this.discount,
    required this.discountAmount,
    required this.netBeforeInvoiceDiscount,
    required this.allocatedInvoiceDiscount,
    required this.taxableAmount,
    required this.taxAmount,
    required this.lineTotal,
    this.hsnSac,
    this.gstRateBps = 0,
    this.productServiceId,
  });

  final String id;
  final int lineOrder;
  final String name;
  final String? description;
  final String unitLabel;
  final Quantity quantity;
  final Money unitPrice;
  final Money grossAmount;
  final Discount discount;
  final Money discountAmount;
  final Money netBeforeInvoiceDiscount;
  final Money allocatedInvoiceDiscount;
  final Money taxableAmount;
  final Money taxAmount;
  final Money lineTotal;
  final String? hsnSac;
  final int gstRateBps;
  final String? productServiceId;

  CalculatedLineItem copyWith({
    Money? allocatedInvoiceDiscount,
    Money? taxableAmount,
    Money? taxAmount,
    Money? lineTotal,
  }) {
    return CalculatedLineItem(
      id: id,
      lineOrder: lineOrder,
      name: name,
      description: description,
      unitLabel: unitLabel,
      quantity: quantity,
      unitPrice: unitPrice,
      grossAmount: grossAmount,
      discount: discount,
      discountAmount: discountAmount,
      netBeforeInvoiceDiscount: netBeforeInvoiceDiscount,
      allocatedInvoiceDiscount:
          allocatedInvoiceDiscount ?? this.allocatedInvoiceDiscount,
      taxableAmount: taxableAmount ?? this.taxableAmount,
      taxAmount: taxAmount ?? this.taxAmount,
      lineTotal: lineTotal ?? this.lineTotal,
      hsnSac: hsnSac,
      gstRateBps: gstRateBps,
      productServiceId: productServiceId,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is CalculatedLineItem &&
          id == other.id &&
          lineOrder == other.lineOrder &&
          name == other.name &&
          description == other.description &&
          unitLabel == other.unitLabel &&
          quantity == other.quantity &&
          unitPrice == other.unitPrice &&
          grossAmount == other.grossAmount &&
          discount == other.discount &&
          discountAmount == other.discountAmount &&
          netBeforeInvoiceDiscount == other.netBeforeInvoiceDiscount &&
          allocatedInvoiceDiscount == other.allocatedInvoiceDiscount &&
          taxableAmount == other.taxableAmount &&
          taxAmount == other.taxAmount &&
          lineTotal == other.lineTotal &&
          hsnSac == other.hsnSac &&
          gstRateBps == other.gstRateBps &&
          productServiceId == other.productServiceId;

  @override
  int get hashCode => Object.hash(
        id,
        lineOrder,
        name,
        grossAmount,
        discountAmount,
        netBeforeInvoiceDiscount,
        allocatedInvoiceDiscount,
        taxableAmount,
        taxAmount,
        lineTotal,
      );

  @override
  String toString() =>
      'CalculatedLineItem(id: $id, order: $lineOrder, gross: $grossAmount, net: $netBeforeInvoiceDiscount, total: $lineTotal)';
}
