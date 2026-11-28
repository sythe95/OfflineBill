import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:offline_bill/core/dates/app_date.dart';
import 'package:offline_bill/core/ids/id_generator.dart';
import 'package:offline_bill/features/business_profile/application/business_profile_providers.dart';
import 'package:offline_bill/features/customers/domain/customer.dart';
import 'package:offline_bill/features/invoices/data/drift_invoice_repository.dart';
import 'package:offline_bill/features/invoices/domain/additional_charge.dart';
import 'package:offline_bill/features/invoices/domain/discount.dart';
import 'package:offline_bill/features/invoices/domain/invoice.dart';
import 'package:offline_bill/features/invoices/domain/invoice_calculation_result.dart';
import 'package:offline_bill/features/invoices/domain/invoice_calculator.dart';
import 'package:offline_bill/features/invoices/domain/invoice_line.dart';
import 'package:offline_bill/features/invoices/domain/invoice_repository.dart';
import 'package:offline_bill/features/invoices/domain/invoice_status.dart';

/// Provider for InvoiceRepository.
final invoiceRepositoryProvider = Provider<InvoiceRepository>((ref) {
  final db = ref.watch(appDatabaseProvider);
  return DriftInvoiceRepository(db);
});

/// Search query state for invoices list.
class InvoiceSearchQueryNotifier extends Notifier<String> {
  @override
  String build() => '';

  void setQuery(String query) => state = query;
  void clear() => state = '';
}

final invoiceSearchQueryProvider =
    NotifierProvider<InvoiceSearchQueryNotifier, String>(
  InvoiceSearchQueryNotifier.new,
);

/// Filter options for invoice status.
enum InvoiceStatusFilter {
  all,
  draft,
  issued,
  cancelled;

  String get displayName {
    switch (this) {
      case InvoiceStatusFilter.all:
        return 'All';
      case InvoiceStatusFilter.draft:
        return 'Drafts';
      case InvoiceStatusFilter.issued:
        return 'Issued';
      case InvoiceStatusFilter.cancelled:
        return 'Cancelled';
    }
  }
}

/// Status filter state for invoices list.
class InvoiceStatusFilterNotifier extends Notifier<InvoiceStatusFilter> {
  @override
  InvoiceStatusFilter build() => InvoiceStatusFilter.all;

  void setFilter(InvoiceStatusFilter filter) => state = filter;
  void clear() => state = InvoiceStatusFilter.all;
}

final invoiceStatusFilterProvider =
    NotifierProvider<InvoiceStatusFilterNotifier, InvoiceStatusFilter>(
  InvoiceStatusFilterNotifier.new,
);

/// Sorting options for invoices list.
enum InvoiceSortOption {
  newestFirst,
  oldestFirst,
  invoiceNumber,
  dueDate;

  String get displayName {
    switch (this) {
      case InvoiceSortOption.newestFirst:
        return 'Newest first';
      case InvoiceSortOption.oldestFirst:
        return 'Oldest first';
      case InvoiceSortOption.invoiceNumber:
        return 'Invoice number';
      case InvoiceSortOption.dueDate:
        return 'Due date';
    }
  }
}

class InvoiceSortOptionNotifier extends Notifier<InvoiceSortOption> {
  @override
  InvoiceSortOption build() => InvoiceSortOption.newestFirst;

  void setSort(InvoiceSortOption option) => state = option;
}

final invoiceSortOptionProvider =
    NotifierProvider<InvoiceSortOptionNotifier, InvoiceSortOption>(
  InvoiceSortOptionNotifier.new,
);

/// Date range filter record for invoices (inclusive from and to).
class InvoiceDateRange {
  const InvoiceDateRange({this.from, this.to});

  final AppDate? from;
  final AppDate? to;

  bool get isActive => from != null || to != null;

