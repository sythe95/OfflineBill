import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:offline_bill/core/errors/app_failure.dart';
import 'package:offline_bill/core/errors/error_copy.dart';
import 'package:offline_bill/core/ids/id_generator.dart';
import 'package:offline_bill/features/business_profile/application/business_profile_providers.dart';
import 'package:offline_bill/features/customers/application/customer_providers.dart';
import 'package:offline_bill/features/customers/domain/customer.dart';

/// Screen for creating or editing a customer record.
class CustomerFormScreen extends ConsumerStatefulWidget {
  const CustomerFormScreen({
    super.key,
    this.customerId,
  });

  final String? customerId;

  @override
  ConsumerState<CustomerFormScreen> createState() => _CustomerFormScreenState();
}

class _CustomerFormScreenState extends ConsumerState<CustomerFormScreen> {
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _nameController;
  late final TextEditingController _phoneController;
  late final TextEditingController _emailController;
  late final TextEditingController _address1Controller;
  late final TextEditingController _address2Controller;
  late final TextEditingController _cityController;
  late final TextEditingController _stateController;
  late final TextEditingController _postalController;
  late final TextEditingController _notesController;

  bool _isSaving = false;
  bool _isInitialized = false;
  bool _duplicateWarning = false;
  Customer? _existingCustomer;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController();
    _phoneController = TextEditingController();
    _emailController = TextEditingController();
    _address1Controller = TextEditingController();
    _address2Controller = TextEditingController();
    _cityController = TextEditingController();
    _stateController = TextEditingController();
    _postalController = TextEditingController();
    _notesController = TextEditingController();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
    _address1Controller.dispose();
    _address2Controller.dispose();
    _cityController.dispose();
    _stateController.dispose();
    _postalController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _loadExistingCustomer() async {
    if (_isInitialized || widget.customerId == null) return;
    _isInitialized = true;

    final customer = await ref
        .read(customerRepositoryProvider)
        .getCustomerById(widget.customerId!);
    if (customer != null && mounted) {
      setState(() {
        _existingCustomer = customer;
        _nameController.text = customer.displayName;
        _phoneController.text = customer.phone ?? '';
        _emailController.text = customer.email ?? '';
        _address1Controller.text = customer.addressLine1 ?? '';
        _address2Controller.text = customer.addressLine2 ?? '';
        _cityController.text = customer.city ?? '';
        _stateController.text = customer.stateRegion ?? '';
        _postalController.text = customer.postalCode ?? '';
        _notesController.text = customer.notes ?? '';
      });
    }
  }

  Future<void> _checkDuplicateName(String name) async {
    if (name.trim().isEmpty) {
      if (_duplicateWarning) setState(() => _duplicateWarning = false);
      return;
    }
    final profile = ref.read(businessProfileStreamProvider).value;
    if (profile == null) return;

    final exists = await ref
        .read(customerRepositoryProvider)
        .hasDuplicateDisplayName(
          businessId: profile.id,
          displayName: name,
          excludeCustomerId: widget.customerId,
        );
    if (mounted && exists != _duplicateWarning) {
      setState(() => _duplicateWarning = exists);
    }
  }

