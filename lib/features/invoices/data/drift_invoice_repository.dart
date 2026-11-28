import 'package:drift/drift.dart';
import 'package:offline_bill/core/dates/app_date.dart';
import 'package:offline_bill/core/errors/app_failure.dart';
import 'package:offline_bill/core/money/money.dart';
import 'package:offline_bill/core/quantity/quantity.dart';
import 'package:offline_bill/database/app_database.dart';
import 'package:offline_bill/features/business_profile/domain/business_profile.dart';
import 'package:offline_bill/features/customers/data/drift_customer_repository.dart';
import 'package:offline_bill/features/invoices/domain/additional_charge.dart';
import 'package:offline_bill/features/invoices/domain/gst.dart';
import 'package:offline_bill/features/invoices/domain/discount.dart';
import 'package:offline_bill/features/invoices/domain/invoice.dart';
import 'package:offline_bill/features/invoices/domain/invoice_item.dart';
import 'package:offline_bill/features/invoices/domain/invoice_repository.dart';
import 'package:offline_bill/features/invoices/domain/invoice_status.dart';

/// Drift implementation of [InvoiceRepository].
class DriftInvoiceRepository implements InvoiceRepository {
  const DriftInvoiceRepository(this._db);

  final AppDatabase _db;

  String? _nonBlank(String? value) {
    final trimmed = value?.trim();
    return trimmed == null || trimmed.isEmpty ? null : trimmed;
  }

  @override
  Future<Invoice> saveDraft(Invoice invoice) {
    return _db.transaction(() async {
      // Check existing invoice if present
      final existing = await (_db.select(_db.invoicesTable)
            ..where((tbl) => tbl.id.equals(invoice.id))
            ..limit(1))
          .getSingleOrNull();

      if (existing != null && existing.status != 'draft') {
        throw const ValidationFailure(
          message: 'Cannot edit an issued or cancelled invoice',
          code: 'INVOICE_NOT_EDITABLE',
        );
      }

      final companion = _mapEntityToCompanion(invoice);

      if (existing != null) {
        await (_db.update(_db.invoicesTable)
              ..where((tbl) => tbl.id.equals(invoice.id)))
            .write(companion);
      } else {
        await _db.into(_db.invoicesTable).insert(companion);
      }

      // Replace items
      await (_db.delete(_db.invoiceItemsTable)
            ..where((tbl) => tbl.invoiceId.equals(invoice.id)))
          .go();

      for (final item in invoice.items) {
        await _db
            .into(_db.invoiceItemsTable)
            .insert(_mapItemToCompanion(item, invoice.id));
      }

      // Replace adjustments
      await (_db.delete(_db.invoiceAdjustmentsTable)
            ..where((tbl) => tbl.invoiceId.equals(invoice.id)))
          .go();

      for (final charge in invoice.charges) {
        await _db.into(_db.invoiceAdjustmentsTable).insert(
              InvoiceAdjustmentsTableCompanion(
                id: Value(charge.id),
                invoiceId: Value(invoice.id),
                kind: const Value('additional_charge'),
                labelSnapshot: Value(charge.label),
                amountPaise: Value(charge.amount.paise),
                taxableFlag: const Value(false),
                createdAt: Value(invoice.updatedAt),
              ),
            );
      }

      return invoice;
    });
  }

  @override
  Future<void> deleteDraft(String id) {
    return _db.transaction(() async {
      final existing = await (_db.select(_db.invoicesTable)
            ..where((tbl) => tbl.id.equals(id))
            ..limit(1))
          .getSingleOrNull();

      if (existing == null) return;

      if (existing.status != 'draft') {
        throw const ValidationFailure(
          message: 'Cannot delete an issued or cancelled invoice',
          code: 'CANNOT_DELETE_NON_DRAFT',
        );
      }

      await (_db.delete(_db.invoicesTable)..where((tbl) => tbl.id.equals(id)))
          .go();
    });
  }

