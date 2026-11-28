import 'dart:convert';
import 'dart:io';
import 'package:crypto/crypto.dart';
import 'package:drift/drift.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:offline_bill/core/dates/app_date.dart';
import 'package:offline_bill/core/errors/app_failure.dart';
import 'package:offline_bill/core/money/money.dart';
import 'package:offline_bill/core/quantity/quantity.dart';
import 'package:offline_bill/database/app_database.dart';
import 'package:offline_bill/features/backup/data/archive_packager.dart';
import 'package:offline_bill/features/backup/domain/backup_crypto.dart';
import 'package:offline_bill/features/backup/domain/backup_data.dart';
import 'package:offline_bill/features/backup/domain/backup_inspection.dart';
import 'package:offline_bill/features/backup/domain/backup_manifest.dart';
import 'package:offline_bill/features/backup/domain/backup_repository.dart';
import 'package:offline_bill/features/business_profile/domain/business_profile.dart';
import 'package:offline_bill/features/business_profile/domain/invoice_sequence.dart';
import 'package:offline_bill/features/customers/domain/customer.dart';
import 'package:offline_bill/features/invoices/domain/additional_charge.dart';
import 'package:offline_bill/features/invoices/domain/discount.dart';
import 'package:offline_bill/features/invoices/domain/invoice.dart';
import 'package:offline_bill/features/invoices/domain/invoice_item.dart';
import 'package:offline_bill/features/invoices/domain/invoice_status.dart';
import 'package:offline_bill/features/payments/domain/payment.dart';
import 'package:offline_bill/features/payments/domain/payment_allocation.dart';
import 'package:offline_bill/features/payments/domain/payment_method.dart';
import 'package:offline_bill/features/payments/domain/payment_status.dart';
import 'package:offline_bill/features/services/domain/product_service.dart';

/// Drift and SQLite implementation of [BackupRepository].
///
/// Follows ARCHITECTURE.md Section 10 and PRD.md Section 5.10:
/// - Consistent snapshot extraction.
/// - Authenticated encryption and packaging.
/// - Staged pre-validation in temporary SQLite memory database.
/// - Integrity and foreign key checks before commit.
/// - Pre-restore safety snapshot.
/// - Atomic transaction swap.
class DriftBackupRepository implements BackupRepository {
  const DriftBackupRepository({
    required AppDatabase db,
    required BackupCrypto crypto,
    ArchivePackager packager = const ArchivePackager(),
  })  : _db = db,
        _crypto = crypto,
        _packager = packager;

  final AppDatabase _db;
  final BackupCrypto _crypto;
  final ArchivePackager _packager;

  @override
  Future<Uint8List> createEncryptedBackup({required String passphrase}) async {
    final now = DateTime.now().toUtc().millisecondsSinceEpoch;

    // 1. Extract consistent snapshot of active database
    final profileRow = await (_db.select(_db.businessProfileTable)..limit(1)).getSingleOrNull();
    final profile = profileRow != null ? _mapProfileRow(profileRow) : null;

    final seqRow = profile != null
        ? await (_db.select(_db.invoiceSequencesTable)
              ..where((tbl) => tbl.businessId.equals(profile.id))
              ..limit(1))
            .getSingleOrNull()
        : null;
    final sequence = seqRow != null ? _mapSequenceRow(seqRow) : null;

    final customerRows = await _db.select(_db.customersTable).get();
    final customers = customerRows.map(_mapCustomerRow).toList();

    final serviceRows = await _db.select(_db.productsServicesTable).get();
    final services = serviceRows.map(_mapServiceRow).toList();

    final invoiceRows = await _db.select(_db.invoicesTable).get();
    final itemRows = await _db.select(_db.invoiceItemsTable).get();
    final chargeRows = await _db.select(_db.invoiceAdjustmentsTable).get();
    final invoices = _assembleInvoices(invoiceRows, itemRows, chargeRows);

    final paymentRows = await _db.select(_db.paymentsTable).get();
    final payments = paymentRows.map(_mapPaymentRow).toList();

    final allocationRows = await _db.select(_db.paymentAllocationsTable).get();
    final allocations = allocationRows.map(_mapAllocationRow).toList();

    final data = BackupData(
      profile: profile,
      sequence: sequence,
      customers: customers,
      services: services,
      invoices: invoices,
      payments: payments,
      allocations: allocations,
    );

    // 2. Encode data and compute SHA-256 checksum
    final dataJsonString = jsonEncode(data.toJson());
    final dataBytes = utf8.encode(dataJsonString);
    final checksum = sha256.convert(dataBytes).toString();

    // 3. Create Manifest
    final manifest = BackupManifest(
      version: BackupManifest.currentVersion,
      createdAt: now,
      appVersion: '1.0.0',
      businessId: profile?.id ?? '',
      businessName: profile?.businessName ?? 'Business',
      entityCounts: data.computeEntityCounts(),
      checksum: checksum,
    );

    // 4. Package into ZIP
    final zipBytes = _packager.package(manifest: manifest, data: data);

    // 5. Encrypt with authenticated encryption
    return _crypto.encrypt(plaintext: zipBytes, passphrase: passphrase);
  }

