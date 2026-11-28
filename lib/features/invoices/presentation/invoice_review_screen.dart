import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:offline_bill/core/errors/error_copy.dart';
import 'package:offline_bill/core/errors/app_failure.dart';
import 'package:offline_bill/core/ids/id_generator.dart';
import 'package:offline_bill/features/business_profile/application/business_profile_providers.dart';
import 'package:offline_bill/features/invoices/application/invoice_providers.dart';
import 'package:offline_bill/features/invoices/domain/gst.dart';
import 'package:offline_bill/features/invoices/domain/invoice.dart';
import 'package:offline_bill/features/invoices/domain/invoice_item.dart';
import 'package:offline_bill/features/invoices/domain/invoice_status.dart';

/// Screen for reviewing an invoice draft prior to final issuance.
class InvoiceReviewScreen extends ConsumerStatefulWidget {
  const InvoiceReviewScreen({super.key});

  @override
  ConsumerState<InvoiceReviewScreen> createState() => _InvoiceReviewScreenState();
}

class _InvoiceReviewScreenState extends ConsumerState<InvoiceReviewScreen> {
  bool _isIssuing = false;

  Future<void> _issueInvoice() async {
    final profile = ref.read(businessProfileStreamProvider).value;
    final draftState = ref.read(draftInvoiceNotifierProvider);

    if (profile == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Business profile not found.')),
      );
      return;
    }