  @override
  Future<Invoice> issueInvoice({
    required String draftId,
    required BusinessProfile sellerProfile,
  }) {
    return _db.transaction(() async {
      final now = DateTime.now().toUtc().millisecondsSinceEpoch;

      final existingRow = await (_db.select(_db.invoicesTable)
            ..where((tbl) => tbl.id.equals(draftId))
            ..limit(1))
          .getSingleOrNull();

      if (existingRow == null) {
        throw const ValidationFailure(
          message: 'Draft invoice not found',
          code: 'DRAFT_NOT_FOUND',
        );
      }

      if (existingRow.status != 'draft') {
        throw const ValidationFailure(
          message: 'Invoice has already been issued or cancelled',
          code: 'ALREADY_ISSUED',
        );
      }

      // Fetch line items
      final itemRows = await (_db.select(_db.invoiceItemsTable)
            ..where((tbl) => tbl.invoiceId.equals(draftId))
            ..orderBy([(tbl) => OrderingTerm(expression: tbl.lineOrder)]))
          .get();

      if (itemRows.isEmpty) {
        throw const ValidationFailure(
          message: 'Cannot issue an invoice with no line items',
          code: 'EMPTY_INVOICE_ITEMS',
        );
      }

      if (existingRow.customerNameSnapshot.trim().isEmpty) {
        throw const ValidationFailure(
          message: 'Cannot issue an invoice without a customer name',
          code: 'EMPTY_CUSTOMER_NAME',
        );
      }

      if (existingRow.taxMode != 'none') {
        validateGstInvoice(
          sellerGstin: sellerProfile.gstin,
          customerGstin: existingRow.customerGstinSnapshot,
          placeOfSupply: existingRow.placeOfSupplyCode,
        );
      }

      // Sequence allocation
      final seqQuery = _db.select(_db.invoiceSequencesTable)
        ..where((tbl) => tbl.businessId.equals(sellerProfile.id))
        ..limit(1);
      final seqRow = await seqQuery.getSingleOrNull();

      final int nextVal = seqRow?.nextValue ?? 1;

      // Update sequence counter for future invoices
      if (seqRow != null) {
        await (_db.update(_db.invoiceSequencesTable)
              ..where((tbl) => tbl.businessId.equals(sellerProfile.id)))
            .write(
          InvoiceSequencesTableCompanion(
            nextValue: Value(nextVal + 1),
            updatedAt: Value(now),
          ),
        );
      } else {
        await _db.into(_db.invoiceSequencesTable).insert(
              InvoiceSequencesTableCompanion(
                businessId: Value(sellerProfile.id),
                nextValue: Value(nextVal + 1),
                updatedAt: Value(now),
              ),
            );
      }

      final invoiceNumber =
          '${sellerProfile.invoicePrefix}-${nextVal.toString().padLeft(6, '0')}';

      // Format seller address snapshot
      final addressParts = [
        sellerProfile.addressLine1,
        sellerProfile.addressLine2,
        sellerProfile.city,
        sellerProfile.stateRegion,
        sellerProfile.postalCode,
        sellerProfile.countryCode,
      ].where((e) => e != null && e.trim().isNotEmpty).toList();

      final formattedSellerAddress =
          addressParts.isNotEmpty ? addressParts.join(', ') : null;

      final customerId = existingRow.customerId;
      final customer = customerId == null
          ? null
          : await DriftCustomerRepository(_db).getCustomerById(customerId);
      final linkedCustomer = customer?.businessId == existingRow.businessId ? customer : null;

      // Update invoice to issued status
      await (_db.update(_db.invoicesTable)
            ..where((tbl) => tbl.id.equals(draftId)))
          .write(
        InvoicesTableCompanion(
          invoiceNumber: Value(invoiceNumber),
          sequenceNumber: Value(nextVal),
          status: const Value('issued'),
          sellerNameSnapshot: Value(sellerProfile.businessName),
          sellerPhoneSnapshot: Value(sellerProfile.phone),
          sellerEmailSnapshot: Value(sellerProfile.email),
          sellerAddressSnapshot: Value(formattedSellerAddress),
          sellerGstinSnapshot: Value(
            existingRow.taxMode == 'none' ? null : sellerProfile.gstin?.trim().toUpperCase(),
          ),
          signatureImageSnapshot: Value(sellerProfile.signatureImage),
          customerPhoneSnapshot: Value(
            _nonBlank(existingRow.customerPhoneSnapshot) ?? linkedCustomer?.phone,
          ),
          customerEmailSnapshot: Value(
            _nonBlank(existingRow.customerEmailSnapshot) ?? linkedCustomer?.email,
          ),
          customerAddressSnapshot: Value(
            _nonBlank(existingRow.customerAddressSnapshot) ?? linkedCustomer?.billingAddress,
          ),
          termsSnapshot: Value(sellerProfile.defaultTerms),
          issuedAt: Value(now),
          updatedAt: Value(now),
        ),
      );

      final issued = await getInvoiceById(draftId);
      if (issued == null) {
        throw const ValidationFailure(
          message: 'Failed to retrieve issued invoice',
          code: 'ISSUE_RETRIEVAL_FAILED',
        );
      }
      return issued;
    });
  }

