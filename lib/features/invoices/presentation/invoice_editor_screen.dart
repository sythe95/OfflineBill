import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:offline_bill/core/dates/app_date.dart';
import 'package:offline_bill/core/errors/error_copy.dart';
import 'package:offline_bill/core/ids/id_generator.dart';
import 'package:offline_bill/core/money/money.dart';
import 'package:offline_bill/core/quantity/quantity.dart';
import 'package:offline_bill/features/business_profile/application/business_profile_providers.dart';
import 'package:offline_bill/features/customers/application/customer_providers.dart';
import 'package:offline_bill/features/invoices/application/invoice_providers.dart';
import 'package:offline_bill/features/invoices/domain/additional_charge.dart';
import 'package:offline_bill/features/invoices/domain/discount.dart';
import 'package:offline_bill/features/invoices/domain/gst.dart';
import 'package:offline_bill/features/invoices/domain/invoice.dart';
import 'package:offline_bill/features/invoices/domain/invoice_item.dart';
import 'package:offline_bill/features/invoices/domain/invoice_line.dart';
import 'package:offline_bill/features/invoices/domain/invoice_status.dart';
import 'package:offline_bill/features/services/application/service_providers.dart';
import 'package:offline_bill/features/services/domain/product_service.dart';

/// Screen for creating or editing draft invoices.
class InvoiceEditorScreen extends ConsumerStatefulWidget {
  const InvoiceEditorScreen({
    super.key,
    this.invoiceId,
  });

  final String? invoiceId;

  @override
  ConsumerState<InvoiceEditorScreen> createState() => _InvoiceEditorScreenState();
}

class _InvoiceEditorScreenState extends ConsumerState<InvoiceEditorScreen> {
  bool _isSaving = false;
  bool _isInitialized = false;
  late final TextEditingController _customCustomerController;

  @override
  void initState() {
    super.initState();
    final initialDraft = ref.read(draftInvoiceNotifierProvider);
    _customCustomerController = TextEditingController(
      text: initialDraft.customerId == null ? initialDraft.customerName : '',
    );
  }

  @override
  void dispose() {
    _customCustomerController.dispose();
    super.dispose();
  }

