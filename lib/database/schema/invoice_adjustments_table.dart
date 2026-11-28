import 'package:drift/drift.dart';

/// Drift table representation for `invoice_adjustments`.
///
/// Follows DATABASE_SCHEMA.md:
/// - Represents labeled additional charges for an invoice.
@DataClassName('InvoiceAdjustmentRow')
@TableIndex(name: 'invoice_adjustments_invoice_id', columns: {#invoiceId})
class InvoiceAdjustmentsTable extends Table {
  @override
  String get tableName => 'invoice_adjustments';

  @override
  Set<Column> get primaryKey => {id};

  @override
  List<String> get customConstraints => [
        'CHECK (amount_paise >= 0)',
      ];

  TextColumn get id => text()();
  TextColumn get invoiceId => text().customConstraint(
        'NOT NULL REFERENCES invoices(id) ON DELETE CASCADE',
      )();
  TextColumn get kind =>
      text().withDefault(const Constant('additional_charge'))();
  TextColumn get labelSnapshot => text()();
  IntColumn get amountPaise => integer()();
  BoolColumn get taxableFlag =>
      boolean().withDefault(const Constant(false))();
  IntColumn get createdAt => integer()();
}
