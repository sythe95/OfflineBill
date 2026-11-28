import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/services.dart' show rootBundle;
import 'package:image/image.dart' as img;
import 'package:offline_bill/core/money/money.dart';
import 'package:offline_bill/features/business_profile/data/business_logo_service.dart';
import 'package:offline_bill/features/business_profile/domain/business_profile.dart';
import 'package:offline_bill/features/invoices/domain/gst.dart';
import 'package:offline_bill/features/invoices/domain/invoice.dart';
import 'package:offline_bill/features/invoices/domain/invoice_item.dart';
import 'package:offline_bill/features/settings/domain/app_settings.dart';
import 'package:offline_bill/shared/pdf/indian_amount.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

abstract class InvoicePdfService {
  Future<Uint8List> generateInvoicePdf({
    required Invoice invoice,
    BusinessProfile? businessProfile,
    InvoiceTemplate template = InvoiceTemplate.business,
    Uint8List? logoBytes,
  });
}

class StandardInvoicePdfService implements InvoicePdfService {
  StandardInvoicePdfService({this.regularFont, this.boldFont});

  final pw.Font? regularFont;
  final pw.Font? boldFont;
  Future<(ByteData, ByteData)>? _fontAssets;

  Future<(ByteData, ByteData)> _loadAssets() async => (
        await rootBundle.load('assets/fonts/roboto-regular.ttf'),
        await rootBundle.load('assets/fonts/roboto-bold.ttf'),
      );

  Future<pw.ThemeData> _theme() async {
    final regular = regularFont;
    final bold = boldFont;
    if (regular != null && bold != null) {
      return pw.ThemeData.withFont(base: regular, bold: bold);
    }
    final (regularBytes, boldBytes) = await (_fontAssets ??= _loadAssets());
    return pw.ThemeData.withFont(
      base: pw.Font.ttf(regularBytes),
      bold: pw.Font.ttf(boldBytes),
    );
  }

  @override
  Future<Uint8List> generateInvoicePdf({
    required Invoice invoice,
    BusinessProfile? businessProfile,
    InvoiceTemplate template = InvoiceTemplate.business,
    Uint8List? logoBytes,
  }) async {
    final profile =
        businessProfile?.id == invoice.businessId ? businessProfile : null;
    final signature = profile == null
        ? invoice.signatureImageSnapshot
        : profile.signatureImage;
    final logo = logoBytes ??
        await const BusinessLogoService()
            .loadLogoBytes(profile?.logoRelativePath);
    final theme = await _theme();
    final layout = _InvoiceLayout(
      invoice: invoice,
      profile: profile,
      template: template,
      signature: _decodeSignature(signature),
      logo: _decodeImage(logo),
    );

    final pdf = pw.Document(
      title: invoice.isDraft
          ? 'Draft Invoice'
          : 'Invoice ${invoice.invoiceNumber ?? ''}',
      author: layout.sellerName,
    );
    pdf.addPage(pw.MultiPage(
      pageFormat: PdfPageFormat.a4,
      margin: const pw.EdgeInsets.fromLTRB(27, 26, 27, 23),
      maxPages: 250,
      theme: theme,
      header: (context) =>
          context.pageNumber == 1 ? pw.SizedBox() : layout.continuationHeader(),
      footer: layout.pageFooter,
      build: (context) => layout.build(),
    ));
    return pdf.save();
  }

  pw.ImageImage? _decodeSignature(String? value) {
    if (_nonBlank(value) == null) return null;
    try {
      return _decodeImage(base64Decode(value!.trim()));
    } on FormatException {
      return null;
    }
  }

  pw.ImageImage? _decodeImage(Uint8List? bytes) {
    if (bytes == null || bytes.isEmpty) return null;
    try {
      final image = img.decodeImage(bytes);
      return image == null ? null : pw.ImageImage(image);
    } on Exception {
      return null;
    }
  }
}

String? _nonBlank(String? value) {
  final trimmed = value?.trim();
  return trimmed == null || trimmed.isEmpty ? null : trimmed;
}

