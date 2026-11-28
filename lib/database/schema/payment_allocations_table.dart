import 'package:drift/drift.dart';

/// Drift table representation for `payment_allocations`.
///
/// Follows DATABASE_SCHEMA.md:
/// - Allocates payment receipts to invoices.
/// - Unique composite index on `(payment_id, invoice_id)`.
@DataClassName('PaymentAllocationRow')
@TableIndex(name: 'payment_allocations_payment_invoice', columns: {#paymentId, #invoiceId}, unique: true)
@TableIndex(name: 'payment_allocations_invoice_id', columns: {#invoiceId})
class PaymentAllocationsTable extends Table {
  @override
  String get tableName => 'payment_allocations';

  @override
  Set<Column> get primaryKey => {id};

  @override
  List<String> get customConstraints => [
        'CHECK (amount_paise > 0)',
      ];

  TextColumn get id => text()();
  TextColumn get paymentId => text().customConstraint(
        'NOT NULL REFERENCES payments(id) ON DELETE RESTRICT',
      )();
  TextColumn get invoiceId => text().customConstraint(
        'NOT NULL REFERENCES invoices(id) ON DELETE RESTRICT',
      )();
  IntColumn get amountPaise => integer()();
  IntColumn get createdAt => integer()();
}
