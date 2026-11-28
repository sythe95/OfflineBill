import 'package:drift/drift.dart';
import 'package:offline_bill/core/dates/app_date.dart';
import 'package:offline_bill/core/errors/app_failure.dart';
import 'package:offline_bill/core/ids/id_generator.dart';
import 'package:offline_bill/core/money/money.dart';
import 'package:offline_bill/database/app_database.dart';
import 'package:offline_bill/features/payments/domain/payment.dart';
import 'package:offline_bill/features/payments/domain/payment_method.dart';
import 'package:offline_bill/features/payments/domain/payment_repository.dart';
import 'package:offline_bill/features/payments/domain/payment_status.dart';

/// Drift SQLite implementation of [PaymentRepository].
///
/// Follows DATABASE_SCHEMA.md and ARCHITECTURE.md:
/// - Enforces transaction atomicity for payment + allocation creation.
/// - Validates overpayment rejection, non-positive payment rejection,
///   business ID match, and duplicate idempotency key detection.
/// - Preserves audit history upon voiding and removes voided allocations
///   from active balance totals.
class DriftPaymentRepository implements PaymentRepository {
  DriftPaymentRepository(
    this._db, {
    IdGenerator? idGenerator,
  }) : _idGenerator = idGenerator ?? const UuidGenerator();

  final AppDatabase _db;
  final IdGenerator _idGenerator;

  @override
  Future<Payment> recordInvoicePayment({
    required String businessId,
    required String invoiceId,
    String? customerId,
    required AppDate paymentDate,
    required Money amount,
    required PaymentMethod method,
    String? reference,
    String? note,
    required String idempotencyKey,
  }) {
    return _db.transaction(() async {
      // 1. Check idempotency key per business
      final existingWithKey = await (_db.select(_db.paymentsTable)
            ..where((tbl) =>
                tbl.businessId.equals(businessId) &
                tbl.idempotencyKey.equals(idempotencyKey))
            ..limit(1))
          .getSingleOrNull();

      if (existingWithKey != null) {
        throw ValidationFailure(
          message:
              'Duplicate payment submission detected for idempotency key: $idempotencyKey',
          code: 'DUPLICATE_IDEMPOTENCY_KEY',
        );
      }

      // 2. Amount must be positive (> 0 paise)
      if (amount <= Money.zero) {
        throw ValidationFailure(
          message: 'Payment amount must be greater than zero: $amount',
          code: 'NON_POSITIVE_PAYMENT_AMOUNT',
        );
      }

      // 3. Invoice validation
      final invoice = await (_db.select(_db.invoicesTable)
            ..where((tbl) => tbl.id.equals(invoiceId))
            ..limit(1))
          .getSingleOrNull();

      if (invoice == null) {
        throw ValidationFailure(
          message: 'Invoice not found: $invoiceId',
          code: 'INVOICE_NOT_FOUND',
        );
      }

      if (invoice.businessId != businessId) {
        throw const ValidationFailure(
          message: 'Payment business ID does not match invoice business ID',
          code: 'BUSINESS_MISMATCH',
        );
      }

      if (invoice.status == 'draft') {
        throw const ValidationFailure(
          message: 'Cannot record payment for a draft invoice',
          code: 'CANNOT_PAY_DRAFT',
        );
      }

      if (invoice.status == 'cancelled') {
        throw const ValidationFailure(
          message: 'Cannot record payment for a cancelled invoice',
          code: 'CANNOT_PAY_CANCELLED',
        );
      }

      // 4. Calculate current active allocations and check against balance (overpayment protection)
      final currentPaid = await _calculateActivePaidPaise(invoiceId);
      final grandTotalPaise = invoice.grandTotalPaise;
      final remainingBalancePaise = grandTotalPaise - currentPaid;

      if (amount.paise > remainingBalancePaise) {
        throw ValidationFailure(
          message:
              'Payment amount (${amount.format()}) exceeds outstanding balance (${Money.fromPaise(remainingBalancePaise).format()})',
          code: 'OVERPAYMENT_REJECTED',
        );
      }

      // 5. Generate identifiers and timestamps
      final paymentId = _idGenerator.newId();
      final allocationId = _idGenerator.newId();
      final now = DateTime.now().toUtc().millisecondsSinceEpoch;

      final trimmedRef = reference?.trim();
      final trimmedNote = note?.trim();

      // 6. Insert payment row
      await _db.into(_db.paymentsTable).insert(
            PaymentsTableCompanion(
              id: Value(paymentId),
              businessId: Value(businessId),
              customerId: Value(customerId ?? invoice.customerId),
              paymentDate: Value(paymentDate.toIsoDate()),
              amountPaise: Value(amount.paise),
              currencyCode: Value(invoice.currencyCode),
              method: Value(method.wireValue),
              reference: Value(trimmedRef?.isEmpty == true ? null : trimmedRef),
              note: Value(trimmedNote?.isEmpty == true ? null : trimmedNote),
              status: const Value('recorded'),
              voidedAt: const Value(null),
              voidReason: const Value(null),
              idempotencyKey: Value(idempotencyKey),
              createdAt: Value(now),
              updatedAt: Value(now),
            ),
          );

      // 7. Insert allocation row
      await _db.into(_db.paymentAllocationsTable).insert(
            PaymentAllocationsTableCompanion(
              id: Value(allocationId),
              paymentId: Value(paymentId),
              invoiceId: Value(invoiceId),
              amountPaise: Value(amount.paise),
              createdAt: Value(now),
            ),
          );

      // 8. Touch invoice updatedAt so invoice stream queries trigger updates immediately
      await (_db.update(_db.invoicesTable)
            ..where((tbl) => tbl.id.equals(invoiceId)))
          .write(InvoicesTableCompanion(updatedAt: Value(now)));

      return Payment(
        id: paymentId,
        businessId: businessId,
        customerId: customerId ?? invoice.customerId,
        paymentDate: paymentDate,
        amount: amount,
        currencyCode: invoice.currencyCode,
        method: method,
        reference: trimmedRef?.isEmpty == true ? null : trimmedRef,
        note: trimmedNote?.isEmpty == true ? null : trimmedNote,
        status: PaymentStatus.recorded,
        voidedAt: null,
        voidReason: null,
        idempotencyKey: idempotencyKey,
        createdAt: now,
        updatedAt: now,
      );
    });
  }