  @override
  Future<BackupInspection> inspectEncryptedBackup({
    required Uint8List archiveBytes,
    required String passphrase,
  }) async {
    // 1. Decrypt container
    final zipBytes = await _crypto.decrypt(
      containerBytes: archiveBytes,
      passphrase: passphrase,
    );

    // 2. Unpackage ZIP
    final unpackageResult = _packager.unpackage(zipBytes);
    final manifest = unpackageResult.manifest;
    final dataJson = unpackageResult.dataJson;

    // 3. Verify SHA-256 checksum
    final calculatedChecksum = sha256.convert(utf8.encode(dataJson)).toString();
    if (calculatedChecksum != manifest.checksum) {
      throw const CorruptBackupFailure(
        message: 'Backup data checksum does not match manifest checksum (archive corrupted or modified)',
        code: 'CHECKSUM_MISMATCH',
      );
    }

    return BackupInspection(
      version: manifest.version,
      createdAt: DateTime.fromMillisecondsSinceEpoch(manifest.createdAt, isUtc: true),
      businessId: manifest.businessId,
      businessName: manifest.businessName,
      invoiceCount: manifest.entityCounts['invoices'] ?? 0,
      customerCount: manifest.entityCounts['customers'] ?? 0,
      serviceCount: manifest.entityCounts['services'] ?? 0,
      paymentCount: manifest.entityCounts['payments'] ?? 0,
      fileSizeBytes: archiveBytes.length,
    );
  }

  @override
  Future<String> createSafetySnapshot() async {
    try {
      final dbFolder = await getApplicationDocumentsDirectory();
      final sourceFile = File(p.join(dbFolder.path, 'offline_bill.sqlite'));
      if (await sourceFile.exists()) {
        final timestamp = DateTime.now().toUtc().millisecondsSinceEpoch;
        final snapshotFile = File(p.join(dbFolder.path, 'safety_backup_$timestamp.sqlite'));
        await sourceFile.copy(snapshotFile.path);
        return snapshotFile.path;
      }
    } catch (_) {
      // Safe fallback when running in memory or headless tests
    }
    return '';
  }