  Future<void> _loadExistingInvoice() async {
    if (_isInitialized || widget.invoiceId == null) return;
    _isInitialized = true;

    final invoice = await ref.read(invoiceRepositoryProvider).getInvoiceById(widget.invoiceId!);
    if (invoice != null && mounted) {
      if (!invoice.isDraft) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Issued or cancelled invoices cannot be edited.')),
        );
        context.pop();
        return;
      }
      ref.read(draftInvoiceNotifierProvider.notifier).loadFromInvoice(invoice);
      _customCustomerController.text =
          invoice.customerId == null ? invoice.customerNameSnapshot : '';
    }
  }

  Future<void> _selectCustomerModal() async {
    final customersAsync = ref.read(customersStreamProvider);
    final customers = customersAsync.value ?? [];

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (ctx) {
        return DraggableScrollableSheet(
          expand: false,
          initialChildSize: 0.6,
          maxChildSize: 0.9,
          minChildSize: 0.4,
          builder: (context, scrollController) {
            return Column(
              children: [
                Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Select Customer',
                        style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                      ),
                      TextButton.icon(
                        onPressed: () {
                          Navigator.pop(ctx);
                          context.push('/customers/new');
                        },
                        icon: const Icon(Icons.person_add_outlined),
                        label: const Text('Add New'),
                      ),
                    ],
                  ),
                ),
                const Divider(height: 1),
                Expanded(
                  child: customers.isEmpty
                      ? Center(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Text('No customers found.'),
                              const SizedBox(height: 8),
                              FilledButton(
                                onPressed: () {
                                  Navigator.pop(ctx);
                                  context.push('/customers/new');
                                },
                                child: const Text('Create Customer'),
                              ),
                            ],
                          ),
                        )
                      : ListView.separated(
                          controller: scrollController,
                          itemCount: customers.length,
                          separatorBuilder: (context, index) => const Divider(height: 1),
                          itemBuilder: (context, index) {
                            final customer = customers[index];
                            return ListTile(
                              leading: CircleAvatar(
                                child: Text(customer.displayName.isNotEmpty
                                    ? customer.displayName[0].toUpperCase()
                                    : '?'),
                              ),
                              title: Text(customer.displayName),
                              subtitle: Text(customer.phone ?? customer.email ?? ''),
                              onTap: () {
                                _customCustomerController.clear();
                                ref.read(draftInvoiceNotifierProvider.notifier).setCustomer(customer);
                                Navigator.pop(ctx);
                              },
                            );
                          },
                        ),
                ),
              ],
            );
          },
        );
      },
    );
  }

  Future<void> _addLineModal({InvoiceLineInput? existingLine, int? existingIndex}) async {
    final servicesAsync = ref.read(servicesStreamProvider);
    final services = servicesAsync.value ?? [];

    final nameController = TextEditingController(text: existingLine?.name ?? '');
    final descController = TextEditingController(text: existingLine?.description ?? '');
    final unitLabelController = TextEditingController(text: existingLine?.unitLabel ?? 'item');
    final qtyController = TextEditingController(text: existingLine != null ? existingLine.quantity.toString() : '1');
    final priceController = TextEditingController(
      text: existingLine != null ? existingLine.unitPrice.toString() : '0.00',
    );
    final showGst = ref.read(draftInvoiceNotifierProvider).taxMode != 'none';
    var gstRate = existingLine == null ? '0' : (existingLine.gstRateBps / 100).toString();
    var hsnSac = existingLine?.hsnSac ?? '';
    String? gstError;
    String? hsnError;
    String? selectedServiceId = existingLine?.productServiceId;

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (modalCtx) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return Padding(
              padding: EdgeInsets.only(
                left: 16,
                right: 16,
                top: 16,
                bottom: MediaQuery.of(modalCtx).viewInsets.bottom + 16,
              ),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      existingLine != null ? 'Edit Line Item' : 'Add Line Item',
                      style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 12),

                    // Quick select from catalogue
                    if (services.isNotEmpty && existingLine == null) ...[
                      DropdownButtonFormField<ProductService>(
                        decoration: const InputDecoration(
                          labelText: 'Choose from catalogue (optional)',
                          border: OutlineInputBorder(),
                        ),
                        items: services.map((s) {
                          return DropdownMenuItem(
                            value: s,
                            child: Text('${s.name} (${s.defaultUnitPrice.format()})'),
                          );
                        }).toList(),
                        onChanged: (svc) {
                          if (svc != null) {
                            setModalState(() {
                              selectedServiceId = svc.id;
                              nameController.text = svc.name;
                              descController.text = svc.description ?? '';
                              unitLabelController.text = svc.unitLabel;
                              priceController.text = svc.defaultUnitPrice.toString();
                            });
                          }
                        },
                      ),
                      const SizedBox(height: 12),
                    ],

                    TextFormField(
                      controller: nameController,
                      decoration: const InputDecoration(
                        labelText: 'Item Name *',
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: descController,
                      decoration: const InputDecoration(
                        labelText: 'Description (optional)',
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          flex: 2,
                          child: TextFormField(
                            controller: qtyController,
                            keyboardType: const TextInputType.numberWithOptions(decimal: true),
                            decoration: const InputDecoration(
                              labelText: 'Quantity *',
                              border: OutlineInputBorder(),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          flex: 2,
                          child: TextFormField(
                            controller: unitLabelController,
                            decoration: const InputDecoration(
                              labelText: 'Unit',
                              border: OutlineInputBorder(),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          flex: 3,
                          child: TextFormField(
                            controller: priceController,
                            keyboardType: const TextInputType.numberWithOptions(decimal: true),
                            decoration: const InputDecoration(
                              labelText: 'Rate (₹) *',
                              prefixText: '₹ ',
                              border: OutlineInputBorder(),
                            ),
                          ),
                        ),
                      ],
                    ),
                    if (showGst) ...[
                      const SizedBox(height: 12),
                      TextFormField(
                        initialValue: gstRate,
                        onChanged: (value) => gstRate = value,
                        keyboardType: const TextInputType.numberWithOptions(decimal: true),
                        decoration: InputDecoration(
                          labelText: 'GST rate (%)',
                          errorText: gstError,
                          border: const OutlineInputBorder(),
                        ),
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        initialValue: hsnSac,
                        onChanged: (value) => hsnSac = value.trim(),
                        keyboardType: TextInputType.number,
                        decoration: InputDecoration(
                          labelText: 'HSN/SAC (optional)',
                          errorText: hsnError,
                          border: const OutlineInputBorder(),
                        ),
                      ),
                    ],
                    const SizedBox(height: 20),
                    FilledButton(
                      onPressed: () {
                        final name = nameController.text.trim();
                        if (name.isEmpty) return;

                        Quantity qty;
                        try {
                          qty = Quantity.parse(qtyController.text);
                          if (!qty.isPositive) return;
                        } catch (_) {
                          return;
                        }

                        Money price;
                        try {
                          price = Money.parse(priceController.text);
                          if (price.isNegative) return;
                        } catch (_) {
                          return;
                        }

                        var rateBps = existingLine?.gstRateBps ?? 0;
                        if (showGst) {
                          final rate = gstRate.trim();
                          final validRate = RegExp(r'^\d{1,3}(\.\d{1,2})?$').hasMatch(rate);
                          rateBps = validRate ? Money.parse(rate).paise : -1;
                          final invalidRate = rateBps < 0 || rateBps > 10000;
                          final invalidHsn = hsnSac.isNotEmpty &&
                              !RegExp(r'^\d{4,8}$').hasMatch(hsnSac);
                          setModalState(() {
                            gstError = invalidRate ? 'Enter a rate from 0 to 100' : null;
                            hsnError = invalidHsn ? 'Enter 4 to 8 digits' : null;
                          });
                          if (invalidRate || invalidHsn) return;
                        }
                        final lineInput = InvoiceLineInput(
                          gstRateBps: rateBps,
                          hsnSac: hsnSac.isEmpty ? null : hsnSac,
                          discount: existingLine?.discount ?? const Discount.none(),
                          id: existingLine?.id ?? const UuidGenerator().newId(),
                          lineOrder: existingIndex ?? ref.read(draftInvoiceNotifierProvider).lines.length,
                          name: name,
                          description: descController.text.trim().isEmpty ? null : descController.text.trim(),
                          unitLabel: unitLabelController.text.trim().isEmpty ? 'item' : unitLabelController.text.trim(),
                          quantity: qty,
                          unitPrice: price,
                          productServiceId: selectedServiceId,
                        );

                        if (existingIndex != null) {
                          ref.read(draftInvoiceNotifierProvider.notifier).updateLine(existingIndex, lineInput);
                        } else {
                          ref.read(draftInvoiceNotifierProvider.notifier).addLine(lineInput);
                        }
                        Navigator.pop(modalCtx);
                      },
                      child: Text(existingLine != null ? 'Update Item' : 'Add Item'),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  Future<void> _addChargeModal() async {
    final labelController = TextEditingController();
    final amountController = TextEditingController(text: '0.00');

    await showDialog<void>(
      context: context,
      builder: (dialogCtx) {
        return AlertDialog(
          title: const Text('Add Additional Charge'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: labelController,
                decoration: const InputDecoration(
                  labelText: 'Charge Label *',
                  hintText: 'e.g. Delivery, Urgent Fee, Packaging',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: amountController,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                decoration: const InputDecoration(
                  labelText: 'Amount (₹) *',
                  prefixText: '₹ ',
                  border: OutlineInputBorder(),
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogCtx),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () {
                final label = labelController.text.trim();
                if (label.isEmpty) return;
                try {
                  final amt = Money.parse(amountController.text);
                  if (amt.isNegative) return;

                  final charge = AdditionalCharge(
                    id: const UuidGenerator().newId(),
                    label: label,
                    amount: amt,
                  );
                  ref.read(draftInvoiceNotifierProvider.notifier).addCharge(charge);
                  Navigator.pop(dialogCtx);
                } catch (_) {}
              },
              child: const Text('Add Charge'),
            ),
          ],
        );
      },
    );
  }

  Widget _buildGstOptions(DraftInvoiceState draft) {
    final notifier = ref.read(draftInvoiceNotifierProvider.notifier);
    final sellerGstin = ref.watch(businessProfileStreamProvider).value?.gstin;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        DropdownButtonFormField<String>(
          key: ValueKey(draft.taxMode),
          initialValue: draft.taxMode,
          decoration: const InputDecoration(
            labelText: 'GST pricing',
            border: OutlineInputBorder(),
          ),
          items: const [
            DropdownMenuItem(value: 'none', child: Text('No GST')),
            DropdownMenuItem(value: 'exclusive', child: Text('Rates exclude GST')),
            DropdownMenuItem(value: 'inclusive', child: Text('Rates include GST')),
          ],
          onChanged: (value) {
            if (value != null) notifier.setTaxMode(value);
          },
        ),
        if (draft.taxMode != 'none') ...[
          if (sellerGstin == null)
            const Padding(
              padding: EdgeInsets.only(top: 8),
              child: Text('Add your GSTIN in Business Profile before issuing.'),
            ),
          const SizedBox(height: 12),
          DropdownButtonFormField<String>(
            key: ValueKey(('gst-place', draft.placeOfSupplyCode)),
            initialValue: gstStates.containsKey(draft.placeOfSupplyCode)
                ? draft.placeOfSupplyCode
                : null,
            isExpanded: true,
            decoration: const InputDecoration(
              labelText: 'Place of supply',
              border: OutlineInputBorder(),
            ),
            items: [
              for (final entry in gstStates.entries)
                DropdownMenuItem(
                  value: entry.key,
                  child: Text('${entry.key} ${entry.value}', overflow: TextOverflow.ellipsis),
                ),
            ],
            onChanged: (value) {
              if (value != null) notifier.setPlaceOfSupply(value);
            },
          ),
          const SizedBox(height: 12),
          TextFormField(
            key: ValueKey(('gst-customer', draft.customerId)),
            initialValue: draft.customerGstin,
            textCapitalization: TextCapitalization.characters,
            onChanged: notifier.setCustomerGstin,
            autovalidateMode: AutovalidateMode.onUserInteraction,
            validator: validateOptionalGstin,
            decoration: const InputDecoration(
              labelText: 'Customer GSTIN (optional)',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 8),
          const Text('Set a GST rate on each item. Additional charges are outside the GST calculation.'),
        ],
      ],
    );
  }

  Future<void> _saveDraft() async {
    final draftState = ref.read(draftInvoiceNotifierProvider);
    final profile = ref.read(businessProfileStreamProvider).value;

    if (profile == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please complete business profile setup first.')),
      );
      return;
    }

    final custName = draftState.customerName.trim().isEmpty ? 'Unnamed Customer' : draftState.customerName.trim();

    setState(() => _isSaving = true);
    final now = DateTime.now().toUtc().millisecondsSinceEpoch;
    final draftId = draftState.draftId ?? const UuidGenerator().newId();

    try {
      final items = [
        for (final line in draftState.calculation.lines)
          InvoiceItem.fromCalculatedLine(
            id: line.id,
            invoiceId: draftId,
            line: line,
            now: now,
          ),
      ];

      final invoice = Invoice(
        id: draftId,
        businessId: profile.id,
        customerId: draftState.customerId,
        correctsInvoiceId: draftState.correctsInvoiceId,
        status: InvoiceStatus.draft,
        invoiceDate: draftState.invoiceDate,
        dueDate: draftState.dueDate,
        currencyCode: profile.currencyCode,
        sellerNameSnapshot: profile.businessName,
        sellerPhoneSnapshot: profile.phone,
        sellerEmailSnapshot: profile.email,
        customerNameSnapshot: custName,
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

      await ref.read(invoiceRepositoryProvider).saveDraft(invoice);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Draft saved successfully.')),
        );
        context.pop();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              userFriendlyErrorMessage(
                e,
                fallback: 'Could not save draft invoice. Please try again.',
                operation: 'SaveDraftInvoice',
              ),
            ),
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isSaving = false);
      }
    }
  }

  void _navigateToReview() {
    final draftState = ref.read(draftInvoiceNotifierProvider);
    if (draftState.customerName.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select or enter a customer name.')),
      );
      return;
    }
    if (draftState.lines.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please add at least one line item.')),
      );
      return;
    }

    context.push('/invoices/review');
  }

  @override
  Widget build(BuildContext context) {
    ref.watch(businessProfileStreamProvider);
    ref.watch(customersStreamProvider);
    ref.watch(servicesStreamProvider);
    final theme = Theme.of(context);
    final draft = ref.watch(draftInvoiceNotifierProvider);

    if (widget.invoiceId != null && !_isInitialized) {
      _loadExistingInvoice();
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.invoiceId != null ? 'Edit Draft' : 'New Invoice'),
        actions: [
          TextButton(
            onPressed: _isSaving ? null : _saveDraft,
            child: _isSaving
                ? const SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Text('Save Draft'),
          ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
            color: theme.colorScheme.surface,
            border: Border(top: BorderSide(color: theme.colorScheme.outlineVariant)),
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Total',
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                    Text(
                      draft.calculation.grandTotal.format(),
                      style: theme.textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: theme.colorScheme.primary,
                      ),
                    ),
                  ],
                ),
              ),
              FilledButton.icon(
                onPressed: _navigateToReview,
                icon: const Icon(Icons.arrow_forward),
                label: const Text('Review Invoice'),
              ),
            ],
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // 1. Customer Section
            Card(
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
                side: BorderSide(color: theme.colorScheme.outlineVariant),
              ),
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(
                            'Customer *',
                            style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
                          ),
                        ),
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            if (draft.customerId != null || draft.customerName.isNotEmpty)
                              TextButton.icon(
                                onPressed: () {
                                  _customCustomerController.clear();
                                  ref.read(draftInvoiceNotifierProvider.notifier).clearCustomer();
                                },
                                icon: const Icon(Icons.clear, size: 18),
                                label: const Text('Clear'),
                              ),
                            TextButton.icon(
                              onPressed: _selectCustomerModal,
                              icon: const Icon(Icons.contacts_outlined, size: 18),
                              label: Text(draft.customerId == null ? 'Select Customer' : 'Change'),
                            ),
                          ],
                        ),
                      ],
                    ),
                    if (draft.customerId != null) ...[
                      const SizedBox(height: 8),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: theme.colorScheme.surfaceContainerHighest.withValues(alpha: 0.4),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              draft.customerName,
                              style: theme.textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.w600),
                            ),
                            if (draft.customerPhone != null && draft.customerPhone!.isNotEmpty)
                              Text(draft.customerPhone!, style: theme.textTheme.bodyMedium),
                            if (draft.customerEmail != null && draft.customerEmail!.isNotEmpty)
                              Text(draft.customerEmail!, style: theme.textTheme.bodyMedium),
                            if (draft.customerAddress != null && draft.customerAddress!.isNotEmpty)
                              Text(draft.customerAddress!, style: theme.textTheme.bodySmall),
                          ],
                        ),
                      ),
                    ] else ...[
                      const SizedBox(height: 8),
                      TextFormField(
                        controller: _customCustomerController,
                        decoration: InputDecoration(
                          hintText: 'Or enter one-time customer name...',
                          prefixIcon: const Icon(Icons.person_outline),
                          suffixIcon: draft.customerName.isNotEmpty
                              ? IconButton(
                                  tooltip: 'Clear customer name',
                                  icon: const Icon(Icons.clear),
                                  onPressed: () {
                                    _customCustomerController.clear();
                                    ref.read(draftInvoiceNotifierProvider.notifier).clearCustomer();
                                  },
                                )
                              : null,
                          border: const OutlineInputBorder(),
                          isDense: true,
                        ),
                        onChanged: (val) {
                          ref.read(draftInvoiceNotifierProvider.notifier).setCustomCustomerName(val);
                        },
                      ),
                    ],
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),

            // 2. Dates Section
            Card(
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
                side: BorderSide(color: theme.colorScheme.outlineVariant),
              ),
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Dates', style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: () async {
                              final picked = await showDatePicker(
                                context: context,
                                initialDate: draft.invoiceDate.toDateTime(),
                                firstDate: DateTime(2000),
                                lastDate: DateTime(2100),
                              );
                              if (picked != null) {
                                ref
                                    .read(draftInvoiceNotifierProvider.notifier)
                                    .setInvoiceDate(AppDate.fromDateTime(picked));
                              }
                            },
                            icon: const Icon(Icons.calendar_today_outlined, size: 18),
                            label: Text('Invoice: ${draft.invoiceDate.toIsoDate()}'),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: () async {
                              final picked = await showDatePicker(
                                context: context,
                                initialDate: draft.dueDate?.toDateTime() ?? draft.invoiceDate.toDateTime(),
                                firstDate: draft.invoiceDate.toDateTime(),
                                lastDate: DateTime(2100),
                              );
                              if (picked != null) {
                                ref
                                    .read(draftInvoiceNotifierProvider.notifier)
                                    .setDueDate(AppDate.fromDateTime(picked));
                              }
                            },
                            icon: const Icon(Icons.event_outlined, size: 18),
                            label: Text(draft.dueDate != null ? 'Due: ${draft.dueDate!.toIsoDate()}' : 'Set Due Date'),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),

            _buildGstOptions(draft),
            const SizedBox(height: 16),

            // 3. Itemized Lines Section
            Card(
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
                side: BorderSide(color: theme.colorScheme.outlineVariant),
              ),
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('Line Items (${draft.lines.length}) *',
                            style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
                        FilledButton.tonalIcon(
                          onPressed: () => _addLineModal(),
                          icon: const Icon(Icons.add, size: 18),
                          label: const Text('Add Item'),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    if (draft.lines.isEmpty)
                      Center(
                        child: Padding(
                          padding: const EdgeInsets.all(24.0),
                          child: Text(
                            'No items added yet. Tap "Add Item" to add catalogue items or custom lines.',
                            textAlign: TextAlign.center,
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ),
                      )
                    else
                      ListView.separated(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: draft.lines.length,
                        separatorBuilder: (context, index) => const Divider(height: 1),
                        itemBuilder: (context, index) {
                          final line = draft.lines[index];
                          final calcLine = draft.calculation.lines[index];

                          return Padding(
                            padding: const EdgeInsets.symmetric(vertical: 6.0),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Expanded(
                                      child: Text(
                                        line.name,
                                        style: const TextStyle(fontWeight: FontWeight.w600),
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    Text(
                                      calcLine.lineTotal.format(),
                                      style: const TextStyle(fontWeight: FontWeight.bold),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 2),
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Expanded(
                                      child: Text(
                                        '${line.quantity} ${line.unitLabel} × ${line.unitPrice.format()}',
                                        style: theme.textTheme.bodySmall?.copyWith(
                                          color: theme.colorScheme.onSurfaceVariant,
                                        ),
                                      ),
                                    ),
                                    IconButton(
                                      tooltip: 'Edit line item',
                                      icon: const Icon(Icons.edit_outlined, size: 20),
                                      onPressed: () => _addLineModal(existingLine: line, existingIndex: index),
                                    ),
                                    IconButton(
                                      tooltip: 'Remove line item',
                                      icon: const Icon(Icons.delete_outline, size: 20),
                                      onPressed: () => ref.read(draftInvoiceNotifierProvider.notifier).removeLine(index),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          );
                        },
                      ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),

            // 4. Additional Charges Section
            Card(
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
                side: BorderSide(color: theme.colorScheme.outlineVariant),
              ),
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('Additional Charges',
                            style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
                        TextButton.icon(
                          onPressed: _addChargeModal,
                          icon: const Icon(Icons.add, size: 18),
                          label: const Text('Add Charge'),
                        ),
                      ],
                    ),
                    if (draft.charges.isEmpty)
                      Text(
                        'None (e.g. delivery, packaging, or handling fees).',
                        style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                      )
                    else
                      Column(
                        children: [
                          for (var i = 0; i < draft.charges.length; i++)
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Expanded(child: Text(draft.charges[i].label)),
                                const SizedBox(width: 8),
                                Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Text(draft.charges[i].amount.format(),
                                        style: const TextStyle(fontWeight: FontWeight.bold)),
                                    IconButton(
                                      tooltip: 'Remove charge',
                                      icon: const Icon(Icons.close, size: 18),
                                      onPressed: () =>
                                          ref.read(draftInvoiceNotifierProvider.notifier).removeCharge(i),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                        ],
                      ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),

            // 5. Financial Summary Breakdown Card
            Card(
              elevation: 0,
              color: theme.colorScheme.surfaceContainerHighest.withValues(alpha: 0.5),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  children: [
                    _SummaryRow(label: 'Gross Subtotal', amount: draft.calculation.subtotal.format()),
                    if (draft.taxMode != 'none')
                      for (final component in gstComponents(
                        ref.watch(businessProfileStreamProvider).value?.gstin,
                        draft.placeOfSupplyCode,
                        draft.calculation.taxTotal,
                      ).entries)
                        _SummaryRow(
                          label: draft.taxMode == 'inclusive' ? '${component.key} included' : component.key,
                          amount: component.value.format(),
                        ),
                    if (draft.calculation.itemDiscountTotal > Money.zero)
                      _SummaryRow(
                        label: 'Item Discounts',
                        amount: '- ${draft.calculation.itemDiscountTotal.format()}',
                        isNegative: true,
                      ),
                    if (draft.calculation.chargesTotal > Money.zero)
                      _SummaryRow(label: 'Additional Charges', amount: '+ ${draft.calculation.chargesTotal.format()}'),
                    const Divider(height: 16),
                    _SummaryRow(
                      label: 'Grand Total',
                      amount: draft.calculation.grandTotal.format(),
                      isBold: true,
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

class _SummaryRow extends StatelessWidget {
  const _SummaryRow({
    required this.label,
    required this.amount,
    this.isNegative = false,
    this.isBold = false,
  });

  final String label;
  final String amount;
  final bool isNegative;
  final bool isBold;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: isBold ? theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold) : theme.textTheme.bodyMedium,
          ),
          Text(
            amount,
            style: isBold
                ? theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: theme.colorScheme.primary,
                  )
                : theme.textTheme.bodyMedium?.copyWith(
                    color: isNegative ? theme.colorScheme.error : null,
                  ),
          ),
        ],
      ),
    );
  }
}