  @override
  Future<Payment> voidPayment({
    required String paymentId,
    required String reason,
  }) {
    return _db.transaction(() async {
      final existing = await (_db.select(_db.paymentsTable)
            ..where((tbl) => tbl.id.equals(paymentId))
            ..limit(1))
          .getSingleOrNull();

      if (existing == null) {
        throw ValidationFailure(
          message: 'Payment not found: $paymentId',
          code: 'PAYMENT_NOT_FOUND',
        );
      }

      if (existing.status == 'voided') {
        throw const ValidationFailure(
          message: 'Payment is already voided',
          code: 'ALREADY_VOIDED',
        );
      }

      final trimmedReason = reason.trim();
      if (trimmedReason.isEmpty) {
        throw const ValidationFailure(
          message: 'Void reason is required and cannot be blank',
          code: 'MISSING_VOID_REASON',
        );
      }

      final now = DateTime.now().toUtc().millisecondsSinceEpoch;

      // Update payment record
      await (_db.update(_db.paymentsTable)
            ..where((tbl) => tbl.id.equals(paymentId)))
          .write(
        PaymentsTableCompanion(
          status: const Value('voided'),
          voidedAt: Value(now),
          voidReason: Value(trimmedReason),
          updatedAt: Value(now),
        ),
      );

      // Touch associated invoice(s)
      final allocations = await (_db.select(_db.paymentAllocationsTable)
            ..where((tbl) => tbl.paymentId.equals(paymentId)))
          .get();

      for (final alloc in allocations) {
        await (_db.update(_db.invoicesTable)
              ..where((tbl) => tbl.id.equals(alloc.invoiceId)))
            .write(InvoicesTableCompanion(updatedAt: Value(now)));
      }

      return Payment(
        id: existing.id,
        businessId: existing.businessId,
        customerId: existing.customerId,
        paymentDate: AppDate.parseIso(existing.paymentDate),
        amount: Money.fromPaise(existing.amountPaise),
        currencyCode: existing.currencyCode,
        method: PaymentMethod.fromWire(existing.method),
        reference: existing.reference,
        note: existing.note,
        status: PaymentStatus.voided,
        voidedAt: now,
        voidReason: trimmedReason,
        idempotencyKey: existing.idempotencyKey,
        createdAt: existing.createdAt,
        updatedAt: now,
      );
    });
  }

