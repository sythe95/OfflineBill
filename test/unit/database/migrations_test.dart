import 'dart:io';
import 'package:drift/drift.dart' hide isNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:offline_bill/database/app_database.dart';
import 'package:path/path.dart' as p;

void main() {
  late AppDatabase db;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
  });

  tearDown(() async {
    await db.close();
  });

  group('Drift Database Migrations and Schema Version 2', () {
    test('starts with schemaVersion 2', () {
      expect(db.schemaVersion, 2);
    });

    test('upgrades a version 1 database and preserves existing records', () async {
      final directory = await Directory.systemTemp.createTemp('offline_bill_v1_');
      addTearDown(() => directory.delete(recursive: true));
      final file = File(p.join(directory.path, 'fixture.sqlite'));
      final legacy = AppDatabase(NativeDatabase(file));
      const v2Columns = {
        'business_profile': ['gstin', 'signature_image'],
        'invoices': ['seller_gstin_snapshot', 'customer_gstin_snapshot', 'signature_image_snapshot'],
        'invoice_items': ['hsn_sac', 'gst_rate_bps'],
      };
      try {
        for (final entry in v2Columns.entries) {
          for (final column in entry.value) {
            await legacy.customStatement('ALTER TABLE ${entry.key} DROP COLUMN $column');
          }
        }
        await legacy.customStatement(
          "INSERT INTO business_profile (id, business_name, created_at, updated_at) VALUES ('v1', 'Existing Shop', 1, 1)",
        );
        await legacy.customStatement('PRAGMA user_version = 1');
      } finally {
        await legacy.close();
      }

      final upgraded = AppDatabase(NativeDatabase(file));
      addTearDown(upgraded.close);
      final profile = await upgraded.select(upgraded.businessProfileTable).getSingle();
      expect(profile.businessName, 'Existing Shop');
      expect(profile.gstin, isNull);
      expect(profile.signatureImage, isNull);
      for (final entry in v2Columns.entries) {
        final columns = await upgraded.customSelect('PRAGMA table_info(${entry.key})').get();
        expect(columns.map((row) => row.read<String>('name')), containsAll(entry.value));
      }
    });

    test('creates all required tables on fresh database', () async {
      final tablesQuery = await db.customSelect(
        "SELECT name FROM sqlite_master WHERE type='table' AND name NOT LIKE 'sqlite_%';",
      ).get();

      final createdTables = tablesQuery.map((row) => row.read<String>('name')).toSet();

      final expectedTables = {
        'business_profile',
        'invoice_sequences',
        'customers',
        'products_services',
        'invoices',
        'invoice_items',
        'invoice_adjustments',
        'payments',
        'payment_allocations',
        'app_settings',
      };

      for (final table in expectedTables) {
        expect(createdTables.contains(table), isTrue, reason: 'Table $table must exist');
      }
    });

    test('passes PRAGMA integrity_check and enables PRAGMA foreign_keys', () async {
      final fkRow = await db.customSelect('PRAGMA foreign_keys;').getSingle();
      expect(fkRow.data.values.first, equals(1));

      final integrityRow = await db.customSelect('PRAGMA integrity_check;').getSingle();
      expect(integrityRow.data.values.first, equals('ok'));
    });

    test('disk-persisted schema fixture survives close and reopen cleanly', () async {
      final tempDir = await Directory.systemTemp.createTemp('offline_bill_mig_test_');
      final dbFile = File(p.join(tempDir.path, 'fixture_v1.sqlite'));
      final now = DateTime.now().toUtc().millisecondsSinceEpoch;

      // 1. Open on disk and seed relational v1 fixture
      final firstDb = AppDatabase(NativeDatabase(dbFile));
      try {
        await firstDb.into(firstDb.businessProfileTable).insert(
              BusinessProfileTableCompanion(
                id: const Value('biz_fix_1'),
                businessName: const Value('Fixture Traders'),
                currencyCode: const Value('INR'),
                invoicePrefix: const Value('INV'),
                createdAt: Value(now),
                updatedAt: Value(now),
              ),
            );
        await firstDb.into(firstDb.invoiceSequencesTable).insert(
              InvoiceSequencesTableCompanion(
                businessId: const Value('biz_fix_1'),
                nextValue: const Value(2),
                updatedAt: Value(now),
              ),
            );
        await firstDb.into(firstDb.customersTable).insert(
              CustomersTableCompanion(
                id: const Value('cust_fix_1'),
                businessId: const Value('biz_fix_1'),
                displayName: const Value('Fixture Client'),
                createdAt: Value(now),
                updatedAt: Value(now),
              ),
            );
        await firstDb.into(firstDb.invoicesTable).insert(
              InvoicesTableCompanion(
                id: const Value('inv_fix_1'),
                businessId: const Value('biz_fix_1'),
                customerId: const Value('cust_fix_1'),
                invoiceNumber: const Value('INV-000001'),
                sequenceNumber: const Value(1),
                status: const Value('issued'),
                invoiceDate: const Value('2026-11-25'),
                sellerNameSnapshot: const Value('Fixture Traders'),
                customerNameSnapshot: const Value('Fixture Client'),
                grandTotalPaise: const Value(25000),
                issuedAt: Value(now),
                createdAt: Value(now),
                updatedAt: Value(now),
              ),
            );
      } finally {
        await firstDb.close();
      }

      // 2. Reopen same SQLite file and verify integrity, FK check, and persisted rows
      final reopenedDb = AppDatabase(NativeDatabase(dbFile));
      try {
        final integrity = await reopenedDb.customSelect('PRAGMA integrity_check;').getSingle();
        expect(integrity.data.values.first, equals('ok'));

        final fkErrors = await reopenedDb.customSelect('PRAGMA foreign_key_check;').get();
        expect(fkErrors, isEmpty);

        final profiles = await reopenedDb.select(reopenedDb.businessProfileTable).get();
        expect(profiles, hasLength(1));
        expect(profiles.first.businessName, equals('Fixture Traders'));

        final invoices = await reopenedDb.select(reopenedDb.invoicesTable).get();
        expect(invoices, hasLength(1));
        expect(invoices.first.invoiceNumber, equals('INV-000001'));
        expect(invoices.first.grandTotalPaise, equals(25000));
      } finally {
        await reopenedDb.close();
        if (await tempDir.exists()) {
          await tempDir.delete(recursive: true);
        }
      }
    });
  });
}
