import 'package:drift/drift.dart';

/// Drift table representation for `products_services`.
///
/// Follows DATABASE_SCHEMA.md:
/// - Products/Services catalogue records owned by a business profile.
/// - Soft-archived with `is_archived`.
@DataClassName('ProductServiceRow')
@TableIndex(name: 'products_services_business_archived_name', columns: {#businessId, #isArchived, #name})
class ProductsServicesTable extends Table {
  @override
  String get tableName => 'products_services';

  @override
  Set<Column> get primaryKey => {id};

  @override
  List<String> get customConstraints => [
        'CHECK (default_unit_price_paise >= 0)',
      ];

  TextColumn get id => text()();
  TextColumn get businessId => text().customConstraint(
        'NOT NULL REFERENCES business_profile(id) ON DELETE RESTRICT',
      )();
  TextColumn get name => text()();
  TextColumn get description => text().nullable()();
  TextColumn get unitLabel =>
      text().withDefault(const Constant('service'))();
  IntColumn get defaultUnitPricePaise =>
      integer().withDefault(const Constant(0))();
  TextColumn get kind => text().withDefault(const Constant('service'))();
  BoolColumn get isArchived =>
      boolean().withDefault(const Constant(false))();
  IntColumn get createdAt => integer()();
  IntColumn get updatedAt => integer()();
}
