import 'package:drift/drift.dart';

/// Drift table representation for `invoices`.
///
/// Follows DATABASE_SCHEMA.md:
/// - Base status is only `draft`, `issued`, or `cancelled`.
/// - Financial totals are snapshotted in integer paise.
@DataClassName('InvoiceRow')
@TableIndex(name: 'invoices_business_status_date', columns: {#businessId, #status, #invoiceDate})
@TableIndex(name: 'invoices_business_due_date', columns: {#businessId, #dueDate})
@TableIndex(name: 'invoices_business_customer_id', columns: {#businessId, #customerId})
class InvoicesTable extends Table {
  @override
  String get tableName => 'invoices';

  @override
  Set<Column> get primaryKey => {id};

  @override
  List<String> get customConstraints => [
        'CHECK (subtotal_paise >= 0)',
        'CHECK (item_discount_total_paise >= 0)',
        'CHECK (invoice_discount_paise >= 0)',
        'CHECK (charges_total_paise >= 0)',
        'CHECK (tax_total_paise >= 0)',
        'CHECK (grand_total_paise >= 0)',
      ];

  TextColumn get id => text()();
  TextColumn get businessId => text().customConstraint(
        'NOT NULL REFERENCES business_profile(id) ON DELETE RESTRICT',
      )();
  TextColumn get customerId => text().nullable().customConstraint(
        'NULL REFERENCES customers(id) ON DELETE SET NULL',
      )();
  TextColumn get correctsInvoiceId => text().nullable().customConstraint(
        'NULL REFERENCES invoices(id) ON DELETE RESTRICT',
      )();
  TextColumn get invoiceNumber => text().nullable()();
  IntColumn get sequenceNumber => integer().nullable()();
  TextColumn get status =>
      text().withDefault(const Constant('draft'))();
  TextColumn get invoiceDate => text()();
  TextColumn get dueDate => text().nullable()();
  TextColumn get currencyCode =>
      text().withDefault(const Constant('INR'))();
  TextColumn get sellerNameSnapshot =>
      text().withDefault(const Constant(''))();
  TextColumn get sellerPhoneSnapshot => text().nullable()();
  TextColumn get sellerEmailSnapshot => text().nullable()();
  TextColumn get sellerAddressSnapshot => text().nullable()();
  TextColumn get customerNameSnapshot => text()();
  TextColumn get customerPhoneSnapshot => text().nullable()();
  TextColumn get customerEmailSnapshot => text().nullable()();
  TextColumn get customerAddressSnapshot => text().nullable()();
  TextColumn get termsSnapshot => text().nullable()();
  IntColumn get subtotalPaise =>
      integer().withDefault(const Constant(0))();
  IntColumn get itemDiscountTotalPaise =>
      integer().withDefault(const Constant(0))();
  TextColumn get invoiceDiscountType =>
      text().withDefault(const Constant('none'))();
  IntColumn get invoiceDiscountInputPaise => integer().nullable()();
  IntColumn get invoiceDiscountRateBps => integer().nullable()();
  IntColumn get invoiceDiscountPaise =>
      integer().withDefault(const Constant(0))();
  IntColumn get chargesTotalPaise =>
      integer().withDefault(const Constant(0))();
  IntColumn get taxTotalPaise =>
      integer().withDefault(const Constant(0))();
  IntColumn get roundingAdjustmentPaise =>
      integer().withDefault(const Constant(0))();
  IntColumn get grandTotalPaise =>
      integer().withDefault(const Constant(0))();
  TextColumn get taxMode =>
      text().withDefault(const Constant('none'))();
  TextColumn get placeOfSupplyCode => text().nullable()();
  IntColumn get cancelledAt => integer().nullable()();
  TextColumn get cancellationReason => text().nullable()();
  IntColumn get issuedAt => integer().nullable()();
  TextColumn get sellerGstinSnapshot => text().nullable()();
  TextColumn get customerGstinSnapshot => text().nullable()();
  TextColumn get signatureImageSnapshot => text().nullable()();
  IntColumn get createdAt => integer()();
  IntColumn get updatedAt => integer()();
}