  @override
  Future<void> restoreFromEncryptedBackup({
    required Uint8List archiveBytes,
    required String passphrase,
  }) async {
    // 1. Decrypt container
    final zipBytes = await _crypto.decrypt(
      containerBytes: archiveBytes,
      passphrase: passphrase,
    );

    // 2. Unpackage ZIP
    final unpackageResult = _packager.unpackage(zipBytes);
    final manifest = unpackageResult.manifest;
    final dataJson = unpackageResult.dataJson;

    // 3. Verify SHA-256 checksum
    final calculatedChecksum = sha256.convert(utf8.encode(dataJson)).toString();
    if (calculatedChecksum != manifest.checksum) {
      throw const CorruptBackupFailure(
        message: 'Backup data checksum does not match manifest checksum (archive corrupted or modified)',
        code: 'CHECKSUM_MISMATCH',
      );
    }

    // 4. Parse data and validate relational invariants
    final dynamic parsedJson = jsonDecode(dataJson);
    if (parsedJson is! Map<String, dynamic>) {
      throw const CorruptBackupFailure(
        message: 'Root data structure in backup is not a valid JSON object',
        code: 'INVALID_ROOT_DATA',
      );
    }

    final data = BackupData.fromJson(parsedJson);
    data.validateInvariants();

    // 5. Staged SQLite validation: load into in-memory database and run integrity & FK checks
    final stagingDb = AppDatabase.inMemory();
    try {
      try {
        await _insertAllRecords(stagingDb, data);
      } catch (e) {
        if (e is AppFailure) rethrow;
        throw CorruptBackupFailure(
          message: 'Staged database insertion failed relational constraints: $e',
          code: 'STAGING_INSERTION_FAILED',
        );
      }

      final integrityResult = await stagingDb.customSelect('PRAGMA integrity_check;').getSingle();
      final integrityValue = integrityResult.data['integrity_check']?.toString();
      if (integrityValue != 'ok') {
        throw CorruptBackupFailure(
          message: 'Staged database failed integrity check: $integrityValue',
          code: 'STAGING_INTEGRITY_CHECK_FAILED',
        );
      }

      final fkResults = await stagingDb.customSelect('PRAGMA foreign_key_check;').get();
      if (fkResults.isNotEmpty) {
        throw CorruptBackupFailure(
          message: 'Staged database failed foreign key check: ${fkResults.length} violations found',
          code: 'STAGING_FOREIGN_KEY_CHECK_FAILED',
        );
      }
    } finally {
      await stagingDb.close();
    }

    // 6. Capture safety snapshot before touching active database
    await createSafetySnapshot();

    // 7. Atomic transaction swap in active database
    await _db.transaction(() async {
      // Delete existing records in reverse foreign-key dependency order
      await _db.delete(_db.paymentAllocationsTable).go();
      await _db.delete(_db.paymentsTable).go();
      await _db.delete(_db.invoiceAdjustmentsTable).go();
      await _db.delete(_db.invoiceItemsTable).go();
      await _db.delete(_db.invoicesTable).go();
      await _db.delete(_db.productsServicesTable).go();
      await _db.delete(_db.customersTable).go();
      await _db.delete(_db.invoiceSequencesTable).go();
      await _db.delete(_db.businessProfileTable).go();

      // Insert restored records in forward dependency order
      await _insertAllRecords(_db, data);
    });
  }

  // --- Insertion Helper for Staging & Active DB ---

