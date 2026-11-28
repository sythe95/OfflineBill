import 'package:meta/meta.dart';
import 'package:offline_bill/core/dates/app_date.dart';
import 'package:offline_bill/core/errors/app_failure.dart';
import 'package:offline_bill/core/money/money.dart';
import 'package:offline_bill/core/quantity/quantity.dart';
import 'package:offline_bill/features/business_profile/domain/business_profile.dart';
import 'package:offline_bill/features/business_profile/domain/invoice_sequence.dart';
import 'package:offline_bill/features/customers/domain/customer.dart';
import 'package:offline_bill/features/invoices/domain/additional_charge.dart';
import 'package:offline_bill/features/invoices/domain/discount.dart';
import 'package:offline_bill/features/invoices/domain/invoice.dart';
import 'package:offline_bill/features/invoices/domain/invoice_item.dart';
import 'package:offline_bill/features/invoices/domain/invoice_status.dart';
import 'package:offline_bill/features/payments/domain/payment.dart';
import 'package:offline_bill/features/payments/domain/payment_allocation.dart';
import 'package:offline_bill/features/payments/domain/payment_method.dart';
import 'package:offline_bill/features/payments/domain/payment_status.dart';
import 'package:offline_bill/features/services/domain/product_service.dart';

/// Full domain representation of an exportable application dataset.
///
/// Follows ARCHITECTURE.md Section 10 and PRD.md Section 5.10:
/// - Portable, versioned JSON logical backup.
/// - Encapsulates all entities, items, adjustments, receipts, and allocations.
/// - Validates relational invariants and prevents corrupt/tampered imports.
@immutable
class BackupData {
  const BackupData({
    this.profile,
    this.sequence,
    this.customers = const [],
    this.services = const [],
    this.invoices = const [],
    this.payments = const [],
    this.allocations = const [],
    this.appSettings = const {},
  });

  final BusinessProfile? profile;
  final InvoiceSequence? sequence;
  final List<Customer> customers;
  final List<ProductService> services;
  final List<Invoice> invoices;
  final List<Payment> payments;
  final List<PaymentAllocation> allocations;
  final Map<String, dynamic> appSettings;

  Map<String, int> computeEntityCounts() => {
        'profiles': profile != null ? 1 : 0,
        'sequences': sequence != null ? 1 : 0,
        'customers': customers.length,
        'services': services.length,
        'invoices': invoices.length,
        'invoice_items': invoices.fold(0, (sum, inv) => sum + inv.items.length),
        'invoice_adjustments': invoices.fold(0, (sum, inv) => sum + inv.charges.length),
        'payments': payments.length,
        'payment_allocations': allocations.length,
      };

  Map<String, dynamic> toJson() => {
        'profile': profile == null ? null : _profileToJson(profile!),
        'sequence': sequence == null ? null : _sequenceToJson(sequence!),
        'customers': customers.map(_customerToJson).toList(),
        'services': services.map(_serviceToJson).toList(),
        'invoices': invoices.map(_invoiceToJson).toList(),
        'payments': payments.map(_paymentToJson).toList(),
        'allocations': allocations.map(_allocationToJson).toList(),
        'appSettings': appSettings,
      };

  factory BackupData.fromJson(Map<String, dynamic> json) {
    try {
      final rawProfile = json['profile'] as Map<String, dynamic>?;
      final profile = rawProfile != null ? _profileFromJson(rawProfile) : null;

      final rawSeq = json['sequence'] as Map<String, dynamic>?;
      final sequence = rawSeq != null ? _sequenceFromJson(rawSeq) : null;

      final rawCustomers = json['customers'] as List<dynamic>? ?? [];
      final customers = rawCustomers
          .map((c) => _customerFromJson(c as Map<String, dynamic>))
          .toList();

      final rawServices = json['services'] as List<dynamic>? ?? [];
      final services = rawServices
          .map((s) => _serviceFromJson(s as Map<String, dynamic>))
          .toList();

      final rawInvoices = json['invoices'] as List<dynamic>? ?? [];
      final invoices = rawInvoices
          .map((i) => _invoiceFromJson(i as Map<String, dynamic>))
          .toList();

      final rawPayments = json['payments'] as List<dynamic>? ?? [];
      final payments = rawPayments
          .map((p) => _paymentFromJson(p as Map<String, dynamic>))
          .toList();

      final rawAllocations = json['allocations'] as List<dynamic>? ?? [];
      final allocations = rawAllocations
          .map((a) => _allocationFromJson(a as Map<String, dynamic>))
          .toList();

      final appSettings = (json['appSettings'] as Map<String, dynamic>?) ?? {};

      return BackupData(
        profile: profile,
        sequence: sequence,
        customers: customers,
        services: services,
        invoices: invoices,
        payments: payments,
        allocations: allocations,
        appSettings: appSettings,
      );
    } catch (e) {
      if (e is AppFailure) rethrow;
      throw CorruptBackupFailure(
        message: 'Malformed or corrupt data in backup archive: $e',
        code: 'MALFORMED_BACKUP_DATA',
      );
    }
  }

