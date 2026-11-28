import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:offline_bill/core/errors/error_copy.dart';
import 'package:offline_bill/core/money/money.dart';
import 'package:offline_bill/features/invoices/application/invoice_providers.dart';
import 'package:offline_bill/features/invoices/domain/invoice.dart';
import 'package:offline_bill/features/invoices/domain/gst.dart';
import 'package:offline_bill/features/invoices/domain/invoice_status.dart';

/// Screen displaying the full details, itemized lines, and lifecycle actions of an invoice.
class InvoiceDetailScreen extends ConsumerStatefulWidget {
  const InvoiceDetailScreen({
    super.key,
    required this.invoiceId,
  });

  final String invoiceId;

  @override
  ConsumerState<InvoiceDetailScreen> createState() => _InvoiceDetailScreenState();
}

class _InvoiceDetailScreenState extends ConsumerState<InvoiceDetailScreen> {
  Future<void> _cancelInvoiceDialog(Invoice invoice) async {
    final reasonController = TextEditingController();

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Cancel Invoice?'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Cancelling invoice ${invoice.invoiceNumber} permanently marks it as cancelled. The invoice number remains reserved and an audit record is preserved.',
              style: const TextStyle(fontSize: 14),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: reasonController,
              decoration: const InputDecoration(
                labelText: 'Cancellation Reason *',
                hintText: 'e.g. Client cancelled agreement, Billing error',
                border: OutlineInputBorder(),
              ),
              maxLines: 2,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Keep Invoice'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(context).colorScheme.error,
            ),
            onPressed: () {
              if (reasonController.text.trim().isNotEmpty) {
                Navigator.pop(ctx, true);
              }
            },
            child: const Text('Confirm Cancellation'),
          ),
        ],
      ),
    );

    if (confirmed == true && mounted) {
      try {
        await ref.read(invoiceRepositoryProvider).cancelInvoice(
              id: invoice.id,
              reason: reasonController.text.trim(),
            );
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Invoice cancelled.')),
          );
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                userFriendlyErrorMessage(
                  e,
                  fallback: 'Could not cancel invoice. Please try again.',
                  operation: 'CancelInvoice',
                ),
              ),
            ),
          );
        }
      }
    }
  }

  Future<void> _deleteDraftDialog(Invoice invoice) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete Draft?'),
        content: const Text(
          'Are you sure you want to delete this draft invoice? This action cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(context).colorScheme.error,
            ),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirmed == true && mounted) {
      try {
        await ref.read(invoiceRepositoryProvider).deleteDraft(invoice.id);
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Draft deleted.')),
          );
          context.pop();
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                userFriendlyErrorMessage(
                  e,
                  fallback: 'Could not delete draft. Please try again.',
                  operation: 'DeleteDraft',
                ),
              ),
            ),
          );
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final invoiceAsync = ref.watch(invoiceByIdProvider(widget.invoiceId));

    return Scaffold(
      appBar: AppBar(
        title: Text(
          invoiceAsync.value?.isDraft == true
              ? 'Draft Details'
              : (invoiceAsync.value?.invoiceNumber ?? 'Invoice Details'),
        ),
        actions: [
          if (invoiceAsync.value != null)
            IconButton(
              icon: const Icon(Icons.picture_as_pdf_outlined),
              tooltip: 'View PDF',
              onPressed: () => context.push('/invoices/${widget.invoiceId}/pdf'),
            ),
        ],
      ),
      body: invoiceAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, stack) => Center(
          child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: Text(
              userFriendlyErrorMessage(
                err,
                fallback: 'Could not load invoice details. Please try again.',
                operation: 'LoadInvoiceDetail',
              ),
              textAlign: TextAlign.center,
            ),
          ),
        ),
        data: (invoice) {
          if (invoice == null) {
            return const Center(child: Text('Invoice not found.'));
          }

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Cancellation Banner (if cancelled)
                if (invoice.isCancelled) ...[
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: theme.colorScheme.errorContainer,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(
                              Icons.cancel_outlined,
                              color: theme.colorScheme.onErrorContainer,
                              size: 20,
                            ),
                            const SizedBox(width: 8),
                            Text(
                              'Invoice Cancelled',
                              style: theme.textTheme.titleSmall?.copyWith(
                                color: theme.colorScheme.onErrorContainer,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Reason: ${invoice.cancellationReason ?? 'Not specified'}',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: theme.colorScheme.onErrorContainer,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                ],

                // Top Status Header Card
                Card(
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                    side: BorderSide(color: theme.colorScheme.outlineVariant),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              invoice.isDraft ? 'DRAFT' : (invoice.invoiceNumber ?? 'INV'),
                              style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Date: ${invoice.invoiceDate.toIsoDate()}',
                              style: theme.textTheme.bodySmall,
                            ),
                            if (invoice.dueDate != null)
                              Text(
                                'Due: ${invoice.dueDate!.toIsoDate()}',
                                style: theme.textTheme.bodySmall,
                              ),
                          ],
                        ),
                        _StatusBadge(status: invoice.status),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),

                // Parties Card (Seller and Buyer snapshots)
                Card(
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                    side: BorderSide(color: theme.colorScheme.outlineVariant),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Seller (Snapshot)',
                          style: theme.textTheme.labelMedium?.copyWith(color: theme.colorScheme.primary),
                        ),
                        Text(
                          invoice.sellerNameSnapshot.isNotEmpty
                              ? invoice.sellerNameSnapshot
                              : 'Business Name',
                          style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.bold),
                        ),
                        if (invoice.sellerPhoneSnapshot != null) Text(invoice.sellerPhoneSnapshot!),
                        if (invoice.sellerEmailSnapshot != null) Text(invoice.sellerEmailSnapshot!),
                        if (invoice.sellerAddressSnapshot != null) Text(invoice.sellerAddressSnapshot!),
                        const Divider(height: 20),
                        Text(
                          'Customer (Snapshot)',
                          style: theme.textTheme.labelMedium?.copyWith(color: theme.colorScheme.primary),
                        ),
                        Text(
                          invoice.customerNameSnapshot,
                          style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.bold),
                        ),
                        if (invoice.customerPhoneSnapshot != null) Text(invoice.customerPhoneSnapshot!),
                        if (invoice.customerEmailSnapshot != null) Text(invoice.customerEmailSnapshot!),
                        if (invoice.customerAddressSnapshot != null) Text(invoice.customerAddressSnapshot!),
                        if (invoice.taxMode != 'none' && invoice.customerGstinSnapshot != null)
                          Text('GSTIN: ${invoice.customerGstinSnapshot}'),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),

                // Line Items Breakdown
                Card(
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                    side: BorderSide(color: theme.colorScheme.outlineVariant),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Line Items (${invoice.items.length})',
                          style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 12),
                        for (final item in invoice.items) ...[
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(item.nameSnapshot, style: const TextStyle(fontWeight: FontWeight.w600)),
                                    if (item.descriptionSnapshot != null &&
                                        item.descriptionSnapshot!.isNotEmpty)
                                      Text(item.descriptionSnapshot!, style: theme.textTheme.bodySmall),
                                    Text(
                                      '${item.quantity} ${item.unitLabelSnapshot} × ${item.unitPrice.format()}',
                                      style: theme.textTheme.bodySmall?.copyWith(
                                        color: theme.colorScheme.onSurfaceVariant,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              Text(item.lineTotal.format(), style: const TextStyle(fontWeight: FontWeight.bold)),
                            ],
                          ),
                          const Divider(height: 16),
                        ],

                        // Financial totals
                        _DetailRow(label: 'Subtotal', amount: invoice.subtotal.format()),
                        if (invoice.taxMode != 'none')
                          for (final component in gstComponents(
                            invoice.sellerGstinSnapshot,
                            invoice.placeOfSupplyCode,
                            invoice.taxTotal,
                          ).entries)
                            _DetailRow(
                              label: invoice.taxMode == 'inclusive'
                                  ? '${component.key} included'
                                  : component.key,
                              amount: component.value.format(),
                            ),
                        if (invoice.itemDiscountTotal > Money.zero)
                          _DetailRow(
                            label: 'Item Discounts',
                            amount: '- ${invoice.itemDiscountTotal.format()}',
                            isNegative: true,
                          ),
                        if (invoice.invoiceDiscount > Money.zero)
                          _DetailRow(
                            label: 'Invoice Discount',
                            amount: '- ${invoice.invoiceDiscount.format()}',
                            isNegative: true,
                          ),
                        if (invoice.chargesTotal > Money.zero)
                          _DetailRow(
                            label: 'Additional Charges',
                            amount: '+ ${invoice.chargesTotal.format()}',
                          ),
                        const Divider(height: 16),
                        _DetailRow(
                          label: 'Grand Total',
                          amount: invoice.grandTotal.format(),
                          isBold: true,
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),

                // Lifecycle Actions
                if (invoice.isDraft) ...[
                  FilledButton.icon(
                    onPressed: () {
                      ref.read(draftInvoiceNotifierProvider.notifier).loadFromInvoice(invoice);
                      context.push('/invoices/review');
                    },
                    icon: const Icon(Icons.check_circle_outline),
                    label: const Text('Review & Issue'),
                  ),
                  const SizedBox(height: 8),
                  OutlinedButton.icon(
                    onPressed: () {
                      ref.read(draftInvoiceNotifierProvider.notifier).loadFromInvoice(invoice);
                      context.push('/invoices/${invoice.id}/edit');
                    },
                    icon: const Icon(Icons.edit_outlined),
                    label: const Text('Edit Draft'),
                  ),
                  const SizedBox(height: 8),
                  OutlinedButton.icon(
                    onPressed: () => context.push('/invoices/${invoice.id}/pdf'),
                    icon: const Icon(Icons.picture_as_pdf_outlined),
                    label: const Text('Preview PDF'),
                  ),
                  const SizedBox(height: 8),
                  TextButton.icon(
                    style: TextButton.styleFrom(foregroundColor: theme.colorScheme.error),
                    onPressed: () => _deleteDraftDialog(invoice),
                    icon: const Icon(Icons.delete_outline),
                    label: const Text('Delete Draft'),
                  ),
                ] else if (invoice.isCancelled) ...[
                  FilledButton.icon(
                    onPressed: () => context.push('/invoices/${invoice.id}/pdf'),
                    icon: const Icon(Icons.picture_as_pdf_outlined),
                    label: const Text('View / Share PDF'),
                  ),
                  const SizedBox(height: 8),
                  FilledButton.tonalIcon(
                    onPressed: () {
                      ref.read(draftInvoiceNotifierProvider.notifier).loadForReplacement(invoice);
                      context.push('/invoices/new');
                    },
                    icon: const Icon(Icons.replay_outlined),
                    label: const Text('Create Replacement Invoice'),
                  ),
                ] else ...[
                  // Issued Invoice Actions
                  FilledButton.icon(
                    onPressed: () => context.push('/invoices/${invoice.id}/pdf'),
                    icon: const Icon(Icons.picture_as_pdf_outlined),
                    label: const Text('View / Share PDF'),
                  ),
                  const SizedBox(height: 8),
                  OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(foregroundColor: theme.colorScheme.error),
                    onPressed: () => _cancelInvoiceDialog(invoice),
                    icon: const Icon(Icons.cancel_outlined),
                    label: const Text('Cancel Invoice'),
                  ),
                ],
              ],
            ),
          );
        },
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  const _DetailRow({
    required this.label,
    required this.amount,
    this.isNegative = false,
    this.isBold = false,
  });

  final String label;
  final String amount;
  final bool isNegative;
  final bool isBold;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: isBold
                ? theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)
                : theme.textTheme.bodyMedium,
          ),
          Text(
            amount,
            style: isBold
                ? theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: theme.colorScheme.primary,
                  )
                : theme.textTheme.bodyMedium?.copyWith(
                    color: isNegative ? theme.colorScheme.error : null,
                  ),
          ),
        ],
      ),
    );
  }
}

class _StatusBadge extends StatelessWidget {
  const _StatusBadge({required this.status});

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
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(8)),
      child: Text(
        status.displayName,
        style: TextStyle(color: fg, fontWeight: FontWeight.bold, fontSize: 13),
      ),
    );
  }
}
