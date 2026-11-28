import 'dart:convert';
import 'package:crypto/crypto.dart';
import 'package:drift/drift.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:offline_bill/core/dates/app_date.dart';
import 'package:offline_bill/core/errors/app_failure.dart';
import 'package:offline_bill/core/money/money.dart';
import 'package:offline_bill/core/quantity/quantity.dart';
import 'package:offline_bill/database/app_database.dart';
import 'package:offline_bill/features/backup/data/archive_packager.dart';
import 'package:offline_bill/features/backup/data/cryptography_backup_crypto.dart';
import 'package:offline_bill/features/backup/data/drift_backup_repository.dart';
import 'package:offline_bill/features/backup/domain/backup_data.dart';
import 'package:offline_bill/features/backup/domain/backup_manifest.dart';
import 'package:offline_bill/features/business_profile/domain/business_profile.dart';
import 'package:offline_bill/features/invoices/domain/invoice.dart';
import 'package:offline_bill/features/invoices/domain/invoice_item.dart';
import 'package:offline_bill/features/invoices/domain/invoice_status.dart';

void main() {
  late AppDatabase db;
  late DriftBackupRepository repo;
  const crypto = CryptographyBackupCrypto(iterations: 1000);
  const passphrase = 'SecurePassphrase2026!';

  setUp(() async {
    db = AppDatabase.inMemory();
    repo = DriftBackupRepository(
      db: db,
      crypto: crypto,
    );
  });

  tearDown(() async {
    await db.close();
  });

  Future<void> seedFullDatabase(AppDatabase targetDb) async {
    final now = DateTime.now().toUtc().millisecondsSinceEpoch;

    // 1. Business Profile
    await targetDb.into(targetDb.businessProfileTable).insert(
          BusinessProfileTableCompanion(
            id: const Value('biz_1'),
            businessName: const Value('Apex Electronics'),
            currencyCode: const Value('INR'),
            invoicePrefix: const Value('INV'),
            createdAt: Value(now),
            updatedAt: Value(now),
          ),
        );

    // 2. Sequence
    await targetDb.into(targetDb.invoiceSequencesTable).insert(
          InvoiceSequencesTableCompanion(
            businessId: const Value('biz_1'),
            nextValue: const Value(2),
            updatedAt: Value(now),
          ),
        );

    // 3. Customer
    await targetDb.into(targetDb.customersTable).insert(
          CustomersTableCompanion(
            id: const Value('cust_1'),
            businessId: const Value('biz_1'),
            displayName: const Value('Rajesh Patel'),
            phone: const Value('9876543210'),
            createdAt: Value(now),
            updatedAt: Value(now),
          ),
        );

    // 4. Service
    await targetDb.into(targetDb.productsServicesTable).insert(
          ProductsServicesTableCompanion(
            id: const Value('prod_1'),
            businessId: const Value('biz_1'),
            name: const Value('AC Repair Service'),
            defaultUnitPricePaise: const Value(50000),
            createdAt: Value(now),
            updatedAt: Value(now),
          ),
        );

    // 5. Invoice, Item, and Charge
    await targetDb.into(targetDb.invoicesTable).insert(
          InvoicesTableCompanion(
            id: const Value('inv_1'),
            businessId: const Value('biz_1'),
            customerId: const Value('cust_1'),
            invoiceNumber: const Value('INV-000001'),
            sequenceNumber: const Value(1),
            status: const Value('issued'),
            invoiceDate: const Value('2026-11-20'),
            dueDate: const Value('2026-11-25'),
            sellerNameSnapshot: const Value('Apex Electronics'),
            customerNameSnapshot: const Value('Rajesh Patel'),
            subtotalPaise: const Value(50000),
            chargesTotalPaise: const Value(5000),
            grandTotalPaise: const Value(55000),
            issuedAt: Value(now),
            createdAt: Value(now),
            updatedAt: Value(now),
          ),
        );

    await targetDb.into(targetDb.invoiceItemsTable).insert(
          InvoiceItemsTableCompanion(
            id: const Value('item_1'),
            invoiceId: const Value('inv_1'),
            productServiceId: const Value('prod_1'),
            lineOrder: const Value(0),
            nameSnapshot: const Value('AC Repair Service'),
            quantityMilli: const Value(1000),
            unitPricePaise: const Value(50000),
            grossAmountPaise: const Value(50000),
            lineTotalPaise: const Value(50000),
            createdAt: Value(now),
            updatedAt: Value(now),
          ),
        );

    await targetDb.into(targetDb.invoiceAdjustmentsTable).insert(
          InvoiceAdjustmentsTableCompanion(
            id: const Value('adj_1'),
            invoiceId: const Value('inv_1'),
            kind: const Value('additional_charge'),
            labelSnapshot: const Value('Visiting Fee'),
            amountPaise: const Value(5000),
            createdAt: Value(now),
          ),
        );

    // 6. Payment & Allocation
    await targetDb.into(targetDb.paymentsTable).insert(
          PaymentsTableCompanion(
            id: const Value('pay_1'),
            businessId: const Value('biz_1'),
            customerId: const Value('cust_1'),
            paymentDate: const Value('2026-11-21'),
            amountPaise: const Value(55000),
            method: const Value('upi'),
            idempotencyKey: const Value('idem_key_1'),
            createdAt: Value(now),
            updatedAt: Value(now),
          ),
        );

    await targetDb.into(targetDb.paymentAllocationsTable).insert(
          PaymentAllocationsTableCompanion(
            id: const Value('alloc_1'),
            paymentId: const Value('pay_1'),
            invoiceId: const Value('inv_1'),
            amountPaise: const Value(55000),
            createdAt: Value(now),
          ),
        );
  }

  test('creates encrypted backup and inspects metadata correctly', () async {
    await seedFullDatabase(db);

    final archiveBytes = await repo.createEncryptedBackup(passphrase: passphrase);
    expect(archiveBytes, isNotEmpty);
    expect(archiveBytes.length, greaterThan(100));

    // Inspect
    final inspection = await repo.inspectEncryptedBackup(
      archiveBytes: archiveBytes,
      passphrase: passphrase,
    );

    expect(inspection.businessName, equals('Apex Electronics'));
    expect(inspection.invoiceCount, equals(1));
    expect(inspection.customerCount, equals(1));
    expect(inspection.serviceCount, equals(1));
    expect(inspection.paymentCount, equals(1));
  });

  test('restores encrypted backup into clean database with exact entities', () async {
    await seedFullDatabase(db);
    final archiveBytes = await repo.createEncryptedBackup(passphrase: passphrase);

    // Clean destination database
    final destDb = AppDatabase.inMemory();
    final destRepo = DriftBackupRepository(db: destDb, crypto: crypto);

    try {
      await destRepo.restoreFromEncryptedBackup(
        archiveBytes: archiveBytes,
        passphrase: passphrase,
      );

      // Verify restored data
      final profiles = await destDb.select(destDb.businessProfileTable).get();
      expect(profiles, hasLength(1));
      expect(profiles.first.businessName, equals('Apex Electronics'));

      final sequences = await destDb.select(destDb.invoiceSequencesTable).get();
      expect(sequences, hasLength(1));
      expect(sequences.first.nextValue, equals(2));

      final customers = await destDb.select(destDb.customersTable).get();
      expect(customers, hasLength(1));
      expect(customers.first.displayName, equals('Rajesh Patel'));

      final services = await destDb.select(destDb.productsServicesTable).get();
      expect(services, hasLength(1));
      expect(services.first.name, equals('AC Repair Service'));

      final invoices = await destDb.select(destDb.invoicesTable).get();
      expect(invoices, hasLength(1));
      expect(invoices.first.invoiceNumber, equals('INV-000001'));

      final items = await destDb.select(destDb.invoiceItemsTable).get();
      expect(items, hasLength(1));
      expect(items.first.lineTotalPaise, equals(50000));

      final adjustments = await destDb.select(destDb.invoiceAdjustmentsTable).get();
      expect(adjustments, hasLength(1));
      expect(adjustments.first.labelSnapshot, equals('Visiting Fee'));

      final payments = await destDb.select(destDb.paymentsTable).get();
      expect(payments, hasLength(1));
      expect(payments.first.amountPaise, equals(55000));

      final allocations = await destDb.select(destDb.paymentAllocationsTable).get();
      expect(allocations, hasLength(1));
      expect(allocations.first.amountPaise, equals(55000));
    } finally {
      await destDb.close();
    }
  });

  test('inspection and restore fail with incorrect passphrase', () async {
    await seedFullDatabase(db);
    final archiveBytes = await repo.createEncryptedBackup(passphrase: passphrase);

    expect(
      () => repo.inspectEncryptedBackup(
        archiveBytes: archiveBytes,
        passphrase: 'WrongPassword999!',
      ),
      throwsA(isA<BackupAuthenticationFailure>()),
    );

    expect(
      () => repo.restoreFromEncryptedBackup(
        archiveBytes: archiveBytes,
        passphrase: 'WrongPassword999!',
      ),
      throwsA(isA<BackupAuthenticationFailure>()),
    );
  });

  test('fails restore when staged relational foreign key invariant is violated', () async {
    const packager = ArchivePackager();

    // Create backup data with foreign key violation: item references nonexistent invoice
    final invalidData = BackupData(
      profile: BusinessProfile(
        id: 'biz_1',
        businessName: 'Apex',
        invoicePrefix: 'INV',
        createdAt: 1000,
        updatedAt: 1000,
      ),
      invoices: [
        Invoice(
          id: 'inv_1',
          businessId: 'biz_1',
          status: InvoiceStatus.draft,
          invoiceDate: const AppDate(2026, 11, 20),
          customerNameSnapshot: 'Rajesh',
          createdAt: 1000,
          updatedAt: 1000,
          items: [
            InvoiceItem(
              id: 'item_1',
              invoiceId: 'nonexistent_inv_99', // VIOLATES FOREIGN KEY
              lineOrder: 0,
              nameSnapshot: 'Item 1',
              quantity: Quantity.one,
              unitPrice: const Money.fromPaise(100),
              grossAmount: const Money.fromPaise(100),
              discountAmount: Money.zero,
              netBeforeInvoiceDiscount: const Money.fromPaise(100),
              taxableAmount: const Money.fromPaise(100),
              lineTotal: const Money.fromPaise(100),
              createdAt: 1000,
              updatedAt: 1000,
            ),
          ],
        ),
      ],
    );

    final dataJson = jsonEncode(invalidData.toJson());
    final checksum = sha256.convert(utf8.encode(dataJson)).toString();
    final manifest = BackupManifest(
      version: 1,
      createdAt: 1000,
      appVersion: '1.0.0',
      businessId: 'biz_1',
      businessName: 'Apex',
      entityCounts: const {'invoices': 1},
      checksum: checksum,
    );

    final zipBytes = packager.package(manifest: manifest, data: invalidData);
    final encryptedBytes = await crypto.encrypt(plaintext: zipBytes, passphrase: passphrase);

    // Staged validation must catch this before active database is altered
    expect(
      () => repo.restoreFromEncryptedBackup(
        archiveBytes: encryptedBytes,
        passphrase: passphrase,
      ),
      throwsA(isA<CorruptBackupFailure>()),
    );
  });
}