  /// Validates relational and domain invariants across all entities.
  /// Throws [CorruptBackupFailure] or [ConflictFailure] on violation.
  void validateInvariants() {
    // 1. Check duplicate customer IDs
    final customerIds = <String>{};
    for (final c in customers) {
      if (!customerIds.add(c.id)) {
        throw ConflictFailure(
          message: 'Duplicate customer ID found in backup: ${c.id}',
          code: 'DUPLICATE_CUSTOMER_ID',
        );
      }
    }

    // 2. Check duplicate service IDs
    final serviceIds = <String>{};
    for (final s in services) {
      if (!serviceIds.add(s.id)) {
        throw ConflictFailure(
          message: 'Duplicate service ID found in backup: ${s.id}',
          code: 'DUPLICATE_SERVICE_ID',
        );
      }
    }

    // 3. Check duplicate invoice IDs & invoice numbers
    final invoiceIds = <String>{};
    final invoiceNumbers = <String>{};
    for (final inv in invoices) {
      if (!invoiceIds.add(inv.id)) {
        throw ConflictFailure(
          message: 'Duplicate invoice ID found in backup: ${inv.id}',
          code: 'DUPLICATE_INVOICE_ID',
        );
      }
      if (inv.invoiceNumber != null && inv.invoiceNumber!.isNotEmpty) {
        if (!invoiceNumbers.add(inv.invoiceNumber!)) {
          throw ConflictFailure(
            message: 'Duplicate invoice number found in backup: ${inv.invoiceNumber}',
            code: 'DUPLICATE_INVOICE_NUMBER',
          );
        }
      }
    }

    // 4. Check duplicate payment IDs
    final paymentIds = <String>{};
    for (final p in payments) {
      if (!paymentIds.add(p.id)) {
        throw ConflictFailure(
          message: 'Duplicate payment ID found in backup: ${p.id}',
          code: 'DUPLICATE_PAYMENT_ID',
        );
      }
    }

    // 5. Check allocations refer to existing payments and invoices
    final allocationIds = <String>{};
    final activeAllocationsByInvoice = <String, int>{};

    for (final a in allocations) {
      if (!allocationIds.add(a.id)) {
        throw ConflictFailure(
          message: 'Duplicate allocation ID found in backup: ${a.id}',
          code: 'DUPLICATE_ALLOCATION_ID',
        );
      }
      if (!paymentIds.contains(a.paymentId)) {
        throw CorruptBackupFailure(
          message: 'Allocation ${a.id} references non-existent payment ${a.paymentId}',
          code: 'ORPHAN_ALLOCATION_PAYMENT',
        );
      }
      if (!invoiceIds.contains(a.invoiceId)) {
        throw CorruptBackupFailure(
          message: 'Allocation ${a.id} references non-existent invoice ${a.invoiceId}',
          code: 'ORPHAN_ALLOCATION_INVOICE',
        );
      }

      // Check if payment is active (not voided)
      final p = payments.firstWhere((p) => p.id == a.paymentId);
      if (p.status == PaymentStatus.recorded) {
        activeAllocationsByInvoice[a.invoiceId] =
            (activeAllocationsByInvoice[a.invoiceId] ?? 0) + a.amount.paise;
      }
    }

    // 6. Check that active allocated amount does not exceed invoice grand total
    for (final entry in activeAllocationsByInvoice.entries) {
      final inv = invoices.firstWhere((i) => i.id == entry.key);
      if (entry.value > inv.grandTotal.paise) {
        throw CorruptBackupFailure(
          message: 'Invoice ${inv.invoiceNumber ?? inv.id} has allocated amount (${entry.value}) exceeding grand total (${inv.grandTotal.paise})',
          code: 'ALLOCATION_EXCEEDS_TOTAL',
        );
      }
    }
  }

