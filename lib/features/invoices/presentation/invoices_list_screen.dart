import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:offline_bill/core/dates/app_date.dart';
import 'package:offline_bill/core/errors/error_copy.dart';
import 'package:offline_bill/features/invoices/application/invoice_providers.dart';
import 'package:offline_bill/features/invoices/domain/invoice.dart';
import 'package:offline_bill/features/invoices/domain/invoice_status.dart';

/// Screen displaying searchable and filterable list of all invoices.
class InvoicesListScreen extends ConsumerStatefulWidget {
  const InvoicesListScreen({super.key});

  @override
  ConsumerState<InvoicesListScreen> createState() => _InvoicesListScreenState();
}

class _InvoicesListScreenState extends ConsumerState<InvoicesListScreen> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _showDateRangePicker(
    BuildContext context,
    InvoiceDateRange currentRange,
  ) async {
    final picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
      initialDateRange: currentRange.from != null && currentRange.to != null
          ? DateTimeRange(
              start: currentRange.from!.toDateTime(),
              end: currentRange.to!.toDateTime(),
            )
          : null,
    );

    if (picked != null) {
      ref.read(invoiceDateRangeFilterProvider.notifier).setRange(
            from: AppDate.fromDateTime(picked.start),
            to: AppDate.fromDateTime(picked.end),
          );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final invoicesAsync = ref.watch(invoicesStreamProvider);
    final statusFilter = ref.watch(invoiceStatusFilterProvider);
    final dateRange = ref.watch(invoiceDateRangeFilterProvider);
    final sortOption = ref.watch(invoiceSortOptionProvider);
    final searchQuery = ref.watch(invoiceSearchQueryProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Invoices'),
        elevation: 0,
        actions: [
          // Date Range Filter Button
          IconButton(
            icon: Badge(
              isLabelVisible: dateRange.isActive,
              child: const Icon(Icons.date_range_outlined),
            ),
            tooltip: 'Filter by date range',
            onPressed: () => _showDateRangePicker(context, dateRange),
          ),
          // Sort Options Menu
          PopupMenuButton<InvoiceSortOption>(
            icon: const Icon(Icons.sort),
            tooltip: 'Sort invoices',
            initialValue: sortOption,
            onSelected: (option) {
              ref.read(invoiceSortOptionProvider.notifier).setSort(option);
            },
            itemBuilder: (context) {
              return InvoiceSortOption.values.map((option) {
                final isSelected = option == sortOption;
                return PopupMenuItem<InvoiceSortOption>(
                  value: option,
                  child: Row(
                    children: [
                      Icon(
                        isSelected ? Icons.check : null,
                        size: 18,
                        color: theme.colorScheme.primary,
                      ),
                      const SizedBox(width: 8),
                      Text(option.displayName),
                    ],
                  ),
                );
              }).toList();
            },
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          ref.read(draftInvoiceNotifierProvider.notifier).reset();
          context.push('/invoices/new');
        },
        icon: const Icon(Icons.add),
        label: const Text('New Invoice'),
      ),
      body: Column(
        children: [
          // Search Bar
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: 'Search by number or customer...',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: searchQuery.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear),
                        tooltip: 'Clear search',
                        onPressed: () {
                          _searchController.clear();
                          ref.read(invoiceSearchQueryProvider.notifier).clear();
                        },
                      )
                    : null,
                isDense: true,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              onChanged: (value) {
                ref.read(invoiceSearchQueryProvider.notifier).setQuery(value);
              },
            ),
          ),

          // Active Date Range Chip (if any)
          if (dateRange.isActive)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 2.0),
              child: Row(
                children: [
                  InputChip(
                    avatar: const Icon(Icons.calendar_today, size: 16),
                    label: Text(
                      '${dateRange.from?.toIsoDate() ?? 'Beginning'} – ${dateRange.to?.toIsoDate() ?? 'Today'}',
                    ),
                    onDeleted: () {
                      ref.read(invoiceDateRangeFilterProvider.notifier).clear();
                    },
                  ),
                ],
              ),
            ),

          // Status Filter Chips
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
            child: Row(
              children: InvoiceStatusFilter.values.map((filter) {
                final isSelected = statusFilter == filter;
                return Padding(
                  padding: const EdgeInsets.only(right: 8.0),
                  child: FilterChip(
                    label: Text(filter.displayName),
                    selected: isSelected,
                    onSelected: (selected) {
                      ref.read(invoiceStatusFilterProvider.notifier).setFilter(
                            selected ? filter : InvoiceStatusFilter.all,
                          );
                    },
                  ),
                );
              }).toList(),
            ),
          ),
          const Divider(height: 1),

          // Invoices List
          Expanded(
            child: invoicesAsync.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (err, stack) => Center(
                child: Padding(
                  padding: const EdgeInsets.all(24.0),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.error_outline, size: 48, color: theme.colorScheme.error),
                      const SizedBox(height: 12),
                      Text('Failed to load invoices', style: theme.textTheme.titleMedium),
                      const SizedBox(height: 8),
                      Text(
                        userFriendlyErrorMessage(
                          err,
                          fallback: 'Could not load your invoices. Please try again.',
                          operation: 'LoadInvoices',
                        ),
                        textAlign: TextAlign.center,
                        style: theme.textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
              ),
              data: (invoices) {
                if (invoices.isEmpty) {
                  return _buildEmptyState(
                    context,
                    searchQuery,
                    statusFilter,
                    dateRange,
                  );
                }

                return ListView.separated(
                  padding: const EdgeInsets.only(bottom: 88, top: 8, left: 16, right: 16),
                  itemCount: invoices.length,
                  separatorBuilder: (context, index) => const SizedBox(height: 8),
                  itemBuilder: (context, index) {
                    final invoice = invoices[index];
                    return _InvoiceCard(
                      invoice: invoice,
                      onTap: () => context.push('/invoices/${invoice.id}'),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState(
    BuildContext context,
    String searchQuery,
    InvoiceStatusFilter statusFilter,
    InvoiceDateRange dateRange,
  ) {
    final theme = Theme.of(context);
    final isFiltered = searchQuery.isNotEmpty ||
        statusFilter != InvoiceStatusFilter.all ||
        dateRange.isActive;

    if (isFiltered) {
      return Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(32.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.filter_alt_off_outlined, size: 56, color: theme.colorScheme.outline),
              const SizedBox(height: 16),
              Text('No matching invoices', style: theme.textTheme.titleMedium),
              const SizedBox(height: 8),
              Text(
                'No invoices matched your search and filter criteria.',
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 20),
              OutlinedButton.icon(
                onPressed: () {
                  _searchController.clear();
                  ref.read(invoiceSearchQueryProvider.notifier).clear();
                  ref.read(invoiceStatusFilterProvider.notifier).clear();
                  ref.read(invoiceDateRangeFilterProvider.notifier).clear();
                },
                icon: const Icon(Icons.clear),
                label: const Text('Clear Filters'),
              ),
            ],
          ),
        ),
      );
    }

    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(32.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.receipt_long_outlined, size: 64, color: theme.colorScheme.outline),
            const SizedBox(height: 16),
            Text('No invoices yet', style: theme.textTheme.titleMedium),
            const SizedBox(height: 8),
            Text(
              'Create professional invoices, apply discounts, itemize services, and track payments offline.',
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 24),
            FilledButton.icon(
              onPressed: () {
                ref.read(draftInvoiceNotifierProvider.notifier).reset();
                context.push('/invoices/new');
              },
              icon: const Icon(Icons.add),
              label: const Text('Create First Invoice'),
            ),
          ],
        ),
      ),
    );
  }
}