  @override
  Future<Payment?> getPaymentById(String paymentId) async {
    final row = await (_db.select(_db.paymentsTable)
          ..where((tbl) => tbl.id.equals(paymentId))
          ..limit(1))
        .getSingleOrNull();

    if (row == null) return null;
    return _mapRowToEntity(row);
  }

  @override
  Future<List<Payment>> getPaymentsForInvoice(String invoiceId) async {
    final query = _buildInvoicePaymentsQuery(invoiceId);
    final rows = await query.get();
    return rows.map((r) => _mapRowToEntity(r.readTable(_db.paymentsTable))).toList();
  }

  @override
  Stream<List<Payment>> watchPaymentsForInvoice(String invoiceId) {
    final query = _buildInvoicePaymentsQuery(invoiceId);
    return query.watch().map((rows) =>
        rows.map((r) => _mapRowToEntity(r.readTable(_db.paymentsTable))).toList());
  }

  @override
  Future<Money> getActiveAmountPaidForInvoice(String invoiceId) async {
    final paise = await _calculateActivePaidPaise(invoiceId);
    return Money.fromPaise(paise);
  }

  @override
  Stream<Money> watchActiveAmountPaidForInvoice(String invoiceId) {
    final query = _db.select(_db.paymentAllocationsTable).join([
      innerJoin(
        _db.paymentsTable,
        _db.paymentsTable.id.equalsExp(_db.paymentAllocationsTable.paymentId),
      ),
    ])
      ..where(
        _db.paymentAllocationsTable.invoiceId.equals(invoiceId) &
            _db.paymentsTable.voidedAt.isNull(),
      );

    return query.watch().map((rows) {
      var sum = 0;
      for (final row in rows) {
        sum += row.readTable(_db.paymentAllocationsTable).amountPaise;
      }
      return Money.fromPaise(sum);
    });
  }

  @override
  Future<bool> hasAnyPaymentHistory(String invoiceId) async {
    final query = _db.select(_db.paymentAllocationsTable)
      ..where((tbl) => tbl.invoiceId.equals(invoiceId))
      ..limit(1);
    final row = await query.getSingleOrNull();
    return row != null;
  }

  // --- Private Helpers ---

  JoinedSelectStatement<HasResultSet, dynamic> _buildInvoicePaymentsQuery(String invoiceId) {
    return _db.select(_db.paymentAllocationsTable).join([
      innerJoin(
        _db.paymentsTable,
        _db.paymentsTable.id.equalsExp(_db.paymentAllocationsTable.paymentId),
      ),
    ])
      ..where(_db.paymentAllocationsTable.invoiceId.equals(invoiceId))
      ..orderBy([
        OrderingTerm(
          expression: _db.paymentsTable.paymentDate,
          mode: OrderingMode.desc,
        ),
        OrderingTerm(
          expression: _db.paymentsTable.createdAt,
          mode: OrderingMode.desc,
        ),
      ]);
  }

  Future<int> _calculateActivePaidPaise(String invoiceId) async {
    final query = _db.select(_db.paymentAllocationsTable).join([
      innerJoin(
        _db.paymentsTable,
        _db.paymentsTable.id.equalsExp(_db.paymentAllocationsTable.paymentId),
      ),
    ])
      ..where(
        _db.paymentAllocationsTable.invoiceId.equals(invoiceId) &
            _db.paymentsTable.voidedAt.isNull(),
      );

    final rows = await query.get();
    var sum = 0;
    for (final row in rows) {
      sum += row.readTable(_db.paymentAllocationsTable).amountPaise;
    }
    return sum;
  }

  static Payment _mapRowToEntity(PaymentRow row) {
    return Payment(
      id: row.id,
      businessId: row.businessId,
      customerId: row.customerId,
      paymentDate: AppDate.parseIso(row.paymentDate),
      amount: Money.fromPaise(row.amountPaise),
      currencyCode: row.currencyCode,
      method: PaymentMethod.fromWire(row.method),
      reference: row.reference,
      note: row.note,
      status: PaymentStatus.fromWire(row.status),
      voidedAt: row.voidedAt,
      voidReason: row.voidReason,
      idempotencyKey: row.idempotencyKey,
      createdAt: row.createdAt,
      updatedAt: row.updatedAt,
    );
  }
}