  Future<void> _insertAllRecords(AppDatabase targetDb, BackupData data) async {
    // 1. Business Profile
    if (data.profile != null) {
      final p = data.profile!;
      await targetDb.into(targetDb.businessProfileTable).insert(
            BusinessProfileTableCompanion(
              id: Value(p.id),
              businessName: Value(p.businessName),
              phone: Value(p.phone),
              email: Value(p.email),
              addressLine1: Value(p.addressLine1),
              addressLine2: Value(p.addressLine2),
              city: Value(p.city),
              stateRegion: Value(p.stateRegion),
              postalCode: Value(p.postalCode),
              countryCode: Value(p.countryCode),
              currencyCode: Value(p.currencyCode),
              invoicePrefix: Value(p.invoicePrefix),
              defaultTerms: Value(p.defaultTerms),
              gstin: Value(p.gstin),
              signatureImage: Value(p.signatureImage),
              logoRelativePath: Value(p.logoRelativePath),
              createdAt: Value(p.createdAt),
              updatedAt: Value(p.updatedAt),
            ),
          );
    }

    // 2. Invoice Sequence
    if (data.sequence != null) {
      final s = data.sequence!;
      await targetDb.into(targetDb.invoiceSequencesTable).insert(
            InvoiceSequencesTableCompanion(
              businessId: Value(s.businessId),
              nextValue: Value(s.nextValue),
              updatedAt: Value(s.updatedAt),
            ),
          );
    }

    // 3. Customers
    for (final c in data.customers) {
      await targetDb.into(targetDb.customersTable).insert(
            CustomersTableCompanion(
              id: Value(c.id),
              businessId: Value(c.businessId),
              displayName: Value(c.displayName),
              phone: Value(c.phone),
              email: Value(c.email),
              addressLine1: Value(c.addressLine1),
              addressLine2: Value(c.addressLine2),
              city: Value(c.city),
              stateRegion: Value(c.stateRegion),
              postalCode: Value(c.postalCode),
              countryCode: Value(c.countryCode),
              notes: Value(c.notes),
              isArchived: Value(c.isArchived),
              createdAt: Value(c.createdAt),
              updatedAt: Value(c.updatedAt),
            ),
          );
    }

    // 4. Products / Services
    for (final s in data.services) {
      await targetDb.into(targetDb.productsServicesTable).insert(
            ProductsServicesTableCompanion(
              id: Value(s.id),
              businessId: Value(s.businessId),
              name: Value(s.name),
              description: Value(s.description),
              unitLabel: Value(s.unitLabel),
              defaultUnitPricePaise: Value(s.defaultUnitPrice.paise),
              kind: Value(s.kind),
              isArchived: Value(s.isArchived),
              createdAt: Value(s.createdAt),
              updatedAt: Value(s.updatedAt),
            ),
          );
    }

    // 5. Invoices, Items, and Adjustments
    for (final inv in data.invoices) {
      final (typeStr, inputPaise, rateBps) = _discountToRow(inv.invoiceDiscountInput);

      await targetDb.into(targetDb.invoicesTable).insert(
            InvoicesTableCompanion(
              id: Value(inv.id),
              businessId: Value(inv.businessId),
              customerId: Value(inv.customerId),
              correctsInvoiceId: Value(inv.correctsInvoiceId),
              invoiceNumber: Value(inv.invoiceNumber),
              sequenceNumber: Value(inv.sequenceNumber),
              status: Value(inv.status.name),
              invoiceDate: Value(inv.invoiceDate.toIsoDate()),
              dueDate: Value(inv.dueDate?.toIsoDate()),
              currencyCode: Value(inv.currencyCode),
              sellerNameSnapshot: Value(inv.sellerNameSnapshot),
              sellerPhoneSnapshot: Value(inv.sellerPhoneSnapshot),
              sellerEmailSnapshot: Value(inv.sellerEmailSnapshot),
              sellerGstinSnapshot: Value(inv.sellerGstinSnapshot),
              customerGstinSnapshot: Value(inv.customerGstinSnapshot),
              signatureImageSnapshot: Value(inv.signatureImageSnapshot),
              sellerAddressSnapshot: Value(inv.sellerAddressSnapshot),
              customerNameSnapshot: Value(inv.customerNameSnapshot),
              customerPhoneSnapshot: Value(inv.customerPhoneSnapshot),
              customerEmailSnapshot: Value(inv.customerEmailSnapshot),
              customerAddressSnapshot: Value(inv.customerAddressSnapshot),
              termsSnapshot: Value(inv.termsSnapshot),
              subtotalPaise: Value(inv.subtotal.paise),
              itemDiscountTotalPaise: Value(inv.itemDiscountTotal.paise),
              invoiceDiscountType: Value(typeStr),
              invoiceDiscountInputPaise: Value(inputPaise),
              invoiceDiscountRateBps: Value(rateBps),
              invoiceDiscountPaise: Value(inv.invoiceDiscount.paise),
              chargesTotalPaise: Value(inv.chargesTotal.paise),
              taxTotalPaise: Value(inv.taxTotal.paise),
              roundingAdjustmentPaise: Value(inv.roundingAdjustment.paise),
              grandTotalPaise: Value(inv.grandTotal.paise),
              taxMode: Value(inv.taxMode),
              placeOfSupplyCode: Value(inv.placeOfSupplyCode),
              cancelledAt: Value(inv.cancelledAt),
              cancellationReason: Value(inv.cancellationReason),
              issuedAt: Value(inv.issuedAt),
              createdAt: Value(inv.createdAt),
              updatedAt: Value(inv.updatedAt),
            ),
          );

      // Invoice Items
      for (final item in inv.items) {
        final (iType, iInput, iRate) = _discountToRow(item.discount);
        await targetDb.into(targetDb.invoiceItemsTable).insert(
              InvoiceItemsTableCompanion(
                id: Value(item.id),
                invoiceId: Value(item.invoiceId),
                productServiceId: Value(item.productServiceId),
                lineOrder: Value(item.lineOrder),
                nameSnapshot: Value(item.nameSnapshot),
                descriptionSnapshot: Value(item.descriptionSnapshot),
                unitLabelSnapshot: Value(item.unitLabelSnapshot),
                quantityMilli: Value(item.quantity.milliUnits),
                unitPricePaise: Value(item.unitPrice.paise),
                grossAmountPaise: Value(item.grossAmount.paise),
                discountType: Value(iType),
                discountInputPaise: Value(iInput),
                discountRateBps: Value(iRate),
                discountPaise: Value(item.discountAmount.paise),
                netBeforeInvoiceDiscountPaise: Value(item.netBeforeInvoiceDiscount.paise),
                invoiceDiscountSharePaise: Value(item.invoiceDiscountShare.paise),
                taxableAmountPaise: Value(item.taxableAmount.paise),
                gstRateBps: Value(item.gstRateBps),
                hsnSac: Value(item.hsnSac),
                taxAmountPaise: Value(item.taxAmount.paise),
                lineTotalPaise: Value(item.lineTotal.paise),
                createdAt: Value(item.createdAt),
                updatedAt: Value(item.updatedAt),
              ),
            );
      }

      // Invoice Adjustments
      for (final charge in inv.charges) {
        await targetDb.into(targetDb.invoiceAdjustmentsTable).insert(
              InvoiceAdjustmentsTableCompanion(
                id: Value(charge.id),
                invoiceId: Value(inv.id),
                kind: const Value('additional_charge'),
                labelSnapshot: Value(charge.label),
                amountPaise: Value(charge.amount.paise),
                taxableFlag: const Value(false),
                createdAt: Value(inv.updatedAt),
              ),
            );
      }
    }

    // 6. Payments
    for (final p in data.payments) {
      await targetDb.into(targetDb.paymentsTable).insert(
            PaymentsTableCompanion(
              id: Value(p.id),
              businessId: Value(p.businessId),
              customerId: Value(p.customerId),
              paymentDate: Value(p.paymentDate.toIsoDate()),
              amountPaise: Value(p.amount.paise),
              currencyCode: Value(p.currencyCode),
              method: Value(p.method.wireValue),
              reference: Value(p.reference),
              note: Value(p.note),
              status: Value(p.status.name),
              voidedAt: Value(p.voidedAt),
              voidReason: Value(p.voidReason),
              idempotencyKey: Value(p.idempotencyKey),
              createdAt: Value(p.createdAt),
              updatedAt: Value(p.updatedAt),
            ),
          );
    }

    // 7. Payment Allocations
    for (final a in data.allocations) {
      await targetDb.into(targetDb.paymentAllocationsTable).insert(
            PaymentAllocationsTableCompanion(
              id: Value(a.id),
              paymentId: Value(a.paymentId),
              invoiceId: Value(a.invoiceId),
              amountPaise: Value(a.amount.paise),
              createdAt: Value(a.createdAt),
            ),
          );
    }
  }

