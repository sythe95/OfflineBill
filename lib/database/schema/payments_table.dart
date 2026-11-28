import 'package:drift/drift.dart';

/// Drift table representation for `payments`.
///
/// Follows DATABASE_SCHEMA.md:
/// - Manually recorded receipts (cash, bank_transfer, upi, other).
/// - Mistaken receipts can be voided with timestamp and reason while retaining audit history.
@DataClassName('PaymentRow')
@TableIndex(name: 'payments_business_idempotency', columns: {#businessId, #idempotencyKey}, unique: true)
@TableIndex(name: 'payments_business_date', columns: {#businessId, #paymentDate})
@TableIndex(name: 'payments_customer_date', columns: {#customerId, #paymentDate})
class PaymentsTable extends Table {
  @override
  String get tableName => 'payments';

  @override
  Set<Column> get primaryKey => {id};

  @override
  List<String> get customConstraints => [
        'CHECK (amount_paise > 0)',
      ];

  TextColumn get id => text()();
  TextColumn get businessId => text().customConstraint(
        'NOT NULL REFERENCES business_profile(id) ON DELETE RESTRICT',
      )();
  TextColumn get customerId => text().nullable().customConstraint(
        'NULL REFERENCES customers(id) ON DELETE SET NULL',
      )();
  TextColumn get paymentDate => text()();
  IntColumn get amountPaise => integer()();
  TextColumn get currencyCode =>
      text().withDefault(const Constant('INR'))();
  TextColumn get method => text()();
  TextColumn get reference => text().nullable()();
  TextColumn get note => text().nullable()();
  TextColumn get status =>
      text().withDefault(const Constant('recorded'))();
  IntColumn get voidedAt => integer().nullable()();
  TextColumn get voidReason => text().nullable()();
  TextColumn get idempotencyKey => text()();
  IntColumn get createdAt => integer()();
  IntColumn get updatedAt => integer()();
}
