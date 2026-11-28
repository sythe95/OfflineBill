import 'package:drift/drift.dart';

/// Drift table representation for `business_profile`.
///
/// Follows DATABASE_SCHEMA.md:
/// - Single active profile for MVP, but carries `id` for future expansion.
/// - Root ownership table for all business data.
@DataClassName('BusinessProfileRow')
class BusinessProfileTable extends Table {
  @override
  String get tableName => 'business_profile';

  @override
  Set<Column> get primaryKey => {id};

  TextColumn get id => text()();
  TextColumn get businessName =>
      text().withDefault(const Constant(''))();
  TextColumn get phone => text().nullable()();
  TextColumn get email => text().nullable()();
  TextColumn get addressLine1 => text().nullable()();
  TextColumn get addressLine2 => text().nullable()();
  TextColumn get city => text().nullable()();
  TextColumn get stateRegion => text().nullable()();
  TextColumn get postalCode => text().nullable()();
  TextColumn get countryCode =>
      text().withDefault(const Constant('IN'))();
  TextColumn get currencyCode =>
      text().withDefault(const Constant('INR'))();
  TextColumn get invoicePrefix =>
      text().withDefault(const Constant('INV'))();
  TextColumn get defaultTerms => text().nullable()();
  TextColumn get logoRelativePath => text().nullable()();
  TextColumn get gstin => text().nullable()();
  TextColumn get signatureImage => text().nullable()();
  IntColumn get createdAt => integer()();
  IntColumn get updatedAt => integer()();
}
