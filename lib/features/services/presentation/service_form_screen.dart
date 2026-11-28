import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:offline_bill/core/errors/app_failure.dart';
import 'package:offline_bill/core/errors/error_copy.dart';
import 'package:offline_bill/core/ids/id_generator.dart';
import 'package:offline_bill/core/money/money.dart';
import 'package:offline_bill/features/business_profile/application/business_profile_providers.dart';
import 'package:offline_bill/features/services/application/service_providers.dart';
import 'package:offline_bill/features/services/domain/product_service.dart';

/// Screen for creating or editing a service catalogue record.
class ServiceFormScreen extends ConsumerStatefulWidget {
  const ServiceFormScreen({
    super.key,
    this.serviceId,
  });

  final String? serviceId;

  @override
  ConsumerState<ServiceFormScreen> createState() => _ServiceFormScreenState();
}

class _ServiceFormScreenState extends ConsumerState<ServiceFormScreen> {
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _nameController;
  late final TextEditingController _descriptionController;
  late final TextEditingController _unitLabelController;
  late final TextEditingController _priceController;

  bool _isSaving = false;
  bool _isInitialized = false;
  bool _duplicateWarning = false;
  ProductService? _existingService;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController();
    _descriptionController = TextEditingController();
    _unitLabelController = TextEditingController(text: 'item');
    _priceController = TextEditingController(text: '0.00');
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    _unitLabelController.dispose();
    _priceController.dispose();
    super.dispose();
  }

  Future<void> _loadExistingService() async {
    if (_isInitialized || widget.serviceId == null) return;
    _isInitialized = true;

    final service = await ref
        .read(productServiceRepositoryProvider)
        .getProductServiceById(widget.serviceId!);
    if (service != null && mounted) {
      setState(() {
        _existingService = service;
        _nameController.text = service.name;
        _descriptionController.text = service.description ?? '';
        _unitLabelController.text = service.unitLabel;
        _priceController.text = service.defaultUnitPrice.toString();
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
        .read(productServiceRepositoryProvider)
        .hasDuplicateName(
          businessId: profile.id,
          name: name,
          excludeId: widget.serviceId,
        );
    if (mounted && exists != _duplicateWarning) {
      setState(() => _duplicateWarning = exists);
    }
  }

  Future<void> _saveService() async {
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
      final price = Money.parse(_priceController.text);
      final repository = ref.read(productServiceRepositoryProvider);

      if (_existingService != null) {
        final updated = _existingService!.copyWith(
          name: _nameController.text,
          description: _descriptionController.text,
          unitLabel: _unitLabelController.text,
          defaultUnitPrice: price,
          updatedAt: now,
        );
        await repository.updateProductService(updated);
      } else {
        final newService = ProductService(
          id: const UuidGenerator().newId(),
          businessId: profile.id,
          name: _nameController.text,
          description: _descriptionController.text,
          unitLabel: _unitLabelController.text,
          defaultUnitPrice: price,
          kind: 'item',
          createdAt: now,
          updatedAt: now,
        );
        await repository.createProductService(newService);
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
                fallback: 'Could not save item. Please try again.',
                operation: 'SaveItem',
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
    if (_existingService == null) return;
    final isArchiving = !_existingService!.isArchived;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(isArchiving ? 'Archive Item?' : 'Restore Item?'),
        content: Text(
          isArchiving
              ? 'Archived items cannot be selected for new invoices. Historical invoices and line items referencing "${_existingService!.name}" remain completely unchanged.'
              : 'Restore "${_existingService!.name}" to make it available for new invoices?',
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
      final repository = ref.read(productServiceRepositoryProvider);
      if (isArchiving) {
        await repository.archiveProductService(_existingService!.id);
      } else {
        await repository.unarchiveProductService(_existingService!.id);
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
    final isEdit = widget.serviceId != null;

    if (isEdit && !_isInitialized) {
      _loadExistingService();
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(isEdit ? 'Edit Item' : 'New Item'),
        actions: [
          if (isEdit && _existingService != null)
            IconButton(
              icon: Icon(
                _existingService!.isArchived
                    ? Icons.unarchive_outlined
                    : Icons.archive_outlined,
              ),
              tooltip: _existingService!.isArchived
                  ? 'Restore item'
                  : 'Archive item',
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
              // Item Details
              Text(
                'Item Information',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 12),

              // Item Name
              TextFormField(
                controller: _nameController,
                decoration: InputDecoration(
                  labelText: 'Item Name *',
                  hintText: 'e.g. Website Consulting, Plumbing Repair, Widget',
                  prefixIcon: const Icon(Icons.business_center_outlined),
                  helperText: _duplicateWarning
                      ? 'Note: Another item with this name already exists'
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
                    return 'Item name is required';
                  }
                  if (trimmed.length > 200) {
                    return 'Item name cannot exceed 200 characters';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),

              // Description
              TextFormField(
                controller: _descriptionController,
                decoration: InputDecoration(
                  labelText: 'Description (optional)',
                  hintText: 'Brief description of what is included in this item',
                  prefixIcon: const Icon(Icons.description_outlined),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                maxLines: 3,
              ),
              const SizedBox(height: 24),

              // Pricing and Units
              Text(
                'Pricing & Unit',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 12),

              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Unit Price
                  Expanded(
                    flex: 3,
                    child: TextFormField(
                      controller: _priceController,
                      decoration: InputDecoration(
                        labelText: 'Default Rate (₹) *',
                        prefixText: '₹ ',
                        hintText: '0.00',
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      validator: (value) {
                        final trimmed = value?.trim() ?? '';
                        if (trimmed.isEmpty) {
                          return 'Rate is required';
                        }
                        try {
                          final parsed = Money.parse(trimmed);
                          if (parsed.isNegative) {
                            return 'Rate cannot be negative';
                          }
                        } catch (_) {
                          return 'Enter a valid amount (e.g. 500.00)';
                        }
                        return null;
                      },
                    ),
                  ),
                  const SizedBox(width: 12),

                  // Unit Label
                  Expanded(
                    flex: 2,
                    child: TextFormField(
                      controller: _unitLabelController,
                      decoration: InputDecoration(
                        labelText: 'Unit Label',
                        hintText: 'e.g. item, pcs, hour, visit',
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'Unit label required';
                        }
                        return null;
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                'Standard rate used as default when adding this item to an invoice.',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 32),

              // Save Action
              FilledButton.icon(
                onPressed: _isSaving ? null : _saveService,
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
                      : (isEdit ? 'Update Item' : 'Save Item'),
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