  // --- Entity JSON Mappings ---

  static Map<String, dynamic> _profileToJson(BusinessProfile p) => {
        'id': p.id,
        'businessName': p.businessName,
        'phone': p.phone,
        'email': p.email,
        'addressLine1': p.addressLine1,
        'addressLine2': p.addressLine2,
        'city': p.city,
        'stateRegion': p.stateRegion,
        'postalCode': p.postalCode,
        'countryCode': p.countryCode,
        'currencyCode': p.currencyCode,
        'invoicePrefix': p.invoicePrefix,
        'defaultTerms': p.defaultTerms,
        'gstin': p.gstin,
        'signatureImage': p.signatureImage,
        'logoRelativePath': p.logoRelativePath,
        'createdAt': p.createdAt,
        'updatedAt': p.updatedAt,
      };

  static BusinessProfile _profileFromJson(Map<String, dynamic> j) => BusinessProfile(
        id: j['id'] as String,
        businessName: j['businessName'] as String,
        phone: j['phone'] as String?,
        email: j['email'] as String?,
        addressLine1: j['addressLine1'] as String?,
        addressLine2: j['addressLine2'] as String?,
        city: j['city'] as String?,
        stateRegion: j['stateRegion'] as String?,
        postalCode: j['postalCode'] as String?,
        countryCode: j['countryCode'] as String? ?? 'IN',
        currencyCode: j['currencyCode'] as String? ?? 'INR',
        invoicePrefix: j['invoicePrefix'] as String? ?? 'INV',
        defaultTerms: j['defaultTerms'] as String?,
        gstin: j['gstin'] as String?,
        signatureImage: j['signatureImage'] as String?,
        logoRelativePath: j['logoRelativePath'] as String?,
        createdAt: (j['createdAt'] as num).toInt(),
        updatedAt: (j['updatedAt'] as num).toInt(),
      );

  static Map<String, dynamic> _sequenceToJson(InvoiceSequence s) => {
        'businessId': s.businessId,
        'nextValue': s.nextValue,
        'updatedAt': s.updatedAt,
      };

  static InvoiceSequence _sequenceFromJson(Map<String, dynamic> j) => InvoiceSequence(
        businessId: j['businessId'] as String,
        nextValue: (j['nextValue'] as num).toInt(),
        updatedAt: (j['updatedAt'] as num).toInt(),
      );

  static Map<String, dynamic> _customerToJson(Customer c) => {
        'id': c.id,
        'businessId': c.businessId,
        'displayName': c.displayName,
        'phone': c.phone,
        'email': c.email,
        'addressLine1': c.addressLine1,
        'addressLine2': c.addressLine2,
        'city': c.city,
        'stateRegion': c.stateRegion,
        'postalCode': c.postalCode,
        'countryCode': c.countryCode,
        'notes': c.notes,
        'isArchived': c.isArchived,
        'createdAt': c.createdAt,
        'updatedAt': c.updatedAt,
      };

  static Customer _customerFromJson(Map<String, dynamic> j) => Customer(
        id: j['id'] as String,
        businessId: j['businessId'] as String,
        displayName: j['displayName'] as String,
        phone: j['phone'] as String?,
        email: j['email'] as String?,
        addressLine1: j['addressLine1'] as String?,
        addressLine2: j['addressLine2'] as String?,
        city: j['city'] as String?,
        stateRegion: j['stateRegion'] as String?,
        postalCode: j['postalCode'] as String?,
        countryCode: j['countryCode'] as String?,
        notes: j['notes'] as String?,
        isArchived: j['isArchived'] as bool? ?? false,
        createdAt: (j['createdAt'] as num).toInt(),
        updatedAt: (j['updatedAt'] as num).toInt(),
      );

  static Map<String, dynamic> _serviceToJson(ProductService s) => {
        'id': s.id,
        'businessId': s.businessId,
        'name': s.name,
        'description': s.description,
        'unitLabel': s.unitLabel,
        'defaultUnitPricePaise': s.defaultUnitPrice.paise,
        'kind': s.kind,
        'isArchived': s.isArchived,
        'createdAt': s.createdAt,
        'updatedAt': s.updatedAt,
      };

