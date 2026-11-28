import 'package:meta/meta.dart';
import 'package:offline_bill/core/dates/app_date.dart';
import 'package:offline_bill/core/errors/app_failure.dart';
import 'package:offline_bill/core/money/money.dart';
import 'package:offline_bill/features/invoices/domain/additional_charge.dart';
import 'package:offline_bill/features/invoices/domain/discount.dart';
import 'package:offline_bill/features/invoices/domain/invoice_item.dart';
import 'package:offline_bill/features/invoices/domain/invoice_status.dart';

/// Full aggregate root entity representing an invoice.
///
/// Follows DATABASE_SCHEMA.md, INVOICE_ENGINE.md, and PRD.md:
/// - Base status is `draft`, `issued`, or `cancelled`.
/// - Issued invoices are immutable snapshots of seller, buyer, line items, and totals.
/// - Unpaid issued invoices can be cancelled with a mandatory audit reason.
@immutable
class Invoice {
  Invoice({
    required this.id,
    required this.businessId,
    this.customerId,
    this.correctsInvoiceId,
    this.invoiceNumber,
    this.sequenceNumber,
    this.status = InvoiceStatus.draft,
    required this.invoiceDate,
    this.dueDate,
    this.currencyCode = 'INR',
    this.sellerNameSnapshot = '',
    this.sellerPhoneSnapshot,
    this.sellerEmailSnapshot,
    this.sellerGstinSnapshot,
    this.customerGstinSnapshot,
    this.signatureImageSnapshot,
    this.sellerAddressSnapshot,
    required String customerNameSnapshot,
    this.customerPhoneSnapshot,
    this.customerEmailSnapshot,
    this.customerAddressSnapshot,
    this.termsSnapshot,
    this.items = const [],
    this.charges = const [],
    this.subtotal = Money.zero,
    this.itemDiscountTotal = Money.zero,
    this.invoiceDiscountInput = const Discount.none(),
    this.invoiceDiscount = Money.zero,
    this.chargesTotal = Money.zero,
    this.taxTotal = Money.zero,
    this.roundingAdjustment = Money.zero,
    this.grandTotal = Money.zero,
    this.amountPaid = Money.zero,
    this.taxMode = 'none',
    this.placeOfSupplyCode,
    this.cancelledAt,
    String? cancellationReason,
    this.issuedAt,
    required this.createdAt,
    required this.updatedAt,
  })  : customerNameSnapshot = customerNameSnapshot.trim(),
        cancellationReason = _trimOrNull(cancellationReason) {
    // Due date validation
    if (dueDate != null && dueDate!.isBefore(invoiceDate)) {
      throw ValidationFailure(
        message: 'Due date ($dueDate) cannot precede invoice date ($invoiceDate)',
        code: 'DUE_DATE_PRECEDES_INVOICE_DATE',
      );
    }

    // Issued state invariants
    if (status == InvoiceStatus.issued) {
      if (invoiceNumber == null || invoiceNumber!.trim().isEmpty) {
        throw const ValidationFailure(
          message: 'Issued invoice must have an assigned invoice number',
          code: 'MISSING_INVOICE_NUMBER',
        );
      }
      if (sequenceNumber == null || sequenceNumber! <= 0) {
        throw const ValidationFailure(
          message: 'Issued invoice must have a positive sequence number',
          code: 'INVALID_SEQUENCE_NUMBER',
        );
      }
      if (sellerNameSnapshot.trim().isEmpty) {
        throw const ValidationFailure(
          message: 'Issued invoice requires a seller business name snapshot',
          code: 'MISSING_SELLER_NAME_SNAPSHOT',
        );
      }
      if (this.customerNameSnapshot.isEmpty) {
        throw const ValidationFailure(
          message: 'Issued invoice requires a customer name snapshot',
          code: 'EMPTY_CUSTOMER_NAME_SNAPSHOT',
        );
      }
      if (items.isEmpty) {
        throw const ValidationFailure(
          message: 'Issued invoice must contain at least one line item',
          code: 'EMPTY_INVOICE_ITEMS',
        );
      }
      if (issuedAt == null) {
        throw const ValidationFailure(
          message: 'Issued invoice requires an issuedAt timestamp',
          code: 'MISSING_ISSUED_AT',
        );
      }
    }

    // Cancelled state invariants
    if (status == InvoiceStatus.cancelled) {
      if (cancellationReason == null || cancellationReason.isEmpty) {
        throw const ValidationFailure(
          message: 'Cancelled invoice requires a cancellation reason',
          code: 'MISSING_CANCELLATION_REASON',
        );
      }
      if (cancelledAt == null) {
        throw const ValidationFailure(
          message: 'Cancelled invoice requires a cancelledAt timestamp',
          code: 'MISSING_CANCELLED_AT',
        );
      }
    }
  }

