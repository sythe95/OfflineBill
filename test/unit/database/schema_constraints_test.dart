import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:offline_bill/database/app_database.dart';

void main() {
  late AppDatabase db;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
  });

  tearDown(() async {
    await db.close();
  });

  group('Schema Constraints and Foreign Keys', () {
    test('enforces PRAGMA foreign_keys = ON', () async {
      // Inserting an invoice sequence referencing non-existent business profile must fail
      expect(
        () => db.into(db.invoiceSequencesTable).insert(
              const InvoiceSequencesTableCompanion(
                businessId: Value('non-existent-business-id'),
                nextValue: Value(1),
                updatedAt: Value(1700000000000),
              ),
            ),
        throwsA(isA<SqliteException>()),
      );
    });

    test('enforces foreign key ON DELETE RESTRICT on invoice_sequences', () async {
      const businessId = 'biz-restrict-test';
      final now = DateTime.now().toUtc().millisecondsSinceEpoch;

      // Insert business profile
      await db.into(db.businessProfileTable).insert(
            BusinessProfileTableCompanion(
              id: const Value(businessId),
              businessName: const Value('Test Business'),
              createdAt: Value(now),
              updatedAt: Value(now),
            ),
          );

      // Insert sequence referencing business
      await db.into(db.invoiceSequencesTable).insert(
            InvoiceSequencesTableCompanion(
              businessId: const Value(businessId),
              nextValue: const Value(1),
              updatedAt: Value(now),
            ),
          );

      // Deleting business profile must be blocked by RESTRICT constraint
      expect(
        () => (db.delete(db.businessProfileTable)
              ..where((tbl) => tbl.id.equals(businessId)))
            .go(),
        throwsA(isA<SqliteException>()),
      );
    });

    test('enforces foreign key ON DELETE CASCADE on app_settings', () async {
      const businessId = 'biz-cascade-test';
      final now = DateTime.now().toUtc().millisecondsSinceEpoch;

      await db.into(db.businessProfileTable).insert(
            BusinessProfileTableCompanion(
              id: const Value(businessId),
              businessName: const Value('Cascade Test'),
              createdAt: Value(now),
              updatedAt: Value(now),
            ),
          );

      await db.into(db.appSettingsTable).insert(
            AppSettingsTableCompanion(
              businessId: const Value(businessId),
              settingKey: const Value('theme_mode'),
              valueJson: const Value('"dark"'),
              createdAt: Value(now),
              updatedAt: Value(now),
            ),
          );

      // Deleting business profile must cascade and delete settings
      await (db.delete(db.businessProfileTable)
            ..where((tbl) => tbl.id.equals(businessId)))
          .go();

      final settings = await (db.select(db.appSettingsTable)
            ..where((tbl) => tbl.businessId.equals(businessId)))
          .get();
      expect(settings, isEmpty);
    });

    test('enforces CHECK constraint: invoice_sequences next_value > 0', () async {
      const businessId = 'biz-check-test';
      final now = DateTime.now().toUtc().millisecondsSinceEpoch;

      await db.into(db.businessProfileTable).insert(
            BusinessProfileTableCompanion(
              id: const Value(businessId),
              businessName: const Value('Check Test'),
              createdAt: Value(now),
              updatedAt: Value(now),
            ),
          );

      // next_value = 0 violates CHECK (next_value > 0)
      expect(
        () => db.into(db.invoiceSequencesTable).insert(
              InvoiceSequencesTableCompanion(
                businessId: const Value(businessId),
                nextValue: const Value(0),
                updatedAt: Value(now),
              ),
            ),
        throwsA(isA<SqliteException>()),
      );
    });

    test('enforces CHECK constraint: products_services default_unit_price_paise >= 0', () async {
      const businessId = 'biz-price-check';
      final now = DateTime.now().toUtc().millisecondsSinceEpoch;

      await db.into(db.businessProfileTable).insert(
            BusinessProfileTableCompanion(
              id: const Value(businessId),
              businessName: const Value('Price Check'),
              createdAt: Value(now),
              updatedAt: Value(now),
            ),
          );

      // Negative price violates CHECK (default_unit_price_paise >= 0)
      expect(
        () => db.into(db.productsServicesTable).insert(
              ProductsServicesTableCompanion(
                id: const Value('service-neg'),
                businessId: const Value(businessId),
                name: const Value('Negative Service'),
                defaultUnitPricePaise: const Value(-100),
                createdAt: Value(now),
                updatedAt: Value(now),
              ),
            ),
        throwsA(isA<SqliteException>()),
      );
    });
  });
}
