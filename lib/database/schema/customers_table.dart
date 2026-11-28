import 'package:drift/drift.dart';

/// Drift table representation for `customers`.
///
/// Follows DATABASE_SCHEMA.md:
/// - Customer records owned by a business profile.
/// - Soft-archived with `is_archived`.
@DataClassName('CustomerRow')
@TableIndex(name: 'customers_business_archived_name', columns: {#businessId, #isArchived, #displayName})
@TableIndex(name: 'customers_business_phone', columns: {#businessId, #phone})
class CustomersTable extends Table {
  @override
  String get tableName => 'customers';

  @override
  Set<Column> get primaryKey => {id};

  TextColumn get id => text()();
  TextColumn get businessId => text().customConstraint(
        'NOT NULL REFERENCES business_profile(id) ON DELETE RESTRICT',
      )();
  TextColumn get displayName => text()();
  TextColumn get phone => text().nullable()();
  TextColumn get email => text().nullable()();
  TextColumn get addressLine1 => text().nullable()();
  TextColumn get addressLine2 => text().nullable()();
  TextColumn get city => text().nullable()();
  TextColumn get stateRegion => text().nullable()();
  TextColumn get postalCode => text().nullable()();
  TextColumn get countryCode => text().nullable()();
  TextColumn get notes => text().nullable()();
  BoolColumn get isArchived =>
      boolean().withDefault(const Constant(false))();
  IntColumn get createdAt => integer()();
  IntColumn get updatedAt => integer()();
}