  static ProductService _serviceFromJson(Map<String, dynamic> j) => ProductService(
        id: j['id'] as String,
        businessId: j['businessId'] as String,
        name: j['name'] as String,
        description: j['description'] as String?,
        unitLabel: j['unitLabel'] as String? ?? 'service',
        defaultUnitPrice: Money.fromPaise((j['defaultUnitPricePaise'] as num).toInt()),
        kind: j['kind'] as String? ?? 'service',
        isArchived: j['isArchived'] as bool? ?? false,
        createdAt: (j['createdAt'] as num).toInt(),
        updatedAt: (j['updatedAt'] as num).toInt(),
      );

  static Map<String, dynamic> _invoiceToJson(Invoice inv) => {
        'id': inv.id,
        'businessId': inv.businessId,
        'customerId': inv.customerId,
        'correctsInvoiceId': inv.correctsInvoiceId,
        'invoiceNumber': inv.invoiceNumber,
        'sequenceNumber': inv.sequenceNumber,
        'status': inv.status.name,
        'invoiceDate': inv.invoiceDate.toIsoDate(),
        'dueDate': inv.dueDate?.toIsoDate(),
        'currencyCode': inv.currencyCode,
        'sellerNameSnapshot': inv.sellerNameSnapshot,
        'sellerPhoneSnapshot': inv.sellerPhoneSnapshot,
        'sellerEmailSnapshot': inv.sellerEmailSnapshot,
        'sellerGstinSnapshot': inv.sellerGstinSnapshot,
        'customerGstinSnapshot': inv.customerGstinSnapshot,
        'signatureImageSnapshot': inv.signatureImageSnapshot,
        'sellerAddressSnapshot': inv.sellerAddressSnapshot,
        'customerNameSnapshot': inv.customerNameSnapshot,
        'customerPhoneSnapshot': inv.customerPhoneSnapshot,
        'customerEmailSnapshot': inv.customerEmailSnapshot,
        'customerAddressSnapshot': inv.customerAddressSnapshot,
        'termsSnapshot': inv.termsSnapshot,
        'subtotalPaise': inv.subtotal.paise,
        'itemDiscountTotalPaise': inv.itemDiscountTotal.paise,
        'invoiceDiscountInput': _discountToJson(inv.invoiceDiscountInput),
        'invoiceDiscountPaise': inv.invoiceDiscount.paise,
        'chargesTotalPaise': inv.chargesTotal.paise,
        'taxTotalPaise': inv.taxTotal.paise,
        'roundingAdjustmentPaise': inv.roundingAdjustment.paise,
        'grandTotalPaise': inv.grandTotal.paise,
        'amountPaidPaise': inv.amountPaid.paise,
        'taxMode': inv.taxMode,
        'placeOfSupplyCode': inv.placeOfSupplyCode,
        'cancelledAt': inv.cancelledAt,
        'cancellationReason': inv.cancellationReason,
        'issuedAt': inv.issuedAt,
        'createdAt': inv.createdAt,
        'updatedAt': inv.updatedAt,
        'items': inv.items.map(_itemToJson).toList(),
        'charges': inv.charges.map(_chargeToJson).toList(),
      };