  @override
  Future<void> cancelInvoice({
    required String id,
    required String reason,
  }) {
    return _db.transaction(() async {
      final now = DateTime.now().toUtc().millisecondsSinceEpoch;

      final existing = await (_db.select(_db.invoicesTable)
            ..where((tbl) => tbl.id.equals(id))
            ..limit(1))
          .getSingleOrNull();

      if (existing == null) {
        throw const ValidationFailure(
          message: 'Invoice not found',
          code: 'INVOICE_NOT_FOUND',
        );
      }

      if (existing.status == 'draft') {
        throw const ValidationFailure(
          message: 'Draft invoices should be deleted, not cancelled',
          code: 'CANNOT_CANCEL_DRAFT',
        );
      }

      if (existing.status == 'cancelled') {
        throw const ValidationFailure(
          message: 'Invoice is already cancelled',
          code: 'ALREADY_CANCELLED',
        );
      }

      if (reason.trim().isEmpty) {
        throw const ValidationFailure(
          message: 'Cancellation reason is required',
          code: 'MISSING_CANCELLATION_REASON',
        );
      }

      await (_db.update(_db.invoicesTable)..where((tbl) => tbl.id.equals(id)))
          .write(
        InvoicesTableCompanion(
          status: const Value('cancelled'),
          cancellationReason: Value(reason.trim()),
          cancelledAt: Value(now),
          updatedAt: Value(now),
        ),
      );
    });
  }

  @override
  Future<Invoice?> getInvoiceById(String id) async {
    final row = await (_db.select(_db.invoicesTable)
          ..where((tbl) => tbl.id.equals(id))
          ..limit(1))
        .getSingleOrNull();

    if (row == null) return null;

    final items = await _getItemsForInvoice(id);
    final charges = await _getAdjustmentsForInvoice(id);
    final amountPaid = await _calculateAmountPaid(id);

    return _mapRowToEntity(row, items: items, charges: charges, amountPaid: amountPaid);
  }

  @override
  Stream<Invoice?> watchInvoiceById(String id) {
    final query = _db.select(_db.invoicesTable)
      ..where((tbl) => tbl.id.equals(id))
      ..limit(1);

    return query.watchSingleOrNull().asyncMap((row) async {
      if (row == null) return null;
      final items = await _getItemsForInvoice(id);
      final charges = await _getAdjustmentsForInvoice(id);
      final amountPaid = await _calculateAmountPaid(id);
      return _mapRowToEntity(row, items: items, charges: charges, amountPaid: amountPaid);
    });
  }

  Future<List<Invoice>> _hydrateInvoices(List<InvoiceRow> rows) async {
    final result = <Invoice>[];
    for (final row in rows) {
      final items = await _getItemsForInvoice(row.id);
      final charges = await _getAdjustmentsForInvoice(row.id);
      final amountPaid = await _calculateAmountPaid(row.id);
      result.add(_mapRowToEntity(
        row,
        items: items,
        charges: charges,
        amountPaid: amountPaid,
      ));
    }
    return result;
  }

  @override
  Future<List<Invoice>> getInvoices({
    required String businessId,
    InvoiceStatus? statusFilter,
    String? searchQuery,
  }) async {
    final query = _buildInvoicesQuery(
      businessId: businessId,
      statusFilter: statusFilter,
      searchQuery: searchQuery,
    );
    final rows = await query.get();
    return _hydrateInvoices(rows);
  }

