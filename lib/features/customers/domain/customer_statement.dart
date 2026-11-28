import 'package:offline_bill/core/dates/app_date.dart';
import 'package:offline_bill/core/money/money.dart';
import 'package:offline_bill/features/payments/domain/payment_method.dart';

enum StatementTransactionKind {
  invoice('Invoice'),
  payment('Payment'),
  voidedPayment('Payment reversal'),
  cancellation('Invoice cancellation');

  const StatementTransactionKind(this.label);
  final String label;
}

class StatementTransaction {
  const StatementTransaction({
    required this.id,
    required this.invoiceId,
    required this.invoiceNumber,
    required this.date,
    required this.recordedAt,
    required this.kind,
    required this.amount,
    this.method,
    this.reference,
    this.reversalReason,
  });

  final String id;
  final String invoiceId;
  final String invoiceNumber;
  final AppDate date;
  final int recordedAt;
  final StatementTransactionKind kind;
  final Money amount;
  final PaymentMethod? method;
  final String? reference;
  final String? reversalReason;

  Money get balanceChange => switch (kind) {
        StatementTransactionKind.invoice ||
        StatementTransactionKind.voidedPayment =>
          amount,
        StatementTransactionKind.payment ||
        StatementTransactionKind.cancellation =>
          Money.zero - amount,
      };

  bool matches(String query) {
    final needle = query.trim().toLowerCase();
    return [invoiceNumber, reference, reversalReason, method?.displayName]
        .whereType<String>()
        .any((value) => value.toLowerCase().contains(needle));
  }
}

class CustomerStatement {
  CustomerStatement(
    List<StatementTransaction> transactions, {
    AppDate? from,
    AppDate? through,
  }) {
    final ordered = [...transactions]..sort((a, b) {
        final dateOrder = a.date.compareTo(b.date);
        if (dateOrder != 0) return dateOrder;
        final timeOrder = a.recordedAt.compareTo(b.recordedAt);
        if (timeOrder != 0) return timeOrder;
        final kindOrder = a.kind.index.compareTo(b.kind.index);
        return kindOrder == 0 ? a.id.compareTo(b.id) : kindOrder;
      });

    var opening = Money.zero;
    var billed = Money.zero;
    var received = Money.zero;
    final periodEntries =
        <({StatementTransaction transaction, Money balance})>[];

    for (final transaction in ordered) {
      final change = transaction.balanceChange;
      if (from != null && transaction.date.isBefore(from)) {
        opening += change;
        continue;
      }
      if (through != null && transaction.date.isAfter(through)) break;

      switch (transaction.kind) {
        case StatementTransactionKind.invoice:
        case StatementTransactionKind.cancellation:
          billed += change;
        case StatementTransactionKind.payment:
        case StatementTransactionKind.voidedPayment:
          received -= change;
      }
      periodEntries.add((
        transaction: transaction,
        balance: opening + billed - received,
      ));
    }

    openingBalance = opening;
    netBilled = billed;
    netReceived = received;
    entries = List.unmodifiable(periodEntries);
  }

  late final Money openingBalance;
  late final Money netBilled;
  late final Money netReceived;
  late final List<({StatementTransaction transaction, Money balance})> entries;
  Money get closingBalance => openingBalance + netBilled - netReceived;
}
