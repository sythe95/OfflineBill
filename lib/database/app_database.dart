import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:offline_bill/database/connection.dart';
import 'package:offline_bill/database/schema/app_settings_table.dart';
import 'package:offline_bill/database/schema/business_profile_table.dart';
import 'package:offline_bill/database/schema/customers_table.dart';
import 'package:offline_bill/database/schema/invoice_adjustments_table.dart';
import 'package:offline_bill/database/schema/invoice_items_table.dart';
import 'package:offline_bill/database/schema/invoice_sequences_table.dart';
import 'package:offline_bill/database/schema/invoices_table.dart';
import 'package:offline_bill/database/schema/payment_allocations_table.dart';
import 'package:offline_bill/database/schema/payments_table.dart';
import 'package:offline_bill/database/schema/products_services_table.dart';

part 'app_database.g.dart';

/// The central Drift SQLite database for OfflineBill.
///
/// Follows ARCHITECTURE.md and DATABASE_SCHEMA.md:
/// - Single source of truth for persistent application state.
/// - Enforces foreign keys via `PRAGMA foreign_keys = ON;`.
/// - Schema Version 2 adds GST fields and stored invoice signatures.
@DriftDatabase(tables: [
  BusinessProfileTable,
  InvoiceSequencesTable,
  CustomersTable,
  ProductsServicesTable,
  InvoicesTable,
  InvoiceItemsTable,
  InvoiceAdjustmentsTable,
  PaymentsTable,
  PaymentAllocationsTable,
  AppSettingsTable,
])
class AppDatabase extends _$AppDatabase {
  AppDatabase([QueryExecutor? executor])
      : super(executor ?? openDatabaseConnection());

  /// In-memory database factory for tests.
  factory AppDatabase.inMemory() {
    return AppDatabase(NativeDatabase.memory());
  }

  @override
  int get schemaVersion => 2;

  @override
  MigrationStrategy get migration => MigrationStrategy(
        onCreate: (Migrator m) async {
          await m.createAll();
        },
        onUpgrade: (m, from, to) async {
          if (from < 2) {
            await transaction(() async {
              await m.addColumn(
                  businessProfileTable, businessProfileTable.gstin);
              await m.addColumn(
                  businessProfileTable, businessProfileTable.signatureImage);
              await m.addColumn(
                  invoicesTable, invoicesTable.sellerGstinSnapshot);
              await m.addColumn(
                  invoicesTable, invoicesTable.customerGstinSnapshot);
              await m.addColumn(
                  invoicesTable, invoicesTable.signatureImageSnapshot);
              await m.addColumn(invoiceItemsTable, invoiceItemsTable.hsnSac);
              await m.addColumn(
                  invoiceItemsTable, invoiceItemsTable.gstRateBps);
            });
          }
        },
        beforeOpen: (details) async {
          await customStatement('PRAGMA foreign_keys = ON;');
        },
      );
}