  @override
  Stream<List<Invoice>> watchInvoices({
    required String businessId,
    InvoiceStatus? statusFilter,
    String? searchQuery,
  }) {
    final query = _buildInvoicesQuery(
      businessId: businessId,
      statusFilter: statusFilter,
      searchQuery: searchQuery,
    );

    return query.watch().asyncMap(_hydrateInvoices);
  }

  SimpleSelectStatement<$InvoicesTableTable, InvoiceRow> _buildInvoicesQuery({
    required String businessId,
    InvoiceStatus? statusFilter,
    String? searchQuery,
  }) {
    final query = _db.select(_db.invoicesTable);
    query.where((tbl) {
      Expression<bool> predicate = tbl.businessId.equals(businessId);
      if (statusFilter != null) {
        predicate = predicate & tbl.status.equals(statusFilter.name);
      }
      if (searchQuery != null && searchQuery.trim().isNotEmpty) {
        final term = '%${searchQuery.trim().toLowerCase()}%';
        predicate = predicate &
            (tbl.customerNameSnapshot.lower().like(term) |
                tbl.invoiceNumber.lower().like(term) |
                tbl.sellerNameSnapshot.lower().like(term));
      }
      return predicate;
    });
    query.orderBy([
      (tbl) => OrderingTerm(expression: tbl.invoiceDate, mode: OrderingMode.desc),
      (tbl) => OrderingTerm(expression: tbl.createdAt, mode: OrderingMode.desc),
    ]);
    return query;
  }

  Future<List<InvoiceItem>> _getItemsForInvoice(String invoiceId) async {
    final rows = await (_db.select(_db.invoiceItemsTable)
          ..where((tbl) => tbl.invoiceId.equals(invoiceId))
          ..orderBy([(tbl) => OrderingTerm(expression: tbl.lineOrder)]))
        .get();

    return rows.map((row) {
      return InvoiceItem(
        id: row.id,
        invoiceId: row.invoiceId,
        productServiceId: row.productServiceId,
        lineOrder: row.lineOrder,
        nameSnapshot: row.nameSnapshot,
        descriptionSnapshot: row.descriptionSnapshot,
        unitLabelSnapshot: row.unitLabelSnapshot,
        quantity: Quantity.fromMilli(row.quantityMilli),
        unitPrice: Money.fromPaise(row.unitPricePaise),
        grossAmount: Money.fromPaise(row.grossAmountPaise),
        discount: _discountFromRow(row.discountType, row.discountInputPaise, row.discountRateBps),
        discountAmount: Money.fromPaise(row.discountPaise),
        netBeforeInvoiceDiscount: Money.fromPaise(row.netBeforeInvoiceDiscountPaise),
        invoiceDiscountShare: Money.fromPaise(row.invoiceDiscountSharePaise),
        taxableAmount: Money.fromPaise(row.taxableAmountPaise),
        gstRateBps: row.gstRateBps,
        hsnSac: row.hsnSac,
        taxAmount: Money.fromPaise(row.taxAmountPaise),
        lineTotal: Money.fromPaise(row.lineTotalPaise),
        createdAt: row.createdAt,
        updatedAt: row.updatedAt,
      );
    }).toList();
  }

  Future<List<AdditionalCharge>> _getAdjustmentsForInvoice(String invoiceId) async {
    final rows = await (_db.select(_db.invoiceAdjustmentsTable)
          ..where((tbl) => tbl.invoiceId.equals(invoiceId)))
        .get();

    return rows.map((row) {
      return AdditionalCharge(
        id: row.id,
        label: row.labelSnapshot,
        amount: Money.fromPaise(row.amountPaise),
      );
    }).toList();
  }