class _InvoiceCard extends StatelessWidget {
  const _InvoiceCard({
    required this.invoice,
    required this.onTap,
  });

  final Invoice invoice;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: theme.colorScheme.outlineVariant),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Row 1: Invoice number / Draft tag + Date
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    flex: 3,
                    child: Text(
                      invoice.isDraft ? 'DRAFT' : (invoice.invoiceNumber ?? 'INV'),
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                        letterSpacing: 0.5,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Flexible(
                    flex: 2,
                    child: Text(
                      invoice.invoiceDate.toIsoDate(),
                      textAlign: TextAlign.end,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),

              // Row 2: Customer Name
              Text(
                invoice.customerNameSnapshot.isNotEmpty
                    ? invoice.customerNameSnapshot
                    : 'Unnamed Customer',
                style: theme.textTheme.bodyLarge?.copyWith(
                  fontWeight: FontWeight.w500,
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 12),

              // Row 3: Grand Total + Status Badge
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Expanded(
                    child: Text(
                      invoice.grandTotal.format(),
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: theme.colorScheme.primary,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  _StatusChip(status: invoice.status),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _StatusChip extends StatelessWidget {
  const _StatusChip({required this.status});

  final InvoiceStatus status;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    Color bg;
    Color fg;

    switch (status) {
      case InvoiceStatus.draft:
        bg = theme.colorScheme.surfaceContainerHighest;
        fg = theme.colorScheme.onSurfaceVariant;
      case InvoiceStatus.issued:
        bg = theme.colorScheme.primaryContainer;
        fg = theme.colorScheme.onPrimaryContainer;
      case InvoiceStatus.cancelled:
        bg = theme.colorScheme.errorContainer;
        fg = theme.colorScheme.onErrorContainer;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        status.displayName,
        style: theme.textTheme.labelSmall?.copyWith(
          color: fg,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}
