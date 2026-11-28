import 'package:drift/drift.dart';
import 'package:offline_bill/core/dates/app_date.dart';
import 'package:offline_bill/core/money/money.dart';
import 'package:offline_bill/database/app_database.dart';
import 'package:offline_bill/features/customers/domain/customer_statement.dart';
import 'package:offline_bill/features/payments/domain/payment_method.dart';

Stream<List<StatementTransaction>> watchCustomerTransactions(
  AppDatabase db, {
  required String businessId,
  required String customerId,
}) {
  // A payment belongs to the billed customer through its invoice allocation.
  // Read the related rows in a single snapshot and include reversal dates.
  final query = db.customSelect(
    '''
    WITH customer_invoices AS (
      SELECT id, invoice_number, invoice_date, issued_at, created_at,
             grand_total_paise, cancelled_at, cancellation_reason
      FROM invoices
      WHERE business_id = ? AND customer_id = ?
        AND status IN ('issued', 'cancelled')
    )
    SELECT id AS origin_id, id AS invoice_id, invoice_number,
           invoice_date AS transaction_date, COALESCE(issued_at, created_at) AS recorded_at,
           grand_total_paise AS amount_paise, cancelled_at AS reversed_at,
           cancellation_reason AS reversal_reason, NULL AS method, NULL AS reference
    FROM customer_invoices
    UNION ALL
    SELECT a.id, i.id, i.invoice_number, p.payment_date, p.created_at,
           a.amount_paise, p.voided_at, p.void_reason, p.method, p.reference
    FROM customer_invoices i
    JOIN payment_allocations a ON a.invoice_id = i.id
    JOIN payments p ON p.id = a.payment_id
    WHERE p.business_id = ? AND p.status IN ('recorded', 'voided')
    ''',
    variables: [
      Variable(businessId),
      Variable(customerId),
      Variable(businessId)
    ],
    readsFrom: {db.invoicesTable, db.paymentsTable, db.paymentAllocationsTable},
  );
  return query
      .watch()
      .map((rows) => rows.expand(_transactionsFromRow).toList());
}

Iterable<StatementTransaction> _transactionsFromRow(QueryRow row) sync* {
  final id = row.read<String>('origin_id');
  final invoiceId = row.read<String>('invoice_id');
  final number = row.readNullable<String>('invoice_number') ?? invoiceId;
  final amount = Money.fromPaise(row.read<int>('amount_paise'));
  final recordedAt = row.read<int>('recorded_at');
  final methodWire = row.readNullable<String>('method');
  final method = methodWire == null ? null : PaymentMethod.fromWire(methodWire);

  yield StatementTransaction(
    id: id,
    invoiceId: invoiceId,
    invoiceNumber: number,
    date: AppDate.parse(row.read<String>('transaction_date')),
    recordedAt: recordedAt,
    kind: method == null
        ? StatementTransactionKind.invoice
        : StatementTransactionKind.payment,
    amount: amount,
    method: method,
    reference: row.readNullable<String>('reference'),
  );

  final reversedAt = row.readNullable<int>('reversed_at');
  if (reversedAt != null) {
    yield StatementTransaction(
      id: id,
      invoiceId: invoiceId,
      invoiceNumber: number,
      date:
          AppDate.fromDateTime(DateTime.fromMillisecondsSinceEpoch(reversedAt)),
      recordedAt: reversedAt,
      kind: method == null
          ? StatementTransactionKind.cancellation
          : StatementTransactionKind.voidedPayment,
      amount: amount,
      method: method,
      reference: row.readNullable<String>('reference'),
      reversalReason: row.readNullable<String>('reversal_reason'),
    );
  }
}