  Future<Money> _calculateAmountPaid(String invoiceId) async {
    final query = _db.select(_db.paymentAllocationsTable).join([
      innerJoin(
        _db.paymentsTable,
        _db.paymentsTable.id.equalsExp(_db.paymentAllocationsTable.paymentId),
      ),
    ])
      ..where(
        _db.paymentAllocationsTable.invoiceId.equals(invoiceId) &
            _db.paymentsTable.voidedAt.isNull(),
      );

    final rows = await query.get();
    var sum = 0;
    for (final row in rows) {
      sum += row.readTable(_db.paymentAllocationsTable).amountPaise;
    }
    return Money.fromPaise(sum);
  }

  InvoicesTableCompanion _mapEntityToCompanion(Invoice invoice) {
    final (typeStr, inputPaise, rateBps) = _discountToRow(invoice.invoiceDiscountInput);

    return InvoicesTableCompanion(
      id: Value(invoice.id),
      businessId: Value(invoice.businessId),
      customerId: Value(invoice.customerId),
      correctsInvoiceId: Value(invoice.correctsInvoiceId),
      invoiceNumber: Value(invoice.invoiceNumber),
      sequenceNumber: Value(invoice.sequenceNumber),
      status: Value(invoice.status.name),
      invoiceDate: Value(invoice.invoiceDate.toIsoDate()),
      dueDate: Value(invoice.dueDate?.toIsoDate()),
      currencyCode: Value(invoice.currencyCode),
      sellerNameSnapshot: Value(invoice.sellerNameSnapshot),
      sellerPhoneSnapshot: Value(invoice.sellerPhoneSnapshot),
      sellerEmailSnapshot: Value(invoice.sellerEmailSnapshot),
      sellerGstinSnapshot: Value(invoice.sellerGstinSnapshot),
      customerGstinSnapshot: Value(invoice.customerGstinSnapshot),
      signatureImageSnapshot: Value(invoice.signatureImageSnapshot),
      sellerAddressSnapshot: Value(invoice.sellerAddressSnapshot),
      customerNameSnapshot: Value(invoice.customerNameSnapshot),
      customerPhoneSnapshot: Value(invoice.customerPhoneSnapshot),
      customerEmailSnapshot: Value(invoice.customerEmailSnapshot),
      customerAddressSnapshot: Value(invoice.customerAddressSnapshot),
      termsSnapshot: Value(invoice.termsSnapshot),
      subtotalPaise: Value(invoice.subtotal.paise),
      itemDiscountTotalPaise: Value(invoice.itemDiscountTotal.paise),
      invoiceDiscountType: Value(typeStr),
      invoiceDiscountInputPaise: Value(inputPaise),
      invoiceDiscountRateBps: Value(rateBps),
      invoiceDiscountPaise: Value(invoice.invoiceDiscount.paise),
      chargesTotalPaise: Value(invoice.chargesTotal.paise),
      taxTotalPaise: Value(invoice.taxTotal.paise),
      roundingAdjustmentPaise: Value(invoice.roundingAdjustment.paise),
      grandTotalPaise: Value(invoice.grandTotal.paise),
      taxMode: Value(invoice.taxMode),
      placeOfSupplyCode: Value(invoice.placeOfSupplyCode),
      cancelledAt: Value(invoice.cancelledAt),
      cancellationReason: Value(invoice.cancellationReason),
      issuedAt: Value(invoice.issuedAt),
      createdAt: Value(invoice.createdAt),
      updatedAt: Value(invoice.updatedAt),
    );
  }

  InvoiceItemsTableCompanion _mapItemToCompanion(InvoiceItem item, String invoiceId) {
    final (typeStr, inputPaise, rateBps) = _discountToRow(item.discount);

    return InvoiceItemsTableCompanion(
      id: Value(item.id),
      invoiceId: Value(invoiceId),
      productServiceId: Value(item.productServiceId),
      lineOrder: Value(item.lineOrder),
      nameSnapshot: Value(item.nameSnapshot),
      descriptionSnapshot: Value(item.descriptionSnapshot),
      unitLabelSnapshot: Value(item.unitLabelSnapshot),
      quantityMilli: Value(item.quantity.milliUnits),
      unitPricePaise: Value(item.unitPrice.paise),
      grossAmountPaise: Value(item.grossAmount.paise),
      discountType: Value(typeStr),
      discountInputPaise: Value(inputPaise),
      discountRateBps: Value(rateBps),
      discountPaise: Value(item.discountAmount.paise),
      netBeforeInvoiceDiscountPaise: Value(item.netBeforeInvoiceDiscount.paise),
      invoiceDiscountSharePaise: Value(item.invoiceDiscountShare.paise),
      taxableAmountPaise: Value(item.taxableAmount.paise),
      gstRateBps: Value(item.gstRateBps),
      hsnSac: Value(item.hsnSac),
      taxAmountPaise: Value(item.taxAmount.paise),
      lineTotalPaise: Value(item.lineTotal.paise),
      createdAt: Value(item.createdAt),
      updatedAt: Value(item.updatedAt),
    );
  }

