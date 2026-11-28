import 'package:flutter_test/flutter_test.dart';
import 'package:offline_bill/core/dates/app_date.dart';
import 'package:offline_bill/core/money/money.dart';
import 'package:offline_bill/core/quantity/quantity.dart';
import 'package:offline_bill/features/invoices/application/invoice_providers.dart';
import 'package:offline_bill/features/invoices/domain/invoice.dart';
import 'package:offline_bill/features/invoices/domain/invoice_item.dart';
import 'package:offline_bill/features/invoices/domain/invoice_status.dart';

void main() {
  group('filterAndSortInvoices Pure Calculation Tests', () {
    final now = DateTime.now().toUtc().millisecondsSinceEpoch;

    Invoice buildInvoice({
      required String id,
      InvoiceStatus status = InvoiceStatus.issued,
      String? invoiceNumber,
      int grandTotalRupees = 1000,
      String customerName = 'Customer',
      String sellerName = 'Apex Studio',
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
        invoiceNumber: status == InvoiceStatus.draft ? null : (invoiceNumber ?? 'INV-$id'),
        sequenceNumber: status == InvoiceStatus.draft ? null : int.tryParse(id) ?? 1,
        status: status,
        invoiceDate: invoiceDate,
        dueDate: dueDate,
        customerNameSnapshot: customerName,
        sellerNameSnapshot: sellerName,
        items: items,
        grandTotal: Money.fromRupees(grandTotalRupees),
        cancelledAt: status == InvoiceStatus.cancelled ? now : null,
        cancellationReason: status == InvoiceStatus.cancelled ? 'Mistake' : null,
        issuedAt: status != InvoiceStatus.draft ? now : null,
        createdAt: createdAt,
        updatedAt: now,
      );
    }

    test('Filter by status: all, draft, issued, cancelled', () {
      final testInvoices = [
        buildInvoice(
          id: '1',
          status: InvoiceStatus.issued,
          grandTotalRupees: 5000,
          invoiceDate: const AppDate(2026, 11, 10),
        ),
        buildInvoice(
          id: '2',
          status: InvoiceStatus.draft,
          grandTotalRupees: 1500,
          invoiceDate: const AppDate(2026, 11, 20),
        ),
        buildInvoice(
          id: '3',
          status: InvoiceStatus.cancelled,
          grandTotalRupees: 2500,
          invoiceDate: const AppDate(2026, 10, 20),
        ),
      ];

      // Default: all returns all 3 invoices
      var list = filterAndSortInvoices(invoices: testInvoices, statusFilter: InvoiceStatusFilter.all);
      expect(list.length, 3);

      // Filter: issued (only 1)
      list = filterAndSortInvoices(invoices: testInvoices, statusFilter: InvoiceStatusFilter.issued);
      expect(list.map((i) => i.id).toList(), ['1']);

      // Filter: draft (only 2)
      list = filterAndSortInvoices(invoices: testInvoices, statusFilter: InvoiceStatusFilter.draft);
      expect(list.map((i) => i.id).toList(), ['2']);

      // Filter: cancelled (only 3)
      list = filterAndSortInvoices(invoices: testInvoices, statusFilter: InvoiceStatusFilter.cancelled);
      expect(list.map((i) => i.id).toList(), ['3']);
    });

    test('Filter by date range: inclusive bounds and single-sided bounds', () {
      final testInvoices = [
        buildInvoice(id: '1', invoiceDate: const AppDate(2026, 11, 5)),
        buildInvoice(id: '2', invoiceDate: const AppDate(2026, 11, 15)),
        buildInvoice(id: '3', invoiceDate: const AppDate(2026, 11, 25)),
      ];

      // Range: Nov 10 to Nov 20 (only #2)
      var list = filterAndSortInvoices(
        invoices: testInvoices,
        dateRange: const InvoiceDateRange(
          from: AppDate(2026, 11, 10),
          to: AppDate(2026, 11, 20),
        ),
      );
      expect(list.map((i) => i.id).toList(), ['2']);

      // Range: from Nov 15 onwards (inclusive: #2 and #3)
      list = filterAndSortInvoices(
        invoices: testInvoices,
        dateRange: const InvoiceDateRange(from: AppDate(2026, 11, 15)),
      );
      expect(list.map((i) => i.id).toList(), containsAll(['2', '3']));
      expect(list.length, 2);

      // Range: up to Nov 15 inclusive (#1 and #2)
      list = filterAndSortInvoices(
        invoices: testInvoices,
        dateRange: const InvoiceDateRange(to: AppDate(2026, 11, 15)),
      );
      expect(list.map((i) => i.id).toList(), containsAll(['1', '2']));
      expect(list.length, 2);

      // Clear range returns all
      list = filterAndSortInvoices(
        invoices: testInvoices,
        dateRange: const InvoiceDateRange(),
      );
      expect(list.length, 3);
    });

    test('Search query matches invoice number, customer name, and seller name case-insensitively', () {
      final testInvoices = [
        buildInvoice(id: '1', invoiceNumber: 'INV-000101', customerName: 'Alice Springs', sellerName: 'Acme Studio'),
        buildInvoice(id: '2', invoiceNumber: 'INV-000102', customerName: 'Bob Builder', sellerName: 'Beta Studio'),
        buildInvoice(id: '3', invoiceNumber: 'INV-000201', customerName: 'Charlie Brown', sellerName: 'Gamma Studio'),
      ];

      var list = filterAndSortInvoices(invoices: testInvoices, searchQuery: 'alice');
      expect(list.map((i) => i.id).toList(), ['1']);

      list = filterAndSortInvoices(invoices: testInvoices, searchQuery: '0002');
      expect(list.map((i) => i.id).toList(), ['3']);

      list = filterAndSortInvoices(invoices: testInvoices, searchQuery: 'beta');
      expect(list.map((i) => i.id).toList(), ['2']);

      list = filterAndSortInvoices(invoices: testInvoices, searchQuery: 'xyz');
      expect(list, isEmpty);

      list = filterAndSortInvoices(invoices: testInvoices, searchQuery: '');
      expect(list.length, 3);
    });

    test('Sort options reorder invoices correctly', () {
      final testInvoices = [
        buildInvoice(
          id: '1',
          invoiceNumber: 'INV-000003',
          invoiceDate: const AppDate(2026, 11, 10),
          dueDate: const AppDate(2026, 11, 20),
          grandTotalRupees: 5000,
          createdAt: 100,
        ),
        buildInvoice(
          id: '2',
          invoiceNumber: 'INV-000001',
          invoiceDate: const AppDate(2026, 11, 12),
          dueDate: const AppDate(2026, 11, 15),
          grandTotalRupees: 2000,
          createdAt: 200,
        ),
        buildInvoice(
          id: '3',
          invoiceNumber: 'INV-000002',
          invoiceDate: const AppDate(2026, 11, 5),
          dueDate: const AppDate(2026, 11, 25),
          grandTotalRupees: 8000,
          createdAt: 300,
        ),
      ];

      // 1. Newest first (by invoiceDate desc): 2 (Nov 12), 1 (Nov 10), 3 (Nov 5)
      var list = filterAndSortInvoices(invoices: testInvoices, sortOption: InvoiceSortOption.newestFirst);
      expect(list.map((i) => i.id).toList(), ['2', '1', '3']);

      // 2. Oldest first (by invoiceDate asc): 3 (Nov 5), 1 (Nov 10), 2 (Nov 12)
      list = filterAndSortInvoices(invoices: testInvoices, sortOption: InvoiceSortOption.oldestFirst);
      expect(list.map((i) => i.id).toList(), ['3', '1', '2']);

      // 3. Invoice number asc: INV-000001 (#2), INV-000002 (#3), INV-000003 (#1)
      list = filterAndSortInvoices(invoices: testInvoices, sortOption: InvoiceSortOption.invoiceNumber);
      expect(list.map((i) => i.id).toList(), ['2', '3', '1']);

      // 4. Due date asc: Nov 15 (#2), Nov 20 (#1), Nov 25 (#3)
      list = filterAndSortInvoices(invoices: testInvoices, sortOption: InvoiceSortOption.dueDate);
      expect(list.map((i) => i.id).toList(), ['2', '1', '3']);
    });
  });
}