  Future<void> _saveCustomer() async {
    if (!_formKey.currentState!.validate()) return;

    final profile = ref.read(businessProfileStreamProvider).value;
    if (profile == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please complete business profile setup first.'),
        ),
      );
      return;
    }

    setState(() => _isSaving = true);
    final now = DateTime.now().toUtc().millisecondsSinceEpoch;

    try {
      final repository = ref.read(customerRepositoryProvider);
      if (_existingCustomer != null) {
        final updated = _existingCustomer!.copyWith(
          displayName: _nameController.text,
          phone: _phoneController.text,
          email: _emailController.text,
          addressLine1: _address1Controller.text,
          addressLine2: _address2Controller.text,
          city: _cityController.text,
          stateRegion: _stateController.text,
          postalCode: _postalController.text,
          notes: _notesController.text,
          updatedAt: now,
        );
        await repository.updateCustomer(updated);
      } else {
        final newCustomer = Customer(
          id: const UuidGenerator().newId(),
          businessId: profile.id,
          displayName: _nameController.text,
          phone: _phoneController.text,
          email: _emailController.text,
          addressLine1: _address1Controller.text,
          addressLine2: _address2Controller.text,
          city: _cityController.text,
          stateRegion: _stateController.text,
          postalCode: _postalController.text,
          countryCode: profile.countryCode,
          notes: _notesController.text,
          createdAt: now,
          updatedAt: now,
        );
        await repository.createCustomer(newCustomer);
      }

      if (mounted) {
        context.pop();
      }
    } on ValidationFailure catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.message)),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              userFriendlyErrorMessage(
                e,
                fallback: 'Could not save customer. Please try again.',
                operation: 'SaveCustomer',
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

  Future<void> _toggleArchive() async {
    if (_existingCustomer == null) return;
    final isArchiving = !_existingCustomer!.isArchived;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(isArchiving ? 'Archive Customer?' : 'Restore Customer?'),
        content: Text(
          isArchiving
              ? 'Archived customers are hidden from new invoice creation. All historical invoices and snapshots referencing "${_existingCustomer!.displayName}" remain completely intact.'
              : 'Restore "${_existingCustomer!.displayName}" to make them available for new invoices?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(isArchiving ? 'Archive' : 'Restore'),
          ),
        ],
      ),
    );

    if (confirmed == true && mounted) {
      final repository = ref.read(customerRepositoryProvider);
      if (isArchiving) {
        await repository.archiveCustomer(_existingCustomer!.id);
      } else {
        await repository.unarchiveCustomer(_existingCustomer!.id);
      }
      if (mounted) {
        context.pop();
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    ref.watch(businessProfileStreamProvider);
    final theme = Theme.of(context);
    final isEdit = widget.customerId != null;

    if (isEdit && !_isInitialized) {
      _loadExistingCustomer();
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(isEdit ? 'Edit Customer' : 'New Customer'),
        actions: [
          if (_existingCustomer != null)
            IconButton(
              icon: const Icon(Icons.receipt_long_outlined),
              tooltip: 'Customer statement',
              onPressed: () => context.pushNamed(
                'customer-statement',
                pathParameters: {'id': _existingCustomer!.id},
              ),
            ),
          if (isEdit && _existingCustomer != null)
            IconButton(
              icon: Icon(
                _existingCustomer!.isArchived
                    ? Icons.unarchive_outlined
                    : Icons.archive_outlined,
              ),
              tooltip: _existingCustomer!.isArchived
                  ? 'Restore customer'
                  : 'Archive customer',
              onPressed: _toggleArchive,
            ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Contact header
              Text(
                'Basic Details',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 12),

              // Display Name
              TextFormField(
                controller: _nameController,
                decoration: InputDecoration(
                  labelText: 'Customer Name *',
                  hintText: 'e.g. Acme Corporation or Jane Doe',
                  prefixIcon: const Icon(Icons.person_outline),
                  helperText: _duplicateWarning
                      ? 'Note: Another customer with this name already exists'
                      : null,
                  helperStyle: _duplicateWarning
                      ? TextStyle(color: theme.colorScheme.error)
                      : null,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                textCapitalization: TextCapitalization.words,
                onChanged: _checkDuplicateName,
                validator: (value) {
                  final trimmed = value?.trim() ?? '';
                  if (trimmed.isEmpty) {
                    return 'Customer name is required';
                  }
                  if (trimmed.length > 200) {
                    return 'Customer name cannot exceed 200 characters';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),

              // Phone
              TextFormField(
                controller: _phoneController,
                decoration: InputDecoration(
                  labelText: 'Phone (optional)',
                  hintText: '+91 9876543210',
                  prefixIcon: const Icon(Icons.phone_outlined),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                keyboardType: TextInputType.phone,
              ),
              const SizedBox(height: 16),

              // Email
              TextFormField(
                controller: _emailController,
                decoration: InputDecoration(
                  labelText: 'Email (optional)',
                  hintText: 'billing@example.com',
                  prefixIcon: const Icon(Icons.email_outlined),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                keyboardType: TextInputType.emailAddress,
                validator: (value) {
                  final trimmed = value?.trim() ?? '';
                  if (trimmed.isNotEmpty) {
                    final regex = RegExp(
                        r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$');
                    if (!regex.hasMatch(trimmed)) {
                      return 'Enter a valid email address';
                    }
                  }
                  return null;
                },
              ),
              const SizedBox(height: 24),

              // Billing Address
              Text(
                'Billing Address (optional)',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 12),

              TextFormField(
                controller: _address1Controller,
                decoration: InputDecoration(
                  labelText: 'Address Line 1',
                  hintText: 'Street address or P.O. Box',
                  prefixIcon: const Icon(Icons.location_on_outlined),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
              const SizedBox(height: 12),

              TextFormField(
                controller: _address2Controller,
                decoration: InputDecoration(
                  labelText: 'Address Line 2',
                  hintText: 'Apartment, suite, unit, building, floor, etc.',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
              const SizedBox(height: 12),

              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _cityController,
                      decoration: InputDecoration(
                        labelText: 'City',
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: TextFormField(
                      controller: _stateController,
                      decoration: InputDecoration(
                        labelText: 'State / Region',
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),

              TextFormField(
                controller: _postalController,
                decoration: InputDecoration(
                  labelText: 'Postal / PIN Code',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                keyboardType: TextInputType.number,
              ),
              const SizedBox(height: 24),

              // Notes
              Text(
                'Internal Notes (optional)',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 12),

              TextFormField(
                controller: _notesController,
                decoration: InputDecoration(
                  labelText: 'Notes',
                  hintText: 'Private notes (not printed on invoices)',
                  prefixIcon: const Icon(Icons.note_alt_outlined),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                maxLines: 3,
              ),
              const SizedBox(height: 32),

              // Save Action
              FilledButton.icon(
                onPressed: _isSaving ? null : _saveCustomer,
                icon: _isSaving
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.save_outlined),
                label: Text(
                  _isSaving
                      ? 'Saving...'
                      : (isEdit ? 'Update Customer' : 'Save Customer'),
                ),
                style: FilledButton.styleFrom(
                  minimumSize: const Size.fromHeight(50),
                ),
              ),
              const SizedBox(height: 32),
            ],
          ),
        ),
      ),
    );
  }
}
