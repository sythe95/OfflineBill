/// Helper for creating clean, sanitized filenames for invoice PDF exports.
class PdfFilenameHelper {
  const PdfFilenameHelper._();

  /// Sanitizes an invoice number or identifier into a valid, safe filename.
  /// Example: 'INV-000001' -> 'Invoice_INV-000001.pdf'
  /// Unsafe characters for Android and standard filesystems are replaced with '_'.
  static String sanitizeInvoiceFilename(
    String? invoiceNumber, {
    String? fallbackId,
  }) {
    final raw = (invoiceNumber != null && invoiceNumber.trim().isNotEmpty)
        ? invoiceNumber.trim()
        : (fallbackId != null && fallbackId.trim().isNotEmpty)
            ? 'Draft_${fallbackId.trim().substring(0, fallbackId.trim().length.clamp(0, 8))}'
            : 'Draft_Preview';

    // Replace any characters outside alphanumerics, hyphens, and underscores
    final sanitized = raw.replaceAll(RegExp(r'[^a-zA-Z0-9_\-]'), '_');
    return 'Invoice_$sanitized.pdf';
  }
}
