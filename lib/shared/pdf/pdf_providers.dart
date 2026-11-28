import 'dart:typed_data';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:offline_bill/features/business_profile/application/business_profile_providers.dart';
import 'package:offline_bill/features/invoices/application/invoice_providers.dart';
import 'package:offline_bill/shared/pdf/invoice_pdf_service.dart';
import 'package:offline_bill/shared/pdf/share_service.dart';

/// Provider for the [InvoicePdfService] singleton.
final invoicePdfServiceProvider = Provider<InvoicePdfService>((ref) {
  return StandardInvoicePdfService();
});

/// Provider for the [ShareService] singleton.
final shareServiceProvider = Provider<ShareService>((ref) {
  return const PrintingShareService();
});

/// Asynchronously generates and caches PDF bytes for the invoice identified by [invoiceId].
final invoicePdfBytesProvider =
    FutureProvider.family<Uint8List, String>((ref, invoiceId) async {
  final invoice = await ref.watch(invoiceByIdProvider(invoiceId).future);
  if (invoice == null) {
    throw StateError('Invoice not found: $invoiceId');
  }

  final businessProfile =
      await ref.watch(businessProfileStreamProvider.future);
  final pdfService = ref.watch(invoicePdfServiceProvider);

  return pdfService.generateInvoicePdf(
    invoice: invoice,
    businessProfile: businessProfile,
  );
});