  static String? _trimOrNull(String? value) {
    if (value == null) return null;
    final trimmed = value.trim();
    return trimmed.isEmpty ? null : trimmed;
  }

  final String id;
  final String businessId;
  final String? customerId;
  final String? correctsInvoiceId;
  final String? invoiceNumber;
  final int? sequenceNumber;
  final InvoiceStatus status;
  final AppDate invoiceDate;
  final AppDate? dueDate;
  final String currencyCode;
  final String sellerNameSnapshot;
  final String? sellerPhoneSnapshot;
  final String? sellerEmailSnapshot;
  final String? sellerGstinSnapshot;
  final String? customerGstinSnapshot;
  final String? signatureImageSnapshot;
  final String? sellerAddressSnapshot;
  final String customerNameSnapshot;
  final String? customerPhoneSnapshot;
  final String? customerEmailSnapshot;
  final String? customerAddressSnapshot;
  final String? termsSnapshot;
  final List<InvoiceItem> items;
  final List<AdditionalCharge> charges;
  final Money subtotal;
  final Money itemDiscountTotal;
  final Discount invoiceDiscountInput;
  final Money invoiceDiscount;
  final Money chargesTotal;
  final Money taxTotal;
  final Money roundingAdjustment;
  final Money grandTotal;
  final Money amountPaid;
  final String taxMode;
  final String? placeOfSupplyCode;
  final int? cancelledAt;
  final String? cancellationReason;
  final int? issuedAt;
  final int createdAt;
  final int updatedAt;

  /// Remaining unpaid balance due on this invoice.
  Money get balanceDue => grandTotal - amountPaid;

  /// Lifecycle status derived from base status, amounts, and dates.
  DerivedInvoiceStatus get derivedStatus => deriveInvoiceStatus(
        status: status,
        grandTotal: grandTotal,
        amountPaid: amountPaid,
        dueDate: dueDate,
      );

  bool get isDraft => status == InvoiceStatus.draft;
  bool get isIssued => status == InvoiceStatus.issued;
  bool get isCancelled => status == InvoiceStatus.cancelled;

