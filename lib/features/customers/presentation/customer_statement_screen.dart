import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:offline_bill/core/dates/app_date.dart';
import 'package:offline_bill/core/errors/error_copy.dart';
import 'package:offline_bill/core/money/money.dart';
import 'package:offline_bill/features/business_profile/application/business_profile_providers.dart';
import 'package:offline_bill/features/customers/application/customer_providers.dart';
import 'package:offline_bill/features/customers/application/customer_statement_provider.dart';
import 'package:offline_bill/features/customers/domain/customer.dart';
import 'package:offline_bill/features/customers/domain/customer_statement.dart';
import 'package:offline_bill/features/payments/domain/payment_method.dart';

class CustomerStatementScreen extends ConsumerStatefulWidget {
  const CustomerStatementScreen({super.key, required this.customerId});

  final String customerId;

  @override
  ConsumerState<CustomerStatementScreen> createState() =>
      _CustomerStatementScreenState();
}

class _CustomerStatementScreenState
    extends ConsumerState<CustomerStatementScreen> {
  final _searchController = TextEditingController();
  DateTimeRange? _range;
  StatementTransactionKind? _kind;
  PaymentMethod? _method;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _selectDates() async {
    final result = await showDateRangePicker(
      context: context,
      firstDate: DateTime(1900),
      lastDate: DateTime(2100, 12, 31),
      initialDateRange: _range,
    );
    if (mounted && result != null) setState(() => _range = result);
  }

  @override
  Widget build(BuildContext context) {
    final customerAsync = ref.watch(customerByIdProvider(widget.customerId));
    final profileAsync = ref.watch(businessProfileStreamProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Customer statement')),
      body: customerAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stack) => _loadError(
          error,
          () => ref.invalidate(customerByIdProvider(widget.customerId)),
        ),
        data: (customer) => profileAsync.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (error, stack) => _loadError(
            error,
            () => ref.invalidate(businessProfileStreamProvider),
          ),
          data: (profile) {
            if (customer == null ||
                profile == null ||
                customer.businessId != profile.id) {
              return const Center(child: Text('Customer not found.'));
            }
            return _statementFor(customer);
          },
        ),
      ),
    );
  }

  Widget _statementFor(Customer customer) {
    final provider = customerTransactionsProvider((
      businessId: customer.businessId,
      customerId: customer.id,
    ));
    return ref.watch(provider).when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (error, stack) =>
              _loadError(error, () => ref.invalidate(provider)),
          data: (transactions) {
            final range = _range;
            final statement = CustomerStatement(
              transactions,
              from: range == null ? null : AppDate.fromDateTime(range.start),
              through: range == null ? null : AppDate.fromDateTime(range.end),
            );
            final visible = statement.entries.where((entry) {
              final transaction = entry.transaction;
              return (_kind == null || transaction.kind == _kind) &&
                  (_method == null || transaction.method == _method) &&
                  transaction.matches(_searchController.text);
            }).toList();

            return ListView.builder(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
              itemCount: visible.isEmpty ? 2 : visible.length + 1,
              itemBuilder: (context, index) {
                if (index == 0) return _header(customer, statement);
                if (visible.isEmpty) {
                  return const Padding(
                    padding: EdgeInsets.symmetric(vertical: 24),
                    child: Center(
                        child: Text('No transactions match these filters.')),
                  );
                }
                final entry = visible[index - 1];
                return _transactionTile(entry.transaction, entry.balance);
              },
            );
          },
        );
  }

  Widget _header(Customer customer, CustomerStatement statement) {
    final range = _range;
    final localizations = MaterialLocalizations.of(context);
    final style = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(customer.displayName, style: style.headlineSmall),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          children: [
            OutlinedButton.icon(
              onPressed: _selectDates,
              icon: const Icon(Icons.date_range_outlined),
              label: Text(range == null
                  ? 'Select date range'
                  : '${localizations.formatCompactDate(range.start)} – ${localizations.formatCompactDate(range.end)}'),
            ),
            if (range != null)
              TextButton(
                onPressed: () => setState(() => _range = null),
                child: const Text('All dates'),
              ),
          ],
        ),
        const SizedBox(height: 8),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text('Period totals', style: style.titleMedium),
                const SizedBox(height: 6),
                _total('Opening balance', statement.openingBalance),
                _total('Net invoiced', statement.netBilled),
                _total('Net received', statement.netReceived),
                const Divider(),
                _total('Closing balance', statement.closingBalance),
                if (_kind != null ||
                    _method != null ||
                    _searchController.text.trim().isNotEmpty)
                  Text('Totals include all transactions in the date range.',
                      style: style.bodySmall),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        Text('Filter transactions', style: style.titleMedium),
        const SizedBox(height: 8),
        DropdownButtonFormField<StatementTransactionKind>(
          initialValue: _kind,
          isExpanded: true,
          decoration: const InputDecoration(
            labelText: 'Transaction type',
            border: OutlineInputBorder(),
          ),
          items: [
            const DropdownMenuItem(
                value: null, child: Text('All transactions')),
            for (final kind in StatementTransactionKind.values)
              DropdownMenuItem(value: kind, child: Text(kind.label)),
          ],
          onChanged: (kind) => setState(() => _kind = kind),
        ),
        const SizedBox(height: 8),
        DropdownButtonFormField<PaymentMethod>(
          initialValue: _method,
          isExpanded: true,
          decoration: const InputDecoration(
            labelText: 'Payment method',
            border: OutlineInputBorder(),
          ),
          items: [
            const DropdownMenuItem(value: null, child: Text('Any method')),
            for (final method in PaymentMethod.values)
              DropdownMenuItem(value: method, child: Text(method.displayName)),
          ],
          onChanged: (method) => setState(() => _method = method),
        ),
        const SizedBox(height: 8),
        TextField(
          controller: _searchController,
          onChanged: (_) => setState(() {}),
          decoration: InputDecoration(
            labelText: 'Invoice number or reference',
            prefixIcon: const Icon(Icons.search),
            border: const OutlineInputBorder(),
            suffixIcon: _searchController.text.isEmpty
                ? null
                : IconButton(
                    tooltip: 'Clear search',
                    onPressed: () => setState(_searchController.clear),
                    icon: const Icon(Icons.clear),
                  ),
          ),
        ),
        const SizedBox(height: 12),
      ],
    );
  }

  Widget _total(String label, Money value) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 3),
        child: Row(
          children: [
            Expanded(child: Text(label)),
            const SizedBox(width: 12),
            Flexible(child: Text(value.format(), textAlign: TextAlign.end)),
          ],
        ),
      );

  Widget _transactionTile(StatementTransaction transaction, Money balance) {
    final amount = transaction.balanceChange;
    final info = [
      transaction.date.toIsoDate(),
      if (transaction.method != null) transaction.method!.displayName,
      if (transaction.reference?.isNotEmpty == true) transaction.reference!,
      if (transaction.reversalReason?.isNotEmpty == true)
        transaction.reversalReason!,
    ].join(' · ');
    return Card(
      child: ListTile(
        title: Text('${transaction.kind.label} · ${transaction.invoiceNumber}'),
        subtitle: Text('$info\n'
            '${amount.isPositive ? '+' : ''}${amount.format()} · Balance ${balance.format()}'),
        onTap: () => context
            .push('/invoices/${Uri.encodeComponent(transaction.invoiceId)}'),
      ),
    );
  }

  Widget _loadError(Object error, VoidCallback retry) => Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                userFriendlyErrorMessage(
                  error,
                  fallback: 'Could not load the customer statement.',
                  operation: 'LoadCustomerStatement',
                ),
                textAlign: TextAlign.center,
              ),
              TextButton(onPressed: retry, child: const Text('Retry')),
            ],
          ),
        ),
      );
}