    if (draftState.taxMode != 'none') {
      try {
        validateGstInvoice(
          sellerGstin: profile.gstin,
          customerGstin: draftState.customerGstin,
          placeOfSupply: draftState.placeOfSupplyCode,
        );
      } on ValidationFailure catch (error) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(error.message)),
        );
        return;
      }
    }

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Issue Invoice?'),
        content: const Text(
          'Once issued, this invoice is assigned a permanent, monotonic invoice number and its financial snapshots become immutable. Are you sure you want to proceed?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Issue'),
          ),
        ],
      ),
    );

    if (confirmed != true || !mounted) return;

    setState(() => _isIssuing = true);
    final now = DateTime.now().toUtc().millisecondsSinceEpoch;
    final draftId = draftState.draftId ?? const UuidGenerator().newId();

    try {
      final repository = ref.read(invoiceRepositoryProvider);

      // Save draft first to ensure database has the latest changes
      final items = [
        for (final line in draftState.calculation.lines)
          InvoiceItem.fromCalculatedLine(
            id: line.id,
            invoiceId: draftId,
            line: line,
            now: now,
          ),
      ];

      final draftInvoice = Invoice(
        id: draftId,
        businessId: profile.id,
        customerId: draftState.customerId,
        correctsInvoiceId: draftState.correctsInvoiceId,
        status: InvoiceStatus.draft,
        invoiceDate: draftState.invoiceDate,
        dueDate: draftState.dueDate,
        currencyCode: profile.currencyCode,
        sellerNameSnapshot: profile.businessName,
        customerNameSnapshot: draftState.customerName,
        customerPhoneSnapshot: draftState.customerPhone,
        customerEmailSnapshot: draftState.customerEmail,
        customerAddressSnapshot: draftState.customerAddress,
        taxMode: draftState.taxMode,
        placeOfSupplyCode: draftState.placeOfSupplyCode,
        sellerGstinSnapshot: draftState.taxMode == 'none' ? null : profile.gstin,
        customerGstinSnapshot: draftState.customerGstin?.isNotEmpty == true
            ? draftState.customerGstin
            : null,
        signatureImageSnapshot: profile.signatureImage,
        termsSnapshot: profile.defaultTerms,
        items: items,
        charges: draftState.charges,
        subtotal: draftState.calculation.subtotal,
        itemDiscountTotal: draftState.calculation.itemDiscountTotal,
        invoiceDiscountInput: draftState.invoiceDiscount,
        invoiceDiscount: draftState.calculation.invoiceDiscount,
        chargesTotal: draftState.calculation.chargesTotal,
        taxTotal: draftState.calculation.taxTotal,
        roundingAdjustment: draftState.calculation.roundingAdjustment,
        grandTotal: draftState.calculation.grandTotal,
        createdAt: now,
        updatedAt: now,
      );

      await repository.saveDraft(draftInvoice);

      // Issue invoice atomically
      final issued = await repository.issueInvoice(
        draftId: draftId,
        sellerProfile: profile,
      );

      ref.read(draftInvoiceNotifierProvider.notifier).reset();

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Invoice ${issued.invoiceNumber} issued successfully!')),
        );
        // Replace current screen with details
        context.go('/invoices/${issued.id}');
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              userFriendlyErrorMessage(
                e,
                fallback: 'Could not issue invoice. Please review details and try again.',
                operation: 'IssueInvoice',
              ),
            ),
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isIssuing = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    ref.watch(businessProfileStreamProvider);
    final theme = Theme.of(context);
    final profile = ref.watch(businessProfileStreamProvider).value;
    final draft = ref.watch(draftInvoiceNotifierProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Review Invoice'),
      ),
      bottomNavigationBar: SafeArea(
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: theme.colorScheme.surface,
            border: Border(top: BorderSide(color: theme.colorScheme.outlineVariant)),
          ),
          child: FilledButton.icon(
            onPressed: _isIssuing ? null : _issueInvoice,
            icon: _isIssuing
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                  )
                : const Icon(Icons.check_circle_outline),
            label: Text(_isIssuing ? 'Issuing...' : 'Issue Invoice (${draft.calculation.grandTotal.format()})'),
            style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(50)),
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Business & Customer Card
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
                    Text('Seller', style: theme.textTheme.labelMedium?.copyWith(color: theme.colorScheme.primary)),
                    Text(profile?.businessName ?? 'Business Name',
                        style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
                    if (profile?.phone != null && profile!.phone!.isNotEmpty) Text(profile.phone!),
                    if (profile?.email != null && profile!.email!.isNotEmpty) Text(profile.email!),
                    const Divider(height: 24),
                    Text('Bill To', style: theme.textTheme.labelMedium?.copyWith(color: theme.colorScheme.primary)),
                    Text(draft.customerName,
                        style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
                    if (draft.customerPhone != null && draft.customerPhone!.isNotEmpty) Text(draft.customerPhone!),
                    if (draft.customerEmail != null && draft.customerEmail!.isNotEmpty) Text(draft.customerEmail!),
                    if (draft.customerAddress != null && draft.customerAddress!.isNotEmpty)
                      Text(draft.customerAddress!),
                    const Divider(height: 24),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('Invoice Date: ${draft.invoiceDate.toIsoDate()}'),
                        if (draft.dueDate != null) Text('Due Date: ${draft.dueDate!.toIsoDate()}'),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Itemized Breakdown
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
                    Text('Line Items', style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
                    const SizedBox(height: 12),
                    if (draft.taxMode != 'none') ...[
                      for (final component in gstComponents(
                        profile?.gstin,
                        draft.placeOfSupplyCode,
                        draft.calculation.taxTotal,
                      ).entries)
                        Text('${component.key}${draft.taxMode == 'inclusive' ? ' included' : ''}  ${component.value.format()}'),
                      const SizedBox(height: 8),
                    ],
                    for (final line in draft.calculation.lines) ...[
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 4),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(line.name, style: const TextStyle(fontWeight: FontWeight.w600)),
                                  Text(
                                    '${line.quantity} ${line.unitLabel} × ${line.unitPrice.format()}',
                                    style: theme.textTheme.bodySmall,
                                  ),
                                ],
                              ),
                            ),
                            Text(line.lineTotal.format(), style: const TextStyle(fontWeight: FontWeight.bold)),
                          ],
                        ),
                      ),
                      const Divider(height: 12),
                    ],
                    if (draft.charges.isNotEmpty) ...[
                      const SizedBox(height: 8),
                      Text('Charges', style: theme.textTheme.labelLarge?.copyWith(fontWeight: FontWeight.bold)),
                      for (final charge in draft.charges)
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 2),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(charge.label),
                              Text(charge.amount.format(), style: const TextStyle(fontWeight: FontWeight.w500)),
                            ],
                          ),
                        ),
                      const Divider(height: 16),
                    ],
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('Grand Total', style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
                        Text(
                          draft.calculation.grandTotal.format(),
                          style: theme.textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.bold,
                            color: theme.colorScheme.primary,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