  Invoice copyWith({
    String? customerId,
    String? correctsInvoiceId,
    String? invoiceNumber,
    int? sequenceNumber,
    InvoiceStatus? status,
    AppDate? invoiceDate,
    AppDate? dueDate,
    String? currencyCode,
    String? sellerNameSnapshot,
    String? sellerPhoneSnapshot,
    String? sellerEmailSnapshot,
    String? sellerGstinSnapshot,
    String? customerGstinSnapshot,
    String? signatureImageSnapshot,
    String? sellerAddressSnapshot,
    String? customerNameSnapshot,
    String? customerPhoneSnapshot,
    String? customerEmailSnapshot,
    String? customerAddressSnapshot,
    String? termsSnapshot,
    List<InvoiceItem>? items,
    List<AdditionalCharge>? charges,
    Money? subtotal,
    Money? itemDiscountTotal,
    Discount? invoiceDiscountInput,
    Money? invoiceDiscount,
    Money? chargesTotal,
    Money? taxTotal,
    Money? roundingAdjustment,
    Money? grandTotal,
    Money? amountPaid,
    String? taxMode,
    String? placeOfSupplyCode,
    int? cancelledAt,
    String? cancellationReason,
    int? issuedAt,
    int? updatedAt,
  }) {
    return Invoice(
      id: id,
      businessId: businessId,
      customerId: customerId ?? this.customerId,
      correctsInvoiceId: correctsInvoiceId ?? this.correctsInvoiceId,
      invoiceNumber: invoiceNumber ?? this.invoiceNumber,
      sequenceNumber: sequenceNumber ?? this.sequenceNumber,
      status: status ?? this.status,
      invoiceDate: invoiceDate ?? this.invoiceDate,
      dueDate: dueDate ?? this.dueDate,
      currencyCode: currencyCode ?? this.currencyCode,
      sellerNameSnapshot: sellerNameSnapshot ?? this.sellerNameSnapshot,
      sellerPhoneSnapshot: sellerPhoneSnapshot ?? this.sellerPhoneSnapshot,
      sellerEmailSnapshot: sellerEmailSnapshot ?? this.sellerEmailSnapshot,
      sellerGstinSnapshot: sellerGstinSnapshot ?? this.sellerGstinSnapshot,
      customerGstinSnapshot: customerGstinSnapshot ?? this.customerGstinSnapshot,
      signatureImageSnapshot: signatureImageSnapshot ?? this.signatureImageSnapshot,
      sellerAddressSnapshot: sellerAddressSnapshot ?? this.sellerAddressSnapshot,
      customerNameSnapshot: customerNameSnapshot ?? this.customerNameSnapshot,
      customerPhoneSnapshot: customerPhoneSnapshot ?? this.customerPhoneSnapshot,
      customerEmailSnapshot: customerEmailSnapshot ?? this.customerEmailSnapshot,
      customerAddressSnapshot:
          customerAddressSnapshot ?? this.customerAddressSnapshot,
      termsSnapshot: termsSnapshot ?? this.termsSnapshot,
      items: items ?? this.items,
      charges: charges ?? this.charges,
      subtotal: subtotal ?? this.subtotal,
      itemDiscountTotal: itemDiscountTotal ?? this.itemDiscountTotal,
      invoiceDiscountInput: invoiceDiscountInput ?? this.invoiceDiscountInput,
      invoiceDiscount: invoiceDiscount ?? this.invoiceDiscount,
      chargesTotal: chargesTotal ?? this.chargesTotal,
      taxTotal: taxTotal ?? this.taxTotal,
      roundingAdjustment: roundingAdjustment ?? this.roundingAdjustment,
      grandTotal: grandTotal ?? this.grandTotal,
      amountPaid: amountPaid ?? this.amountPaid,
      taxMode: taxMode ?? this.taxMode,
      placeOfSupplyCode: placeOfSupplyCode ?? this.placeOfSupplyCode,
      cancelledAt: cancelledAt ?? this.cancelledAt,
      cancellationReason: cancellationReason ?? this.cancellationReason,
      issuedAt: issuedAt ?? this.issuedAt,
      createdAt: createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Invoice &&
          id == other.id &&
          businessId == other.businessId &&
          customerId == other.customerId &&
          correctsInvoiceId == other.correctsInvoiceId &&
          invoiceNumber == other.invoiceNumber &&
          sequenceNumber == other.sequenceNumber &&
          status == other.status &&
          invoiceDate == other.invoiceDate &&
          dueDate == other.dueDate &&
          currencyCode == other.currencyCode &&
          customerNameSnapshot == other.customerNameSnapshot &&
          subtotal == other.subtotal &&
          grandTotal == other.grandTotal &&
          amountPaid == other.amountPaid &&
          cancelledAt == other.cancelledAt &&
          cancellationReason == other.cancellationReason &&
          issuedAt == other.issuedAt &&
          createdAt == other.createdAt &&
          updatedAt == other.updatedAt;

  @override
  int get hashCode => Object.hash(
        id,
        businessId,
        invoiceNumber,
        sequenceNumber,
        status,
        invoiceDate,
        dueDate,
        customerNameSnapshot,
        grandTotal,
        amountPaid,
        cancelledAt,
        issuedAt,
      );

  @override
  String toString() =>
      'Invoice(id: $id, number: $invoiceNumber, status: ${status.name}, total: $grandTotal, customer: $customerNameSnapshot)';
}
