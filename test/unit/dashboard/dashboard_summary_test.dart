import 'package:flutter_test/flutter_test.dart';
import 'package:offline_bill/core/dates/app_date.dart';
import 'package:offline_bill/core/money/money.dart';
import 'package:offline_bill/core/quantity/quantity.dart';
import 'package:offline_bill/features/dashboard/domain/dashboard_summary.dart';
import 'package:offline_bill/features/invoices/domain/invoice.dart';
import 'package:offline_bill/features/invoices/domain/invoice_item.dart';
import 'package:offline_bill/features/invoices/domain/invoice_status.dart';

void main() {
  group('DashboardSummary Domain & Calculation Tests', () {
    final now = DateTime.now().toUtc().millisecondsSinceEpoch;

    Invoice buildInvoice({
      required String id,
      InvoiceStatus status = InvoiceStatus.issued,
      int grandTotalRupees = 1000,
      AppDate invoiceDate = const AppDate(2026, 11, 1),
      AppDate? dueDate,
      int createdAt = 1000,
    }) {
      final items = status == InvoiceStatus.draft
          ? const <InvoiceItem>[]
          : [
              InvoiceItem(
                id: 'item-$id',
                invoiceId: id,
                lineOrder: 0,
                nameSnapshot: 'Service Item',
                quantity: Quantity.fromUnits(1),
                unitPrice: Money.fromRupees(grandTotalRupees),
                grossAmount: Money.fromRupees(grandTotalRupees),
                discountAmount: Money.zero,
                netBeforeInvoiceDiscount: Money.fromRupees(grandTotalRupees),
                taxableAmount: Money.fromRupees(grandTotalRupees),
                lineTotal: Money.fromRupees(grandTotalRupees),
                createdAt: createdAt,
                updatedAt: createdAt,
              ),
            ];

      return Invoice(
        id: id,
        businessId: 'biz-1',
        invoiceNumber: status == InvoiceStatus.draft ? null : 'INV-$id',
        sequenceNumber: status == InvoiceStatus.draft ? null : 1,
        status: status,
        invoiceDate: invoiceDate,
        dueDate: dueDate,
        customerNameSnapshot: 'Customer $id',
        sellerNameSnapshot: 'Seller Biz',
        items: items,
        grandTotal: Money.fromRupees(grandTotalRupees),
        cancelledAt: status == InvoiceStatus.cancelled ? now : null,
        cancellationReason: status == InvoiceStatus.cancelled ? 'Mistake' : null,
        issuedAt: status != InvoiceStatus.draft ? now : null,
        createdAt: createdAt,
        updatedAt: now,
      );
    }

    test('empty list returns empty summary', () {
      final summary = calculateDashboardSummary(const []);

      expect(summary.totalBilled, Money.zero);
      expect(summary.issuedCount, 0);
      expect(summary.draftCount, 0);
      expect(summary.totalInvoicesCount, 0);
      expect(summary.recentInvoices, isEmpty);
    });

    test('excludes drafts and cancelled invoices from totalBilled', () {
      final invoices = [
        buildInvoice(id: '1', status: InvoiceStatus.draft, grandTotalRupees: 5000),
        buildInvoice(id: '2', status: InvoiceStatus.cancelled, grandTotalRupees: 8000),
      ];

      final summary = calculateDashboardSummary(invoices);

      expect(summary.totalBilled, Money.zero);
      expect(summary.issuedCount, 0);
      expect(summary.draftCount, 1);
      expect(summary.totalInvoicesCount, 1);
      expect(summary.recentInvoices.length, 2);
    });

    test('sums issued invoice grand totals cleanly without payment concepts', () {
      final invoices = [
        buildInvoice(id: '1', grandTotalRupees: 4000),
        buildInvoice(id: '2', grandTotalRupees: 2500),
        buildInvoice(id: '3', status: InvoiceStatus.draft, grandTotalRupees: 1500),
        buildInvoice(id: '4', status: InvoiceStatus.cancelled, grandTotalRupees: 9000),
      ];

      final summary = calculateDashboardSummary(invoices);

      expect(summary.totalBilled, Money.fromRupees(6500));
      expect(summary.issuedCount, 2);
      expect(summary.draftCount, 1);
      expect(summary.totalInvoicesCount, 3);
    });

    test('recentInvoices takes up to 5 sorted newest first', () {
      final invoices = [
        buildInvoice(id: '1', invoiceDate: const AppDate(2026, 11, 1), createdAt: 100),
        buildInvoice(id: '2', invoiceDate: const AppDate(2026, 11, 5), createdAt: 200),
        buildInvoice(id: '3', invoiceDate: const AppDate(2026, 11, 10), createdAt: 300),
        buildInvoice(id: '4', invoiceDate: const AppDate(2026, 11, 15), createdAt: 400),
        buildInvoice(id: '5', invoiceDate: const AppDate(2026, 11, 20), createdAt: 500),
        buildInvoice(id: '6', invoiceDate: const AppDate(2026, 11, 22), createdAt: 600),
      ];

      final summary = calculateDashboardSummary(invoices);

      expect(summary.recentInvoices.length, 5);
      expect(summary.recentInvoices.map((i) => i.id).toList(), ['6', '5', '4', '3', '2']);
    });
  });
}
