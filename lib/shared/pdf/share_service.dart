import 'dart:typed_data';
import 'package:printing/printing.dart';

/// Contract for sharing and printing generated PDF documents.
abstract class ShareService {
  /// Presents the platform system share sheet (e.g. Android intent chooser)
  /// with the provided [bytes] as a PDF attachment.
  Future<void> sharePdf({
    required Uint8List bytes,
    required String filename,
    String? subject,
  });

  /// Sends the provided PDF [bytes] to the platform print spooler / dialog.
  Future<void> printPdf({
    required Uint8List bytes,
    required String name,
  });
}

/// Standard production implementation using `package:printing`.
class PrintingShareService implements ShareService {
  const PrintingShareService();

  @override
  Future<void> sharePdf({
    required Uint8List bytes,
    required String filename,
    String? subject,
  }) async {
    await Printing.sharePdf(
      bytes: bytes,
      filename: filename,
      subject: subject,
    );
  }

  @override
  Future<void> printPdf({
    required Uint8List bytes,
    required String name,
  }) async {
    await Printing.layoutPdf(
      onLayout: (_) async => bytes,
      name: name,
    );
  }
}
