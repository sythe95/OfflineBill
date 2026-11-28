import 'package:drift/drift.dart';

/// Drift table representation for `invoice_items`.
///
/// Follows DATABASE_SCHEMA.md:
/// - Immutable line snapshots for issued invoices, mutable for drafts.
/// - Integer milli-quantities and integer paise.
@DataClassName('InvoiceItemRow')
@TableIndex(name: 'invoice_items_invoice_order', columns: {#invoiceId, #lineOrder}, unique: true)
@TableIndex(name: 'invoice_items_product_service', columns: {#productServiceId})
class InvoiceItemsTable extends Table {
  @override
  String get tableName => 'invoice_items';

  @override
  Set<Column> get primaryKey => {id};

  @override
  List<String> get customConstraints => [
        'CHECK (line_order >= 0)',
        'CHECK (quantity_milli > 0)',
        'CHECK (unit_price_paise >= 0)',
        'CHECK (gross_amount_paise >= 0)',
        'CHECK (discount_paise >= 0)',
        'CHECK (net_before_invoice_discount_paise >= 0)',
        'CHECK (invoice_discount_share_paise >= 0)',
        'CHECK (taxable_amount_paise >= 0)',
        'CHECK (tax_amount_paise >= 0)',
        'CHECK (line_total_paise >= 0)',
      ];

  TextColumn get id => text()();
  TextColumn get invoiceId => text().customConstraint(
        'NOT NULL REFERENCES invoices(id) ON DELETE CASCADE',
      )();
  TextColumn get productServiceId => text().nullable().customConstraint(
        'NULL REFERENCES products_services(id) ON DELETE SET NULL',
      )();
  IntColumn get lineOrder => integer()();
  TextColumn get nameSnapshot => text()();
  TextColumn get descriptionSnapshot => text().nullable()();
  TextColumn get unitLabelSnapshot =>
      text().withDefault(const Constant('service'))();
  IntColumn get quantityMilli => integer()();
  IntColumn get unitPricePaise => integer()();
  IntColumn get grossAmountPaise =>
      integer().withDefault(const Constant(0))();
  TextColumn get discountType =>
      text().withDefault(const Constant('none'))();
  IntColumn get discountInputPaise => integer().nullable()();
  IntColumn get discountRateBps => integer().nullable()();
  IntColumn get discountPaise =>
      integer().withDefault(const Constant(0))();
  IntColumn get netBeforeInvoiceDiscountPaise =>
      integer().withDefault(const Constant(0))();
  IntColumn get invoiceDiscountSharePaise =>
      integer().withDefault(const Constant(0))();
  IntColumn get taxableAmountPaise =>
      integer().withDefault(const Constant(0))();
  TextColumn get hsnSac => text().nullable()();
  IntColumn get gstRateBps => integer().withDefault(const Constant(0))();
  IntColumn get taxAmountPaise =>
      integer().withDefault(const Constant(0))();
  IntColumn get lineTotalPaise =>
      integer().withDefault(const Constant(0))();
  IntColumn get createdAt => integer()();
  IntColumn get updatedAt => integer()();
}
