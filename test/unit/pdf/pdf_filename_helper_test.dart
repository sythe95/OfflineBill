import 'package:flutter_test/flutter_test.dart';
import 'package:offline_bill/shared/pdf/pdf_filename_helper.dart';

void main() {
  group('PdfFilenameHelper Tests', () {
    test('sanitizes standard invoice number', () {
      final name = PdfFilenameHelper.sanitizeInvoiceFilename('INV-000001');
      expect(name, 'Invoice_INV-000001.pdf');
    });

    test('replaces illegal filesystem characters with underscores', () {
      final name = PdfFilenameHelper.sanitizeInvoiceFilename('INV/2026:001*?');
      expect(name, 'Invoice_INV_2026_001__.pdf');
    });

    test('trims whitespace from invoice number', () {
      final name = PdfFilenameHelper.sanitizeInvoiceFilename('  INV-00042   ');
      expect(name, 'Invoice_INV-00042.pdf');
    });

    test('uses fallbackId for draft with null invoice number', () {
      final name = PdfFilenameHelper.sanitizeInvoiceFilename(
        null,
        fallbackId: 'abc-12345-67890',
      );
      expect(name, 'Invoice_Draft_abc-1234.pdf');
    });

    test('uses generic preview when both number and fallbackId are empty or null', () {
      final name = PdfFilenameHelper.sanitizeInvoiceFilename('');
      expect(name, 'Invoice_Draft_Preview.pdf');
    });
  });
}