  InvoiceDateRange copyWith({
    AppDate? from,
    AppDate? to,
    bool clearFrom = false,
    bool clearTo = false,
  }) {
    return InvoiceDateRange(
      from: clearFrom ? null : (from ?? this.from),
      to: clearTo ? null : (to ?? this.to),
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is InvoiceDateRange &&
          runtimeType == other.runtimeType &&
          from == other.from &&
          to == other.to;

  @override
  int get hashCode => from.hashCode ^ to.hashCode;
}

class InvoiceDateRangeFilterNotifier extends Notifier<InvoiceDateRange> {
  @override
  InvoiceDateRange build() => const InvoiceDateRange();

  void setRange({AppDate? from, AppDate? to}) =>
      state = InvoiceDateRange(from: from, to: to);

  void clear() => state = const InvoiceDateRange();
}

final invoiceDateRangeFilterProvider =
    NotifierProvider<InvoiceDateRangeFilterNotifier, InvoiceDateRange>(
  InvoiceDateRangeFilterNotifier.new,
);

/// Pure calculation function that filters and sorts a list of invoices.
List<Invoice> filterAndSortInvoices({
  required List<Invoice> invoices,
  InvoiceStatusFilter statusFilter = InvoiceStatusFilter.all,
  InvoiceDateRange dateRange = const InvoiceDateRange(),
  String searchQuery = '',
  InvoiceSortOption sortOption = InvoiceSortOption.newestFirst,
}) {
  var filtered = List<Invoice>.from(invoices);
  final term = searchQuery.trim().toLowerCase();

  // 1. Search Query filter (number, customer name, seller)
  if (term.isNotEmpty) {
    filtered = filtered.where((inv) {
      final number = inv.invoiceNumber?.toLowerCase() ?? '';
      final customer = inv.customerNameSnapshot.toLowerCase();
      final seller = inv.sellerNameSnapshot.toLowerCase();
      return number.contains(term) ||
          customer.contains(term) ||
          seller.contains(term);
    }).toList();
  }

  // 2. Status Filter
  if (statusFilter != InvoiceStatusFilter.all) {
    filtered = filtered.where((inv) {
      switch (statusFilter) {
        case InvoiceStatusFilter.all:
          return true;
        case InvoiceStatusFilter.draft:
          return inv.status == InvoiceStatus.draft;
        case InvoiceStatusFilter.issued:
          return inv.status == InvoiceStatus.issued;
        case InvoiceStatusFilter.cancelled:
          return inv.status == InvoiceStatus.cancelled;
      }
    }).toList();
  }

  // 3. Date Range Filter (inclusive on invoiceDate)
  if (dateRange.from != null) {
    filtered = filtered.where((inv) => !inv.invoiceDate.isBefore(dateRange.from!)).toList();
  }
  if (dateRange.to != null) {
    filtered = filtered.where((inv) => !inv.invoiceDate.isAfter(dateRange.to!)).toList();
  }

  // 4. Sorting
  filtered.sort((a, b) {
    switch (sortOption) {
      case InvoiceSortOption.newestFirst:
        final dateComp = b.invoiceDate.compareTo(a.invoiceDate);
        if (dateComp != 0) return dateComp;
        return b.createdAt.compareTo(a.createdAt);

      case InvoiceSortOption.oldestFirst:
        final dateComp = a.invoiceDate.compareTo(b.invoiceDate);
        if (dateComp != 0) return dateComp;
        return a.createdAt.compareTo(b.createdAt);

      case InvoiceSortOption.invoiceNumber:
        if (a.invoiceNumber == null && b.invoiceNumber == null) return 0;
        if (a.invoiceNumber == null) return 1;
        if (b.invoiceNumber == null) return -1;
        return a.invoiceNumber!.compareTo(b.invoiceNumber!);

      case InvoiceSortOption.dueDate:
        if (a.dueDate == null && b.dueDate == null) return 0;
        if (a.dueDate == null) return 1;
        if (b.dueDate == null) return -1;
        return a.dueDate!.compareTo(b.dueDate!);
    }
  });

  return filtered;
}

/// Live stream provider of invoices for the active business,
/// with search query, status filter, date range filter, and sorting applied.
final invoicesStreamProvider = StreamProvider<List<Invoice>>((ref) {
  final repository = ref.watch(invoiceRepositoryProvider);
  final profileAsync = ref.watch(businessProfileStreamProvider);
  final profile = profileAsync.value;

  if (profile == null) {
    return Stream.value(const <Invoice>[]);
  }

  final statusFilter = ref.watch(invoiceStatusFilterProvider);
  final dateRange = ref.watch(invoiceDateRangeFilterProvider);
  final searchQuery = ref.watch(invoiceSearchQueryProvider);
  final sortOption = ref.watch(invoiceSortOptionProvider);

  // Watch all invoices for the business so payment allocation changes,
  // derived status updates, and custom filters propagate reactively.
  return repository.watchInvoices(businessId: profile.id).map((invoices) {
    return filterAndSortInvoices(
      invoices: invoices,
      statusFilter: statusFilter,
      dateRange: dateRange,
      searchQuery: searchQuery,
      sortOption: sortOption,
    );
  });
});

/// Live stream provider for a single invoice by ID.
final invoiceByIdProvider = StreamProvider.family<Invoice?, String>((ref, id) {
  final repository = ref.watch(invoiceRepositoryProvider);
  return repository.watchInvoiceById(id);
});

/// State for the draft invoice editor.
class DraftInvoiceState {
  const DraftInvoiceState({
    this.draftId,
    this.correctsInvoiceId,
    this.customerId,
    this.customerName = '',
    this.customerPhone,
    this.customerEmail,
    this.customerAddress,
    required this.invoiceDate,
    this.dueDate,
    this.taxMode = 'none',
    this.placeOfSupplyCode,
    this.customerGstin,
    this.lines = const [],
    this.invoiceDiscount = const Discount.none(),
    this.charges = const [],
    required this.calculation,
  });

  final String? draftId;
  final String? correctsInvoiceId;
  final String? customerId;
  final String customerName;
  final String? customerPhone;
  final String? customerEmail;
  final String? customerAddress;
  final AppDate invoiceDate;
  final AppDate? dueDate;
  final String taxMode;
  final String? placeOfSupplyCode;
  final String? customerGstin;
  final List<InvoiceLineInput> lines;
  final Discount invoiceDiscount;
  final List<AdditionalCharge> charges;
  final CalculatedInvoice calculation;

  DraftInvoiceState copyWith({
    String? draftId,
    String? correctsInvoiceId,
    String? customerId,
    bool clearCustomerId = false,
    String? customerName,
    String? customerPhone,
    String? customerEmail,
    String? customerAddress,
    bool clearCustomerDetails = false,
    AppDate? invoiceDate,
    AppDate? dueDate,
    bool clearDueDate = false,
    String? taxMode,
    String? placeOfSupplyCode,
    String? customerGstin,
    List<InvoiceLineInput>? lines,
    Discount? invoiceDiscount,
    List<AdditionalCharge>? charges,
    CalculatedInvoice? calculation,
  }) {
    return DraftInvoiceState(
      draftId: draftId ?? this.draftId,
      correctsInvoiceId: correctsInvoiceId ?? this.correctsInvoiceId,
      customerId: clearCustomerId ? null : (customerId ?? this.customerId),
      customerName: customerName ?? this.customerName,
      customerPhone: clearCustomerDetails ? customerPhone : (customerPhone ?? this.customerPhone),
      customerEmail: clearCustomerDetails ? customerEmail : (customerEmail ?? this.customerEmail),
      customerAddress: clearCustomerDetails ? customerAddress : (customerAddress ?? this.customerAddress),
      invoiceDate: invoiceDate ?? this.invoiceDate,
      dueDate: clearDueDate ? null : (dueDate ?? this.dueDate),
      taxMode: taxMode ?? this.taxMode,
      placeOfSupplyCode: placeOfSupplyCode ?? this.placeOfSupplyCode,
      customerGstin: customerGstin ?? this.customerGstin,
      lines: lines ?? this.lines,
      invoiceDiscount: invoiceDiscount ?? this.invoiceDiscount,
      charges: charges ?? this.charges,
      calculation: calculation ?? this.calculation,
    );
  }
}

/// Notifier managing active draft state and live calculations.
class DraftInvoiceNotifier extends Notifier<DraftInvoiceState> {
  @override
  DraftInvoiceState build() {
    final today = AppDate.todayLocal();
    final calc = InvoiceCalculator.calculateInvoice(
      lines: const <InvoiceLineInput>[],
      invoiceDiscount: const Discount.none(),
      charges: const <AdditionalCharge>[],
    );
    return DraftInvoiceState(
      invoiceDate: today,
      calculation: calc,
    );
  }

  void reset() {
    state = build();
  }

  void setCustomer(Customer customer) {
    state = state.copyWith(
      customerGstin: state.customerId == customer.id ? state.customerGstin : '',
      clearCustomerDetails: true,
      customerId: customer.id,
      customerName: customer.displayName,
      customerPhone: customer.phone,
      customerEmail: customer.email,
      customerAddress: customer.billingAddress,
    );
  }

  void setCustomCustomerName(String name) {
    state = state.copyWith(
      clearCustomerId: true,
      customerName: name,
    );
  }

  void clearCustomer() {
    state = state.copyWith(
      clearCustomerId: true,
      customerName: '',
      customerGstin: '',
      clearCustomerDetails: true,
    );
  }

  void setCustomerDetails({
    String? phone,
    String? email,
    String? address,
  }) {
    state = state.copyWith(
      customerPhone: phone,
      customerEmail: email,
      customerAddress: address,
    );
  }

  void setInvoiceDate(AppDate date) {
    var due = state.dueDate;
    if (due != null && due.isBefore(date)) {
      due = date;
    }
    state = state.copyWith(
      invoiceDate: date,
      dueDate: due,
    );
  }

  void setDueDate(AppDate? date) {
    if (date == null) {
      state = state.copyWith(clearDueDate: true);
    } else {
      state = state.copyWith(dueDate: date);
    }
  }

  void addLine(InvoiceLineInput line) {
    final updatedLines = [...state.lines, line];
    _recalculate(lines: updatedLines);
  }

  void updateLine(int index, InvoiceLineInput line) {
    if (index < 0 || index >= state.lines.length) return;
    final updatedLines = List<InvoiceLineInput>.from(state.lines);
    updatedLines[index] = line;
    _recalculate(lines: updatedLines);
  }

  void removeLine(int index) {
    if (index < 0 || index >= state.lines.length) return;
    final updatedLines = List<InvoiceLineInput>.from(state.lines)..removeAt(index);
    // Re-index lines
    final reindexed = [
      for (var i = 0; i < updatedLines.length; i++)
        InvoiceLineInput(
          id: updatedLines[i].id,
          lineOrder: i,
          name: updatedLines[i].name,
          description: updatedLines[i].description,
          unitLabel: updatedLines[i].unitLabel,
          quantity: updatedLines[i].quantity,
          unitPrice: updatedLines[i].unitPrice,
          discount: updatedLines[i].discount,
          productServiceId: updatedLines[i].productServiceId,
          gstRateBps: updatedLines[i].gstRateBps,
          hsnSac: updatedLines[i].hsnSac,
        ),
    ];
    _recalculate(lines: reindexed);
  }

  void setTaxMode(String value) => _recalculate(taxMode: value);

  void setPlaceOfSupply(String value) {
    state = state.copyWith(placeOfSupplyCode: value);
  }

  void setCustomerGstin(String value) {
    state = state.copyWith(customerGstin: value.trim().toUpperCase());
  }

  void setInvoiceDiscount(Discount discount) {
    _recalculate(invoiceDiscount: discount);
  }

  void addCharge(AdditionalCharge charge) {
    final updatedCharges = [...state.charges, charge];
    _recalculate(charges: updatedCharges);
  }

  void removeCharge(int index) {
    if (index < 0 || index >= state.charges.length) return;
    final updatedCharges = List<AdditionalCharge>.from(state.charges)..removeAt(index);
    _recalculate(charges: updatedCharges);
  }

  void loadFromInvoice(Invoice invoice) {
    final lines = invoice.items.map((i) => i.toLineInput()).toList();
    final calc = InvoiceCalculator.calculateInvoice(
      lines: lines,
      invoiceDiscount: invoice.invoiceDiscountInput,
      taxMode: invoice.taxMode,
      charges: invoice.charges,
      status: invoice.status,
      dueDate: invoice.dueDate,
    );

    state = DraftInvoiceState(
      draftId: invoice.id,
      correctsInvoiceId: invoice.correctsInvoiceId,
      customerId: invoice.customerId,
      customerName: invoice.customerNameSnapshot,
      customerPhone: invoice.customerPhoneSnapshot,
      customerEmail: invoice.customerEmailSnapshot,
      customerAddress: invoice.customerAddressSnapshot,
      invoiceDate: invoice.invoiceDate,
      dueDate: invoice.dueDate,
      lines: lines,
      invoiceDiscount: invoice.invoiceDiscountInput,
      taxMode: invoice.taxMode,
      placeOfSupplyCode: invoice.placeOfSupplyCode,
      customerGstin: invoice.customerGstinSnapshot,
      charges: invoice.charges,
      calculation: calc,
    );
  }

  void loadForReplacement(Invoice cancelledInvoice) {
    const ids = UuidGenerator();
    final lines = cancelledInvoice.items
        .map((item) => item.toLineInput(replacementId: ids.newId()))
        .toList();
    final calc = InvoiceCalculator.calculateInvoice(
      lines: lines,
      invoiceDiscount: cancelledInvoice.invoiceDiscountInput,
      taxMode: cancelledInvoice.taxMode,
      charges: cancelledInvoice.charges,
    );

    state = DraftInvoiceState(
      draftId: null,
      correctsInvoiceId: cancelledInvoice.id,
      customerId: cancelledInvoice.customerId,
      customerName: cancelledInvoice.customerNameSnapshot,
      customerPhone: cancelledInvoice.customerPhoneSnapshot,
      customerEmail: cancelledInvoice.customerEmailSnapshot,
      customerAddress: cancelledInvoice.customerAddressSnapshot,
      invoiceDate: AppDate.todayLocal(),
      dueDate: cancelledInvoice.dueDate,
      lines: lines,
      invoiceDiscount: cancelledInvoice.invoiceDiscountInput,
      taxMode: cancelledInvoice.taxMode,
      placeOfSupplyCode: cancelledInvoice.placeOfSupplyCode,
      customerGstin: cancelledInvoice.customerGstinSnapshot,
      charges: cancelledInvoice.charges,
      calculation: calc,
    );
  }

  void _recalculate({
    List<InvoiceLineInput>? lines,
    Discount? invoiceDiscount,
    List<AdditionalCharge>? charges,
    String? taxMode,
  }) {
    final effectiveLines = lines ?? state.lines;
    final effectiveDiscount = invoiceDiscount ?? state.invoiceDiscount;
    final effectiveCharges = charges ?? state.charges;

    final calc = InvoiceCalculator.calculateInvoice(
      taxMode: taxMode ?? state.taxMode,
      lines: effectiveLines,
      invoiceDiscount: effectiveDiscount,
      charges: effectiveCharges,
    );

    state = state.copyWith(
      taxMode: taxMode ?? state.taxMode,
      lines: effectiveLines,
      invoiceDiscount: effectiveDiscount,
      charges: effectiveCharges,
      calculation: calc,
    );
  }
}

final draftInvoiceNotifierProvider =
    NotifierProvider<DraftInvoiceNotifier, DraftInvoiceState>(
  DraftInvoiceNotifier.new,
);