  static Invoice _invoiceFromJson(Map<String, dynamic> j) {
    final rawItems = j['items'] as List<dynamic>? ?? [];
    final items = rawItems.map((i) => _itemFromJson(i as Map<String, dynamic>)).toList();

    final rawCharges = j['charges'] as List<dynamic>? ?? [];
    final charges = rawCharges.map((c) => _chargeFromJson(c as Map<String, dynamic>)).toList();

    return Invoice(
      id: j['id'] as String,
      businessId: j['businessId'] as String,
      customerId: j['customerId'] as String?,
      correctsInvoiceId: j['correctsInvoiceId'] as String?,
      invoiceNumber: j['invoiceNumber'] as String?,
      sequenceNumber: (j['sequenceNumber'] as num?)?.toInt(),
      status: InvoiceStatus.values.byName(j['status'] as String),
      invoiceDate: AppDate.parse(j['invoiceDate'] as String),
      dueDate: j['dueDate'] != null ? AppDate.parse(j['dueDate'] as String) : null,
      currencyCode: j['currencyCode'] as String? ?? 'INR',
      sellerNameSnapshot: j['sellerNameSnapshot'] as String? ?? '',
      sellerPhoneSnapshot: j['sellerPhoneSnapshot'] as String?,
      sellerEmailSnapshot: j['sellerEmailSnapshot'] as String?,
      sellerGstinSnapshot: j['sellerGstinSnapshot'] as String?,
      customerGstinSnapshot: j['customerGstinSnapshot'] as String?,
      signatureImageSnapshot: j['signatureImageSnapshot'] as String?,
      sellerAddressSnapshot: j['sellerAddressSnapshot'] as String?,
      customerNameSnapshot: j['customerNameSnapshot'] as String? ?? '',
      customerPhoneSnapshot: j['customerPhoneSnapshot'] as String?,
      customerEmailSnapshot: j['customerEmailSnapshot'] as String?,
      customerAddressSnapshot: j['customerAddressSnapshot'] as String?,
      termsSnapshot: j['termsSnapshot'] as String?,
      subtotal: Money.fromPaise((j['subtotalPaise'] as num? ?? 0).toInt()),
      itemDiscountTotal: Money.fromPaise((j['itemDiscountTotalPaise'] as num? ?? 0).toInt()),
      invoiceDiscountInput: _discountFromJson(j['invoiceDiscountInput'] as Map<String, dynamic>?),
      invoiceDiscount: Money.fromPaise((j['invoiceDiscountPaise'] as num? ?? 0).toInt()),
      chargesTotal: Money.fromPaise((j['chargesTotalPaise'] as num? ?? 0).toInt()),
      taxTotal: Money.fromPaise((j['taxTotalPaise'] as num? ?? 0).toInt()),
      roundingAdjustment: Money.fromPaise((j['roundingAdjustmentPaise'] as num? ?? 0).toInt()),
      grandTotal: Money.fromPaise((j['grandTotalPaise'] as num).toInt()),
      amountPaid: Money.fromPaise((j['amountPaidPaise'] as num? ?? 0).toInt()),
      taxMode: j['taxMode'] as String? ?? 'none',
      placeOfSupplyCode: j['placeOfSupplyCode'] as String?,
      cancelledAt: (j['cancelledAt'] as num?)?.toInt(),
      cancellationReason: j['cancellationReason'] as String?,
      issuedAt: (j['issuedAt'] as num?)?.toInt(),
      createdAt: (j['createdAt'] as num).toInt(),
      updatedAt: (j['updatedAt'] as num).toInt(),
      items: items,
      charges: charges,
    );
  }

  static Map<String, dynamic> _discountToJson(Discount d) {
    return switch (d.type) {
      DiscountType.percent => {'type': 'percent', 'rateBps': d.rateBps},
      DiscountType.fixed => {'type': 'fixed', 'amountPaise': d.fixedAmount?.paise},
      DiscountType.none => {'type': 'none'},
    };
  }

  static Discount _discountFromJson(Map<String, dynamic>? j) {
    if (j == null) return const Discount.none();
    final type = j['type'] as String?;
    if (type == 'percent' || type == 'percentage') {
      return Discount.percent(((j['rateBps'] ?? j['basisPoints']) as num).toInt());
    } else if (type == 'fixed') {
      return Discount.fixed(Money.fromPaise((j['amountPaise'] as num).toInt()));
    }
    return const Discount.none();
  }

  static Map<String, dynamic> _itemToJson(InvoiceItem item) => {
        'id': item.id,
        'invoiceId': item.invoiceId,
        'productServiceId': item.productServiceId,
        'lineOrder': item.lineOrder,
        'nameSnapshot': item.nameSnapshot,
        'descriptionSnapshot': item.descriptionSnapshot,
        'unitLabelSnapshot': item.unitLabelSnapshot,
        'quantityMilli': item.quantity.milliUnits,
        'unitPricePaise': item.unitPrice.paise,
        'grossAmountPaise': item.grossAmount.paise,
        'discount': _discountToJson(item.discount),
        'discountAmountPaise': item.discountAmount.paise,
        'netBeforeInvoiceDiscountPaise': item.netBeforeInvoiceDiscount.paise,
        'invoiceDiscountSharePaise': item.invoiceDiscountShare.paise,
        'taxableAmountPaise': item.taxableAmount.paise,
        'gstRateBps': item.gstRateBps,
        'hsnSac': item.hsnSac,
        'taxAmountPaise': item.taxAmount.paise,
        'lineTotalPaise': item.lineTotal.paise,
        'createdAt': item.createdAt,
        'updatedAt': item.updatedAt,
      };