  // --- Row Mappers ---

  BusinessProfile _mapProfileRow(BusinessProfileRow r) => BusinessProfile(
        id: r.id,
        businessName: r.businessName,
        phone: r.phone,
        email: r.email,
        addressLine1: r.addressLine1,
        addressLine2: r.addressLine2,
        city: r.city,
        stateRegion: r.stateRegion,
        postalCode: r.postalCode,
        countryCode: r.countryCode,
        currencyCode: r.currencyCode,
        invoicePrefix: r.invoicePrefix,
        defaultTerms: r.defaultTerms,
        gstin: r.gstin,
        signatureImage: r.signatureImage,
        logoRelativePath: r.logoRelativePath,
        createdAt: r.createdAt,
        updatedAt: r.updatedAt,
      );

  InvoiceSequence _mapSequenceRow(InvoiceSequenceRow r) => InvoiceSequence(
        businessId: r.businessId,
        nextValue: r.nextValue,
        updatedAt: r.updatedAt,
      );

  Customer _mapCustomerRow(CustomerRow r) => Customer(
        id: r.id,
        businessId: r.businessId,
        displayName: r.displayName,
        phone: r.phone,
        email: r.email,
        addressLine1: r.addressLine1,
        addressLine2: r.addressLine2,
        city: r.city,
        stateRegion: r.stateRegion,
        postalCode: r.postalCode,
        countryCode: r.countryCode,
        notes: r.notes,
        isArchived: r.isArchived,
        createdAt: r.createdAt,
        updatedAt: r.updatedAt,
      );