class _InvoiceLayout {
  _InvoiceLayout({
    required this.invoice,
    required this.profile,
    required this.template,
    required this.signature,
    required this.logo,
  });

  final Invoice invoice;
  final BusinessProfile? profile;
  final InvoiceTemplate template;
  final pw.ImageProvider? signature;
  final pw.ImageProvider? logo;

  static const _ink = PdfColor.fromInt(0xff1d2330);
  static const _muted = PdfColor.fromInt(0xff454c59);
  static const _rule = PdfColor.fromInt(0xffb9bdc6);

  PdfColor get _accent => switch (template) {
        InvoiceTemplate.business => const PdfColor.fromInt(0xff193752),
        InvoiceTemplate.trade => const PdfColor.fromInt(0xff833d29),
        InvoiceTemplate.service => const PdfColor.fromInt(0xff245344),
        InvoiceTemplate.taxRegister => const PdfColor.fromInt(0xff50366d),
      };

  PdfColor get _tint => switch (template) {
        InvoiceTemplate.business => const PdfColor.fromInt(0xffe7eff6),
        InvoiceTemplate.trade => const PdfColor.fromInt(0xfff6ebe3),
        InvoiceTemplate.service => const PdfColor.fromInt(0xffe8f1ed),
        InvoiceTemplate.taxRegister => const PdfColor.fromInt(0xffe3d9ee),
      };

  bool get _register => template == InvoiceTemplate.taxRegister;
  bool get _gst => invoice.taxMode != 'none';
  bool get _inclusive => invoice.taxMode == 'inclusive';
  bool get _hasLineDiscount =>
      invoice.items.any((item) => item.discountAmount.isPositive);
  String get _title =>
      invoice.isDraft ? 'Draft Invoice' : (_gst ? 'Tax Invoice' : 'Invoice');
  String get _number => invoice.invoiceNumber ?? 'Draft';

  String get sellerName =>
      _nonBlank(invoice.sellerNameSnapshot) ??
      _nonBlank(profile?.businessName) ??
      'Business';

  String? get _sellerAddress =>
      _nonBlank(invoice.sellerAddressSnapshot) ??
      _nonBlank([
        profile?.addressLine1,
        profile?.addressLine2,
        profile?.city,
        profile?.stateRegion,
        profile?.postalCode,
        profile?.countryCode,
      ].map(_nonBlank).whereType<String>().join(', '));

  String? get _supply {
    final code = _nonBlank(invoice.placeOfSupplyCode);
    return code == null ? null : '${gstStates[code] ?? code} ($code)';
  }

  List<pw.Widget> build() => [
        _letterhead(),
        pw.SizedBox(height: _register ? 0 : 12),
        _billing(),
        if (_gst) _taxContext(),
        if (invoice.isDraft || invoice.isCancelled)
          pw.Container(
            margin: const pw.EdgeInsets.only(top: 8),
            padding: const pw.EdgeInsets.symmetric(horizontal: 10, vertical: 5),
            color: const PdfColor.fromInt(0xfffce9e7),
            child: _text(
              invoice.isDraft
                  ? 'DRAFT — NOT ISSUED'
                  : 'CANCELLED${invoice.cancellationReason == null ? '' : ' — ${invoice.cancellationReason}'}',
              bold: true,
              color: PdfColors.red900,
            ),
          ),
        pw.SizedBox(height: _register ? 8 : 14),
        _items(),
        pw.Expanded(child: _tableContinuation()),
        pw.SizedBox(height: 12),
        _settlement(),
      ];