  static InvoiceItem _itemFromJson(Map<String, dynamic> j) => InvoiceItem(
        id: j['id'] as String,
        invoiceId: j['invoiceId'] as String,
        productServiceId: j['productServiceId'] as String? ?? j['serviceIdSnapshot'] as String?,
        lineOrder: (j['lineOrder'] as num).toInt(),
        nameSnapshot: j['nameSnapshot'] as String,
        descriptionSnapshot: j['descriptionSnapshot'] as String?,
        unitLabelSnapshot: j['unitLabelSnapshot'] as String? ?? j['unitSnapshot'] as String? ?? 'service',
        quantity: Quantity.fromMilli(((j['quantityMilli'] ?? j['quantityThousandths']) as num).toInt()),
        unitPrice: Money.fromPaise((j['unitPricePaise'] as num).toInt()),
        grossAmount: Money.fromPaise((j['grossAmountPaise'] as num).toInt()),
        discount: _discountFromJson(j['discount'] as Map<String, dynamic>?),
        discountAmount: Money.fromPaise((j['discountAmountPaise'] as num? ?? 0).toInt()),
        netBeforeInvoiceDiscount: Money.fromPaise((j['netBeforeInvoiceDiscountPaise'] as num).toInt()),
        invoiceDiscountShare: Money.fromPaise(((j['invoiceDiscountSharePaise'] ?? j['allocatedInvoiceDiscountPaise']) as num? ?? 0).toInt()),
        taxableAmount: Money.fromPaise((j['taxableAmountPaise'] as num).toInt()),
        gstRateBps: (j['gstRateBps'] as num?)?.toInt() ?? 0,
        hsnSac: j['hsnSac'] as String?,
        taxAmount: Money.fromPaise((j['taxAmountPaise'] as num? ?? 0).toInt()),
        lineTotal: Money.fromPaise((j['lineTotalPaise'] as num).toInt()),
        createdAt: (j['createdAt'] as num).toInt(),
        updatedAt: (j['updatedAt'] as num).toInt(),
      );

  static Map<String, dynamic> _chargeToJson(AdditionalCharge c) => {
        'id': c.id,
        'label': c.label,
        'amountPaise': c.amount.paise,
      };

  static AdditionalCharge _chargeFromJson(Map<String, dynamic> j) => AdditionalCharge(
        id: j['id'] as String,
        label: j['label'] as String,
        amount: Money.fromPaise((j['amountPaise'] as num).toInt()),
      );

  static Map<String, dynamic> _paymentToJson(Payment p) => {
        'id': p.id,
        'businessId': p.businessId,
        'customerId': p.customerId,
        'paymentDate': p.paymentDate.toIsoDate(),
        'amountPaise': p.amount.paise,
        'currencyCode': p.currencyCode,
        'method': p.method.name,
        'reference': p.reference,
        'note': p.note,
        'status': p.status.name,
        'voidedAt': p.voidedAt,
        'voidReason': p.voidReason,
        'idempotencyKey': p.idempotencyKey,
        'createdAt': p.createdAt,
        'updatedAt': p.updatedAt,
      };

  static Payment _paymentFromJson(Map<String, dynamic> j) => Payment(
        id: j['id'] as String,
        businessId: j['businessId'] as String,
        customerId: j['customerId'] as String?,
        paymentDate: AppDate.parse(j['paymentDate'] as String),
        amount: Money.fromPaise((j['amountPaise'] as num).toInt()),
        currencyCode: j['currencyCode'] as String? ?? 'INR',
        method: PaymentMethod.values.byName(j['method'] as String),
        reference: j['reference'] as String?,
        note: j['note'] as String?,
        status: PaymentStatus.values.byName(j['status'] as String),
        voidedAt: (j['voidedAt'] as num?)?.toInt(),
        voidReason: j['voidReason'] as String?,
        idempotencyKey: j['idempotencyKey'] as String,
        createdAt: (j['createdAt'] as num).toInt(),
        updatedAt: (j['updatedAt'] as num).toInt(),
      );

  static Map<String, dynamic> _allocationToJson(PaymentAllocation a) => {
        'id': a.id,
        'paymentId': a.paymentId,
        'invoiceId': a.invoiceId,
        'amountPaise': a.amount.paise,
        'createdAt': a.createdAt,
      };

  static PaymentAllocation _allocationFromJson(Map<String, dynamic> j) => PaymentAllocation(
        id: j['id'] as String,
        paymentId: j['paymentId'] as String,
        invoiceId: j['invoiceId'] as String,
        amount: Money.fromPaise((j['amountPaise'] as num).toInt()),
        createdAt: (j['createdAt'] as num).toInt(),
      );
}