  ProductService _mapServiceRow(ProductServiceRow r) => ProductService(
        id: r.id,
        businessId: r.businessId,
        name: r.name,
        description: r.description,
        unitLabel: r.unitLabel,
        defaultUnitPrice: Money.fromPaise(r.defaultUnitPricePaise),
        kind: r.kind,
        isArchived: r.isArchived,
        createdAt: r.createdAt,
        updatedAt: r.updatedAt,
      );

  List<Invoice> _assembleInvoices(
    List<InvoiceRow> invoiceRows,
    List<InvoiceItemRow> itemRows,
    List<InvoiceAdjustmentRow> chargeRows,
  ) {
    final itemsByInvoice = <String, List<InvoiceItem>>{};
    for (final r in itemRows) {
      final item = InvoiceItem(
        id: r.id,
        invoiceId: r.invoiceId,
        productServiceId: r.productServiceId,
        lineOrder: r.lineOrder,
        nameSnapshot: r.nameSnapshot,
        descriptionSnapshot: r.descriptionSnapshot,
        unitLabelSnapshot: r.unitLabelSnapshot,
        quantity: Quantity.fromMilli(r.quantityMilli),
        unitPrice: Money.fromPaise(r.unitPricePaise),
        grossAmount: Money.fromPaise(r.grossAmountPaise),
        discount: _discountFromRow(r.discountType, r.discountInputPaise, r.discountRateBps),
        discountAmount: Money.fromPaise(r.discountPaise),
        netBeforeInvoiceDiscount: Money.fromPaise(r.netBeforeInvoiceDiscountPaise),
        invoiceDiscountShare: Money.fromPaise(r.invoiceDiscountSharePaise),
        taxableAmount: Money.fromPaise(r.taxableAmountPaise),
        gstRateBps: r.gstRateBps,
        hsnSac: r.hsnSac,
        taxAmount: Money.fromPaise(r.taxAmountPaise),
        lineTotal: Money.fromPaise(r.lineTotalPaise),
        createdAt: r.createdAt,
        updatedAt: r.updatedAt,
      );
      itemsByInvoice.putIfAbsent(r.invoiceId, () => []).add(item);
    }

    final chargesByInvoice = <String, List<AdditionalCharge>>{};
    for (final r in chargeRows) {
      final charge = AdditionalCharge(
        id: r.id,
        label: r.labelSnapshot,
        amount: Money.fromPaise(r.amountPaise),
      );
      chargesByInvoice.putIfAbsent(r.invoiceId, () => []).add(charge);
    }

    return invoiceRows.map((r) {
      final status = switch (r.status) {
        'issued' => InvoiceStatus.issued,
        'cancelled' => InvoiceStatus.cancelled,
        _ => InvoiceStatus.draft,
      };

      return Invoice(
        id: r.id,
        businessId: r.businessId,
        customerId: r.customerId,
        correctsInvoiceId: r.correctsInvoiceId,
        invoiceNumber: r.invoiceNumber,
        sequenceNumber: r.sequenceNumber,
        status: status,
        invoiceDate: AppDate.parseIso(r.invoiceDate),
        dueDate: r.dueDate != null ? AppDate.parseIso(r.dueDate!) : null,
        currencyCode: r.currencyCode,
        sellerNameSnapshot: r.sellerNameSnapshot,
        sellerPhoneSnapshot: r.sellerPhoneSnapshot,
        sellerEmailSnapshot: r.sellerEmailSnapshot,
        sellerGstinSnapshot: r.sellerGstinSnapshot,
        customerGstinSnapshot: r.customerGstinSnapshot,
        signatureImageSnapshot: r.signatureImageSnapshot,
        sellerAddressSnapshot: r.sellerAddressSnapshot,
        customerNameSnapshot: r.customerNameSnapshot,
        customerPhoneSnapshot: r.customerPhoneSnapshot,
        customerEmailSnapshot: r.customerEmailSnapshot,
        customerAddressSnapshot: r.customerAddressSnapshot,
        termsSnapshot: r.termsSnapshot,
        items: itemsByInvoice[r.id] ?? const [],
        charges: chargesByInvoice[r.id] ?? const [],
        subtotal: Money.fromPaise(r.subtotalPaise),
        itemDiscountTotal: Money.fromPaise(r.itemDiscountTotalPaise),
        invoiceDiscountInput: _discountFromRow(
          r.invoiceDiscountType,
          r.invoiceDiscountInputPaise,
          r.invoiceDiscountRateBps,
        ),
        invoiceDiscount: Money.fromPaise(r.invoiceDiscountPaise),
        chargesTotal: Money.fromPaise(r.chargesTotalPaise),
        taxTotal: Money.fromPaise(r.taxTotalPaise),
        roundingAdjustment: Money.fromPaise(r.roundingAdjustmentPaise),
        grandTotal: Money.fromPaise(r.grandTotalPaise),
        taxMode: r.taxMode,
        placeOfSupplyCode: r.placeOfSupplyCode,
        cancelledAt: r.cancelledAt,
        cancellationReason: r.cancellationReason,
        issuedAt: r.issuedAt,
        createdAt: r.createdAt,
        updatedAt: r.updatedAt,
      );
    }).toList();
  }