  static (String, int?, int?) _discountToRow(Discount discount) {
    return switch (discount.type) {
      DiscountType.fixed => ('fixed', discount.fixedAmount?.paise, null),
      DiscountType.percent => ('percent', null, discount.rateBps),
      DiscountType.none => ('none', null, null),
    };
  }

  static Discount _discountFromRow(String type, int? inputPaise, int? rateBps) {
    switch (type) {
      case 'fixed':
        return Discount.fixed(Money.fromPaise(inputPaise ?? 0));
      case 'percent':
        return Discount.percent(rateBps ?? 0);
      default:
        return const Discount.none();
    }
  }

  static Invoice _mapRowToEntity(
    InvoiceRow row, {
    required List<InvoiceItem> items,
    required List<AdditionalCharge> charges,
    required Money amountPaid,
  }) {
    final status = switch (row.status) {
      'issued' => InvoiceStatus.issued,
      'cancelled' => InvoiceStatus.cancelled,
      _ => InvoiceStatus.draft,
    };

    return Invoice(
      id: row.id,
      businessId: row.businessId,
      customerId: row.customerId,
      correctsInvoiceId: row.correctsInvoiceId,
      invoiceNumber: row.invoiceNumber,
      sequenceNumber: row.sequenceNumber,
      status: status,
      invoiceDate: AppDate.parseIso(row.invoiceDate),
      dueDate: row.dueDate != null ? AppDate.parseIso(row.dueDate!) : null,
      currencyCode: row.currencyCode,
      sellerNameSnapshot: row.sellerNameSnapshot,
      sellerPhoneSnapshot: row.sellerPhoneSnapshot,
      sellerEmailSnapshot: row.sellerEmailSnapshot,
      sellerGstinSnapshot: row.sellerGstinSnapshot,
      customerGstinSnapshot: row.customerGstinSnapshot,
      signatureImageSnapshot: row.signatureImageSnapshot,
      sellerAddressSnapshot: row.sellerAddressSnapshot,
      customerNameSnapshot: row.customerNameSnapshot,
      customerPhoneSnapshot: row.customerPhoneSnapshot,
      customerEmailSnapshot: row.customerEmailSnapshot,
      customerAddressSnapshot: row.customerAddressSnapshot,
      termsSnapshot: row.termsSnapshot,
      items: items,
      charges: charges,
      subtotal: Money.fromPaise(row.subtotalPaise),
      itemDiscountTotal: Money.fromPaise(row.itemDiscountTotalPaise),
      invoiceDiscountInput: _discountFromRow(
        row.invoiceDiscountType,
        row.invoiceDiscountInputPaise,
        row.invoiceDiscountRateBps,
      ),
      invoiceDiscount: Money.fromPaise(row.invoiceDiscountPaise),
      chargesTotal: Money.fromPaise(row.chargesTotalPaise),
      taxTotal: Money.fromPaise(row.taxTotalPaise),
      roundingAdjustment: Money.fromPaise(row.roundingAdjustmentPaise),
      grandTotal: Money.fromPaise(row.grandTotalPaise),
      amountPaid: amountPaid,
      taxMode: row.taxMode,
      placeOfSupplyCode: row.placeOfSupplyCode,
      cancelledAt: row.cancelledAt,
      cancellationReason: row.cancellationReason,
      issuedAt: row.issuedAt,
      createdAt: row.createdAt,
      updatedAt: row.updatedAt,
    );
  }
}
