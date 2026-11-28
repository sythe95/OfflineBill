import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pdf/pdf.dart';
import 'package:printing/printing.dart';
import 'package:offline_bill/core/errors/error_copy.dart';
import 'package:offline_bill/features/business_profile/application/business_profile_providers.dart';
import 'package:offline_bill/features/invoices/application/invoice_providers.dart';
import 'package:offline_bill/features/settings/application/settings_providers.dart';
import 'package:offline_bill/features/settings/domain/app_settings.dart';
import 'package:offline_bill/shared/pdf/pdf_filename_helper.dart';
import 'package:offline_bill/shared/pdf/pdf_providers.dart';

/// Screen displaying interactive PDF preview with native sharing, printing actions,
/// and live invoice template switching.
class InvoicePdfPreviewScreen extends ConsumerStatefulWidget {
  const InvoicePdfPreviewScreen({
    super.key,
    required this.invoiceId,
  });

  final String invoiceId;

  @override
  ConsumerState<InvoicePdfPreviewScreen> createState() =>
      _InvoicePdfPreviewScreenState();
}
class _InvoicePdfPreviewScreenState
    extends ConsumerState<InvoicePdfPreviewScreen> {
  InvoiceTemplate? _selectedTemplate;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final invoiceAsync = ref.watch(invoiceByIdProvider(widget.invoiceId));
    final profileAsync = ref.watch(businessProfileStreamProvider);
    final defaultTemplate = ref.watch(invoiceTemplateNotifierProvider);
    final activeTemplate = _selectedTemplate ?? defaultTemplate;
    final pdfService = ref.watch(invoicePdfServiceProvider);

    return invoiceAsync.when(
      loading: () => Scaffold(
        appBar: AppBar(title: const Text('Loading Document...')),
        body: const Center(child: CircularProgressIndicator()),
      ),
      error: (err, stack) => Scaffold(
        appBar: AppBar(title: const Text('Document Error')),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.error_outline,
                    size: 48, color: theme.colorScheme.error),
                const SizedBox(height: 12),
                Text(
                  userFriendlyErrorMessage(
                    err,
                    fallback: 'Failed to load invoice. Please try again.',
                    operation: 'LoadInvoicePdf',
                  ),
                  style: theme.textTheme.bodyLarge,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 16),
                FilledButton(
                  onPressed: () =>
                      ref.refresh(invoiceByIdProvider(widget.invoiceId)),
                  child: const Text('Retry'),
                ),
              ],
            ),
          ),
        ),
      ),
      data: (invoice) {
        if (invoice == null) {
          return Scaffold(
            appBar: AppBar(title: const Text('Not Found')),
            body: const Center(child: Text('Invoice document not found.')),
          );
        }

        final filename = PdfFilenameHelper.sanitizeInvoiceFilename(
          invoice.invoiceNumber,
          fallbackId: invoice.id,
        );

        final title = invoice.isDraft
            ? 'Draft Preview'
            : (invoice.invoiceNumber != null
                ? 'Invoice ${invoice.invoiceNumber}'
                : 'Invoice Preview');

        return Scaffold(
          appBar: AppBar(
            title: Text(title),
            actions: [
              PopupMenuButton<InvoiceTemplate>(
                icon: const Icon(Icons.style_outlined),
                tooltip: 'Choose Template (${activeTemplate.displayName})',
                initialValue: activeTemplate,
                onSelected: (template) {
                  setState(() => _selectedTemplate = template);
                },
                itemBuilder: (context) {
                  return InvoiceTemplate.values.map((template) {
                    final isCurrent = template == activeTemplate;
                    return PopupMenuItem<InvoiceTemplate>(
                      value: template,
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  template.displayName,
                                  style: TextStyle(
                                    fontWeight: isCurrent
                                        ? FontWeight.bold
                                        : FontWeight.normal,
                                    color: isCurrent
                                        ? theme.colorScheme.primary
                                        : null,
                                  ),
                                ),
                                Text(
                                  template.description,
                                  style: theme.textTheme.bodySmall?.copyWith(
                                    fontSize: 10,
                                    color: theme.colorScheme.onSurfaceVariant,
                                  ),
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ],
                            ),
                          ),
                          if (isCurrent) ...[
                            const SizedBox(width: 8),
                            Icon(Icons.check,
                                size: 18, color: theme.colorScheme.primary),
                          ],
                        ],
                      ),
                    );
                  }).toList();
                },
              ),
              IconButton(
                tooltip: 'Print Invoice',
                icon: const Icon(Icons.print_outlined),
                onPressed: () async {
                  try {
                    final bytes = await pdfService.generateInvoicePdf(
                      invoice: invoice,
                      businessProfile: profileAsync.value,
                      template: activeTemplate,
                    );
                    await ref.read(shareServiceProvider).printPdf(
                          bytes: bytes,
                          name: filename,
                        );
                  } catch (e) {
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            userFriendlyErrorMessage(
                              e,
                              fallback:
                                  'Could not print this invoice. Please try again.',
                              operation: 'PrintInvoicePdf',
                            ),
                          ),
                        ),
                      );
                    }
                  }
                },
              ),
              IconButton(
                tooltip: 'Share Invoice',
                icon: const Icon(Icons.share_outlined),
                onPressed: () async {
                  try {
                    final bytes = await pdfService.generateInvoicePdf(
                      invoice: invoice,
                      businessProfile: profileAsync.value,
                      template: activeTemplate,
                    );
                    await ref.read(shareServiceProvider).sharePdf(
                          bytes: bytes,
                          filename: filename,
                          subject: invoice.invoiceNumber != null
                              ? 'Invoice ${invoice.invoiceNumber}'
                              : 'Draft Invoice',
                        );
                  } catch (e) {
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            userFriendlyErrorMessage(
                              e,
                              fallback:
                                  'Could not share this invoice. Please try again.',
                              operation: 'ShareInvoicePdf',
                            ),
                          ),
                        ),
                      );
                    }
                  }
                },
              ),
            ],
          ),
          body: PdfPreview(
            key: ValueKey((
              invoice.id,
              invoice.updatedAt,
              activeTemplate,
              profileAsync.value?.id,
              profileAsync.value?.updatedAt,
              profileAsync.value?.signatureImage != null,
            )),
            build: (format) => pdfService.generateInvoicePdf(
              invoice: invoice,
              businessProfile: profileAsync.value,
              template: activeTemplate,
            ),
            initialPageFormat: PdfPageFormat.a4,
            canChangePageFormat: false,
            canChangeOrientation: false,
            canDebug: false,
            allowPrinting: true,
            allowSharing: true,
            pdfFileName: filename,
            shareActionExtraSubject: invoice.invoiceNumber != null
                ? 'Invoice ${invoice.invoiceNumber}'
                : 'Draft Invoice',
            onError: (context, error) {
              return Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.picture_as_pdf_outlined,
                          size: 48, color: theme.colorScheme.error),
                      const SizedBox(height: 12),
                      Text(
                        'Unable to render document preview.',
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        userFriendlyErrorMessage(
                          error,
                          fallback:
                              'Could not generate PDF preview for this invoice.',
                          operation: 'PreviewInvoicePdf',
                        ),
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.error,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        );
      },
    );
  }
}