  Payment _mapPaymentRow(PaymentRow r) => Payment(
        id: r.id,
        businessId: r.businessId,
        customerId: r.customerId,
        paymentDate: AppDate.parseIso(r.paymentDate),
        amount: Money.fromPaise(r.amountPaise),
        currencyCode: r.currencyCode,
        method: PaymentMethod.fromWire(r.method),
        reference: r.reference,
        note: r.note,
        status: PaymentStatus.values.byName(r.status),
        voidedAt: r.voidedAt,
        voidReason: r.voidReason,
        idempotencyKey: r.idempotencyKey,
        createdAt: r.createdAt,
        updatedAt: r.updatedAt,
      );

  PaymentAllocation _mapAllocationRow(PaymentAllocationRow r) => PaymentAllocation(
        id: r.id,
        paymentId: r.paymentId,
        invoiceId: r.invoiceId,
        amount: Money.fromPaise(r.amountPaise),
        createdAt: r.createdAt,
      );

  static (String, int?, int?) _discountToRow(Discount discount) {
    return switch (discount.type) {
      DiscountType.fixed => ('fixed', discount.fixedAmount?.paise, null),
      DiscountType.percent => ('percent', null, discount.rateBps),
      DiscountType.none => ('none', null, null),
    };
  }

  static Discount _discountFromRow(String type, int? inputPaise, int? rateBps) {
    switch (type) {
      case 'fixed':
        return Discount.fixed(Money.fromPaise(inputPaise ?? 0));
      case 'percent':
        return Discount.percent(rateBps ?? 0);
      default:
        return const Discount.none();
    }
  }
}