  pw.Widget _letterhead() {
    final business = template == InvoiceTemplate.business;
    final trade = template == InvoiceTemplate.trade;
    final ink = business ? PdfColors.white : _accent;
    final party = _seller(ink);
    final title = _documentTitle(business ? PdfColors.white : _accent);
    return pw.Container(
      padding:
          pw.EdgeInsets.fromLTRB(business ? 15 : 8, 14, business ? 15 : 8, 14),
      decoration: pw.BoxDecoration(
        color: business ? _accent : null,
        border: pw.Border(
          top: pw.BorderSide(color: _accent, width: _register ? 3 : 2.5),
          bottom: pw.BorderSide(color: _accent, width: _register ? 2 : 0.7),
        ),
      ),
      child: pw.Row(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          if (trade) ...[
            pw.Expanded(flex: 2, child: title),
            pw.SizedBox(width: 16),
            pw.Expanded(flex: 3, child: party),
          ] else ...[
            pw.Expanded(flex: 3, child: party),
            pw.SizedBox(width: 14),
            pw.Expanded(flex: 2, child: title),
          ],
        ],
      ),
    );
  }

  pw.Widget _seller(PdfColor color) => pw.Row(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          if (logo != null) ...[
            pw.Container(
              width: 52,
              height: 47,
              padding: const pw.EdgeInsets.all(4),
              color: PdfColors.white,
              child: pw.Image(logo!, fit: pw.BoxFit.contain),
            ),
            pw.SizedBox(width: 10),
          ],
          pw.Expanded(
            child: pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                _text(sellerName,
                    bold: true, size: _register ? 23 : 20, color: color),
                pw.SizedBox(height: 5),
                if (_sellerAddress case final address?)
                  _text(address, color: color),
                if (_nonBlank(invoice.sellerPhoneSnapshot ?? profile?.phone)
                    case final phone?)
                  _text('Phone: $phone', color: color),
                if (_nonBlank(invoice.sellerEmailSnapshot ?? profile?.email)
                    case final email?)
                  _text('Email: $email', color: color),
                if (_gst && _nonBlank(invoice.sellerGstinSnapshot) != null)
                  _text('GSTIN: ${invoice.sellerGstinSnapshot}',
                      color: color, bold: true),
              ],
            ),
          ),
        ],
      );

  pw.Widget _documentTitle(PdfColor color) {
    final left = template == InvoiceTemplate.trade;
    final badge = _register;
    return pw.Column(
      crossAxisAlignment:
          left ? pw.CrossAxisAlignment.start : pw.CrossAxisAlignment.end,
      children: [
        if (badge)
          pw.Container(
            color: _accent,
            padding: const pw.EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            child: _text(_title, color: PdfColors.white, size: 17, bold: true),
          )
        else
          _text(_title,
              color: color,
              size: 24,
              bold: true,
              align: left ? pw.TextAlign.left : pw.TextAlign.right),
        if (!invoice.isDraft) ...[
          pw.SizedBox(height: 6),
          _text(_number,
              color: color,
              size: 11,
              bold: true,
              align: left ? pw.TextAlign.left : pw.TextAlign.right),
        ],
      ],
    );
  }

  pw.Widget _billing() {
    final service = template == InvoiceTemplate.service;
    final trade = template == InvoiceTemplate.trade;
    return pw.Container(
      decoration: pw.BoxDecoration(
        border: _register
            ? pw.Border.all(color: _accent, width: 0.8)
            : pw.Border(
                left: pw.BorderSide(color: _accent, width: service ? 3 : 0.7),
                bottom: const pw.BorderSide(color: _rule, width: 0.5)),
        color: _register ? null : _tint,
      ),
      padding: const pw.EdgeInsets.all(11),
      child: pw.Row(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Expanded(flex: trade ? 5 : 7, child: _buyer()),
          pw.SizedBox(width: 13),
          pw.Expanded(
            flex: 4,
            child: pw.Padding(
              padding: const pw.EdgeInsets.only(left: 9),
              child: _invoiceDetails(),
            ),
          ),
        ],
      ),
    );
  }

  pw.Widget _buyer() => pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          _text('BILL TO', bold: true, size: 8.5, color: _accent),
          pw.SizedBox(height: 4),
          _text(_nonBlank(invoice.customerNameSnapshot) ?? 'Customer',
              bold: true, size: 12),
          if (_nonBlank(invoice.customerAddressSnapshot) case final address?)
            _text(address),
          if (_nonBlank(invoice.customerPhoneSnapshot) case final phone?)
            _text('Phone: $phone'),
          if (_nonBlank(invoice.customerEmailSnapshot) case final email?)
            _text('Email: $email'),
          if (_gst && _nonBlank(invoice.customerGstinSnapshot) != null)
            _text('GSTIN: ${invoice.customerGstinSnapshot}', bold: true),
        ],
      );

  pw.Widget _invoiceDetails() => pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.stretch,
        children: [
          _text('INVOICE DETAILS', bold: true, size: 8.5, color: _accent),
          pw.SizedBox(height: 4),
          _detail('Invoice no.', _number),
          _detail('Invoice date', _date(invoice.invoiceDate.toIsoDate())),
          if (invoice.dueDate != null)
            _detail('Due date', _date(invoice.dueDate!.toIsoDate())),
        ],
      );

  String _date(String iso) => iso.split('-').reversed.join('-');

  pw.Widget _taxContext() => pw.Container(
        width: double.infinity,
        padding: const pw.EdgeInsets.fromLTRB(10, 7, 10, 7),
        color: _tint,
        child: pw.Wrap(
          spacing: 18,
          runSpacing: 4,
          children: [
            if (_supply case final supply?)
              _text('Place of supply: $supply', bold: true),
            _text(_inclusive ? 'Rates include GST' : 'Rates exclude GST'),
            _text('Reverse charge: No'),
          ],
        ),
      );

  List<(String, int)> get _columns => [
        ('#', 4),
        ('Item / description', 33),
        if (_gst) ('HSN/SAC', 11),
        ('Qty / unit', 12),
        ('Rate', 13),
        if (_hasLineDiscount) ('Discount', 12),
        if (_gst) ('GST', 12),
        ('Amount', 15),
      ];

  pw.Widget _items() {
    final columns = _columns;
    final darkHeader = template == InvoiceTemplate.business ||
        template == InvoiceTemplate.trade;
    final border =
        pw.BorderSide(color: _register ? _accent : _rule, width: 0.55);
    return pw.Table(
      tableWidth: pw.TableWidth.max,
      columnWidths: {
        for (var i = 0; i < columns.length; i++)
          i: pw.FlexColumnWidth(columns[i].$2.toDouble())
      },
      border: pw.TableBorder(
        top: border,
        bottom: border,
        horizontalInside: border,
        left: template == InvoiceTemplate.service ? pw.BorderSide.none : border,
        right:
            template == InvoiceTemplate.service ? pw.BorderSide.none : border,
        verticalInside: _register ? border : pw.BorderSide.none,
      ),
      children: [
        pw.TableRow(
          repeat: true,
          decoration: pw.BoxDecoration(color: darkHeader ? _accent : _tint),
          children: [
            for (var i = 0; i < columns.length; i++)
              _cell(columns[i].$1,
                  right: i > 1,
                  bold: true,
                  color: darkHeader ? PdfColors.white : _accent),
          ],
        ),
        for (final (index, item) in invoice.items.indexed)
          pw.TableRow(
            decoration: pw.BoxDecoration(
              color: template == InvoiceTemplate.trade && index.isOdd
                  ? _tint
                  : PdfColors.white,
            ),
            children: [
              _cell('${index + 1}'),
              _itemDescription(item),
              if (_gst) _cell(item.hsnSac ?? '—', right: true),
              _cell('${item.quantity}\n${item.unitLabelSnapshot}', right: true),
              _cell(formatIndianAmount(item.unitPrice), right: true),
              if (_hasLineDiscount)
                _cell(formatIndianAmount(item.discountAmount), right: true),
              if (_gst)
                _cell(
                    '${gstRateLabel(item.gstRateBps)}\n${formatIndianAmount(item.taxAmount)}',
                    right: true),
              _cell(formatIndianAmount(item.lineTotal),
                  right: true, bold: true),
            ],
          ),
      ],
    );
  }

  pw.Widget _itemDescription(InvoiceItem item) => pw.Padding(
        padding: const pw.EdgeInsets.fromLTRB(6, 7, 6, 7),
        child: pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            _text(item.nameSnapshot, bold: true, size: 9.5),
            if (_nonBlank(item.descriptionSnapshot) case final description?)
              _text(description, size: 8.5, color: _muted),
            if (_gst)
              _text('Taxable: ${formatIndianAmount(item.taxableAmount)}',
                  size: 8, color: _muted),
          ],
        ),
      );

  pw.Widget _tableContinuation() {
    final columns = _columns;
    final total = columns.fold(0, (sum, column) => sum + column.$2);
    return pw.SizedBox(
      width: double.infinity,
      child: pw.CustomPaint(
        painter: (canvas, size) {
          if (size.y <= 0) return;
          final amountStart = size.x * (total - columns.last.$2) / total;
          if (template == InvoiceTemplate.trade) {
            canvas.setFillColor(const PdfColor.fromInt(0xfffcf9f6));
            canvas.drawRect(amountStart, 0, size.x - amountStart, size.y);
            canvas.fillPath();
          }
          canvas.setStrokeColor(_register ? _accent : _rule);
          canvas.setLineWidth(_register ? 0.55 : 0.4);
          if (template == InvoiceTemplate.service) {
            for (var y = size.y - 36; y > 14; y -= 36) {
              canvas.moveTo(0, y);
              canvas.lineTo(size.x, y);
            }
          } else {
            final cuts = <double>[0];
            if (_register) {
              var units = 0;
              for (final column in columns) {
                units += column.$2;
                cuts.add(size.x * units / total);
              }
            } else {
              cuts.addAll([amountStart, size.x]);
            }
            for (final x in cuts) {
              canvas.moveTo(x, 0);
              canvas.lineTo(x, size.y);
            }
          }
          canvas.moveTo(0, 0);
          canvas.lineTo(size.x, 0);
          canvas.strokePath();
        },
      ),
    );
  }

  pw.Widget _settlement() {
    final terms = _nonBlank(invoice.termsSnapshot ??
        (invoice.isDraft ? profile?.defaultTerms : null));
    return pw.Row(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.Expanded(
          flex: 5,
          child: pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              _text('AMOUNT IN WORDS', bold: true, size: 8.5, color: _accent),
              pw.SizedBox(height: 4),
              _text(indianAmountInWords(invoice.grandTotal),
                  size: 10, bold: true),
              if (terms != null) ...[
                pw.SizedBox(height: 10),
                _text('TERMS', bold: true, size: 8.5, color: _accent),
                pw.SizedBox(height: 4),
                _text(terms, color: _muted),
              ],
              if (signature != null && !_register) _signatureBlock(),
            ],
          ),
        ),
        pw.SizedBox(width: 17),
        pw.Expanded(
          flex: 5,
          child: pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.stretch,
            children: [
              _totals(),
              if (signature != null && _register) _signatureBlock(),
            ],
          ),
        ),
      ],
    );
  }

  pw.Widget _signatureBlock() {
    final align =
        _register ? pw.Alignment.centerRight : pw.Alignment.centerLeft;
    return pw.Padding(
      padding: const pw.EdgeInsets.only(top: 10),
      child: pw.Column(
        crossAxisAlignment:
            _register ? pw.CrossAxisAlignment.end : pw.CrossAxisAlignment.start,
        children: [
          _text('For $sellerName', bold: true, size: 8.5),
          pw.SizedBox(height: 4),
          pw.Image(signature!,
              width: 136, height: 42, fit: pw.BoxFit.contain, alignment: align),
          _text('Authorised Signature', size: 8, color: _muted),
        ],
      ),
    );
  }

  pw.Widget _totals() {
    final taxes = _gst
        ? gstComponents(invoice.sellerGstinSnapshot, invoice.placeOfSupplyCode,
            invoice.taxTotal)
        : const <String, Money>{};
    final taxable =
        invoice.items.fold(Money.zero, (sum, item) => sum + item.taxableAmount);
    return pw.Container(
      decoration:
          pw.BoxDecoration(border: pw.Border.all(color: _accent, width: 0.7)),
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.stretch,
        children: [
          pw.Container(
            padding: const pw.EdgeInsets.all(8),
            color: _tint,
            child: pw.Column(
              children: [
                _detail(_inclusive ? 'Subtotal (incl. GST)' : 'Subtotal',
                    formatIndianAmount(invoice.subtotal)),
                if (invoice.itemDiscountTotal.isPositive)
                  _detail(
                      'Item discounts',
                      formatIndianAmount(
                          Money.zero - invoice.itemDiscountTotal)),
                if (invoice.invoiceDiscount.isPositive)
                  _detail('Invoice discount',
                      formatIndianAmount(Money.zero - invoice.invoiceDiscount)),
                if (_gst) _detail('Taxable value', formatIndianAmount(taxable)),
                for (final tax in taxes.entries)
                  _detail(_inclusive ? '${tax.key} (included)' : tax.key,
                      formatIndianAmount(tax.value)),
                for (final charge in invoice.charges)
                  _detail(charge.label, formatIndianAmount(charge.amount)),
                if (!invoice.roundingAdjustment.isZero)
                  _detail('Round-off',
                      formatIndianAmount(invoice.roundingAdjustment)),
              ],
            ),
          ),
          pw.Container(
            padding: const pw.EdgeInsets.symmetric(horizontal: 8, vertical: 6),
            color: _accent,
            child: _detail(
                'Grand total', formatIndianAmount(invoice.grandTotal),
                bold: true, color: PdfColors.white, size: 11),
          ),
          pw.Padding(
            padding: const pw.EdgeInsets.all(8),
            child: pw.Column(
              children: [
                if (invoice.amountPaid.isPositive)
                  _detail(
                      'Amount paid', formatIndianAmount(invoice.amountPaid)),
                if (!invoice.isCancelled)
                  _detail('Balance due', formatIndianAmount(invoice.balanceDue),
                      bold: true),
              ],
            ),
          ),
        ],
      ),
    );
  }

  pw.Widget _detail(
    String label,
    String value, {
    bool bold = false,
    PdfColor color = _ink,
    double size = 9,
  }) =>
      pw.Padding(
        padding: const pw.EdgeInsets.symmetric(vertical: 2),
        child: pw.Row(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            pw.Expanded(
                flex: 11,
                child: _text(label, bold: bold, color: color, size: size)),
            pw.SizedBox(width: 6),
            pw.Expanded(
                flex: 10,
                child: _text(value,
                    bold: bold,
                    color: color,
                    size: size,
                    align: pw.TextAlign.right)),
          ],
        ),
      );

  pw.Widget _cell(String value,
          {bool right = false, bool bold = false, PdfColor color = _ink}) =>
      pw.Padding(
        padding: const pw.EdgeInsets.symmetric(horizontal: 5, vertical: 7),
        child: _text(value,
            size: 8.5,
            bold: bold,
            color: color,
            align: right ? pw.TextAlign.right : pw.TextAlign.left),
      );

  pw.Widget _text(
    String value, {
    bool bold = false,
    double size = 9.5,
    PdfColor color = _ink,
    pw.TextAlign align = pw.TextAlign.left,
  }) =>
      pw.Text(value,
          textAlign: align,
          style: pw.TextStyle(
            fontSize: size,
            color: color,
            lineSpacing: 2,
            fontWeight: bold ? pw.FontWeight.bold : pw.FontWeight.normal,
          ));

  pw.Widget continuationHeader() => pw.Container(
        padding: const pw.EdgeInsets.only(bottom: 9),
        child: _detail(sellerName, '$_title  ·  $_number',
            bold: true, color: _accent),
      );

  pw.Widget pageFooter(pw.Context context) => pw.Container(
        margin: const pw.EdgeInsets.only(top: 10),
        decoration: const pw.BoxDecoration(
            border: pw.Border(top: pw.BorderSide(color: _rule, width: 0.5))),
        child: _detail(
            _number, 'Page ${context.pageNumber} of ${context.pagesCount}',
            color: _muted, size: 8),
      );
}
