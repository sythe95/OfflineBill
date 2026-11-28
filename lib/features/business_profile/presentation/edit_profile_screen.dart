import 'dart:io';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:offline_bill/features/business_profile/application/business_profile_providers.dart';
import 'package:offline_bill/features/business_profile/data/business_logo_service.dart';
import 'package:offline_bill/features/business_profile/presentation/signature_field.dart';
import 'package:offline_bill/features/invoices/domain/gst.dart';
import 'package:offline_bill/features/business_profile/domain/business_profile.dart';

/// Screen allowing the business owner to view and edit their business profile details.
class EditProfileScreen extends ConsumerStatefulWidget {
  const EditProfileScreen({
    required this.initialProfile,
    super.key,
  });

  final BusinessProfile initialProfile;

  @override
  ConsumerState<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends ConsumerState<EditProfileScreen> {
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _nameController;
  late final TextEditingController _phoneController;
  late final TextEditingController _emailController;
  late final TextEditingController _address1Controller;
  late final TextEditingController _address2Controller;
  late final TextEditingController _cityController;
  late final TextEditingController _stateController;
  late final TextEditingController _postalCodeController;
  late final TextEditingController _prefixController;
  late final TextEditingController _termsController;

  final _gstinController = TextEditingController();
  String? _signatureImage;
  String? _logoPath;
  bool _clearLogo = false;
  bool _isSaving = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    final p = widget.initialProfile;
    _gstinController.text = p.gstin ?? '';
    _signatureImage = p.signatureImage;
    _logoPath = p.logoRelativePath;
    _nameController = TextEditingController(text: p.businessName);
    _phoneController = TextEditingController(text: p.phone ?? '');
    _emailController = TextEditingController(text: p.email ?? '');
    _address1Controller = TextEditingController(text: p.addressLine1 ?? '');
    _address2Controller = TextEditingController(text: p.addressLine2 ?? '');
    _cityController = TextEditingController(text: p.city ?? '');
    _stateController = TextEditingController(text: p.stateRegion ?? '');
    _postalCodeController = TextEditingController(text: p.postalCode ?? '');
    _prefixController = TextEditingController(text: p.invoicePrefix);
    _termsController = TextEditingController(text: p.defaultTerms ?? '');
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
    _postalCodeController.dispose();
    _prefixController.dispose();
    _gstinController.dispose();
    _termsController.dispose();
    super.dispose();
  }

  Future<void> _pickLogo() async {
    try {
      final logoService = ref.read(businessLogoServiceProvider);
      final path = await logoService.pickAndSaveLogo();
      if (path != null && mounted) {
        setState(() {
          _logoPath = path;
          _clearLogo = false;
        });
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Could not pick logo: $e')),
        );
      }
    }
  }

  void _removeLogo() {
    setState(() {
      _logoPath = null;
      _clearLogo = true;
    });
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isSaving = true;
      _errorMessage = null;
    });

    try {
      final now = DateTime.now().toUtc().millisecondsSinceEpoch;
      final updated = widget.initialProfile.copyWith(
        businessName: _nameController.text,
        phone: _phoneController.text.isEmpty ? null : _phoneController.text,
        email: _emailController.text.isEmpty ? null : _emailController.text,
        addressLine1:
            _address1Controller.text.isEmpty ? null : _address1Controller.text,
        addressLine2:
            _address2Controller.text.isEmpty ? null : _address2Controller.text,
        city: _cityController.text.isEmpty ? null : _cityController.text,
        stateRegion:
            _stateController.text.isEmpty ? null : _stateController.text,
        postalCode: _postalCodeController.text.isEmpty
            ? null
            : _postalCodeController.text,
        invoicePrefix:
            _prefixController.text.isEmpty ? 'INV' : _prefixController.text,
        defaultTerms:
            _termsController.text.isEmpty ? null : _termsController.text,
        gstin: _gstinController.text.trim().isEmpty
            ? null
            : _gstinController.text.trim().toUpperCase(),
        signatureImage: _signatureImage,
        logoRelativePath: _logoPath,
        clearLogo: _clearLogo,
        updatedAt: now,
      );

      final repo = ref.read(businessProfileRepositoryProvider);
      await repo.updateProfile(updated);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Business profile updated successfully')),
        );
        Navigator.of(context).pop();
      }
    } catch (e) {
      setState(() {
        _isSaving = false;
        _errorMessage = e.toString();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Edit Business Profile'),
        actions: [
          TextButton(
            onPressed: _isSaving ? null : _save,
            child: _isSaving
                ? const SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Text('Save'),
          ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16.0),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (_errorMessage != null) ...[
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: theme.colorScheme.errorContainer,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      _errorMessage!,
                      style: TextStyle(color: theme.colorScheme.onErrorContainer),
                    ),
                  ),
                  const SizedBox(height: 16),
                ],

                // Business Logo
                _buildLogoSection(theme),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _gstinController,
                  validator: validateOptionalGstin,
                  textCapitalization: TextCapitalization.characters,
                  decoration: const InputDecoration(
                    labelText: 'Business GSTIN (optional)',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 16),
                SignatureField(
                  value: _signatureImage,
                  onChanged: (value) => setState(() => _signatureImage = value),
                ),
                const SizedBox(height: 20),

                // Required: Business Name
                TextFormField(
                  controller: _nameController,
                  decoration: const InputDecoration(
                    labelText: 'Business Name *',
                    border: OutlineInputBorder(),
                    helperText: 'Required to issue invoices',
                  ),
                  textInputAction: TextInputAction.next,
                  validator: (value) {
                    final trimmed = value?.trim() ?? '';
                    if (trimmed.isEmpty) {
                      return 'Business name cannot be empty';
                    }
                    if (trimmed.length > 200) {
                      return 'Business name cannot exceed 200 characters';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),

                // Contact Information
                Text(
                  'Contact Information',
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 8),
                TextFormField(
                  controller: _phoneController,
                  decoration: const InputDecoration(
                    labelText: 'Phone Number (Optional)',
                    border: OutlineInputBorder(),
                  ),
                  keyboardType: TextInputType.phone,
                  textInputAction: TextInputAction.next,
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _emailController,
                  decoration: const InputDecoration(
                    labelText: 'Email Address (Optional)',
                    border: OutlineInputBorder(),
                  ),
                  keyboardType: TextInputType.emailAddress,
                  textInputAction: TextInputAction.next,
                  validator: (value) {
                    final trimmed = value?.trim() ?? '';
                    if (trimmed.isNotEmpty) {
                      final emailRegex = RegExp(
                          r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$');
                      if (!emailRegex.hasMatch(trimmed)) {
                        return 'Enter a valid email address';
                      }
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 24),

                // Address Information
                Text(
                  'Address Information',
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 8),
                TextFormField(
                  controller: _address1Controller,
                  decoration: const InputDecoration(
                    labelText: 'Address Line 1 (Optional)',
                    border: OutlineInputBorder(),
                  ),
                  textInputAction: TextInputAction.next,
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _address2Controller,
                  decoration: const InputDecoration(
                    labelText: 'Address Line 2 (Optional)',
                    border: OutlineInputBorder(),
                  ),
                  textInputAction: TextInputAction.next,
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: TextFormField(
                        controller: _cityController,
                        decoration: const InputDecoration(
                          labelText: 'City (Optional)',
                          border: OutlineInputBorder(),
                        ),
                        textInputAction: TextInputAction.next,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: TextFormField(
                        controller: _stateController,
                        decoration: const InputDecoration(
                          labelText: 'State / Region (Optional)',
                          border: OutlineInputBorder(),
                        ),
                        textInputAction: TextInputAction.next,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _postalCodeController,
                  decoration: const InputDecoration(
                    labelText: 'Postal / PIN Code (Optional)',
                    border: OutlineInputBorder(),
                  ),
                  keyboardType: TextInputType.number,
                  textInputAction: TextInputAction.next,
                ),
                const SizedBox(height: 24),

                // Invoicing Defaults
                Text(
                  'Invoicing Defaults',
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 8),
                TextFormField(
                  controller: _prefixController,
                  decoration: const InputDecoration(
                    labelText: 'Invoice Number Prefix',
                    border: OutlineInputBorder(),
                    helperText: 'Applies to future invoice numbers (e.g. INV-0001)',
                  ),
                  textCapitalization: TextCapitalization.characters,
                  textInputAction: TextInputAction.next,
                  validator: (value) {
                    final trimmed = value?.trim() ?? '';
                    if (trimmed.isEmpty) {
                      return 'Invoice prefix is required';
                    }
                    if (trimmed.length > 12) {
                      return 'Prefix cannot exceed 12 characters';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _termsController,
                  decoration: const InputDecoration(
                    labelText: 'Default Payment Terms / Notes (Optional)',
                    border: OutlineInputBorder(),
                  ),
                  maxLines: 3,
                  textInputAction: TextInputAction.done,
                ),
                const SizedBox(height: 32),
                FilledButton(
                  onPressed: _isSaving ? null : _save,
                  style: FilledButton.styleFrom(
                    minimumSize: const Size.fromHeight(50),
                  ),
                  child: _isSaving
                      ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : const Text(
                          'Save Changes',
                          style: TextStyle(fontSize: 16),
                        ),
                ),
                const SizedBox(height: 24),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildLogoSection(ThemeData theme) {
    final hasLogo = _logoPath != null && _logoPath!.isNotEmpty;
    final file = hasLogo ? File(_logoPath!) : null;
    final exists = file != null && file.existsSync();

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerHighest.withValues(alpha: 0.3),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: theme.colorScheme.outlineVariant),
      ),
      child: Row(
        children: [
          // Logo thumbnail or placeholder
          Container(
            width: 72,
            height: 72,
            decoration: BoxDecoration(
              color: theme.colorScheme.surface,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: theme.colorScheme.outlineVariant),
            ),
            clipBehavior: Clip.antiAlias,
            child: exists
                ? Image.file(
                    file,
                    fit: BoxFit.contain,
                    errorBuilder: (_, __, ___) => const Icon(
                      Icons.broken_image_outlined,
                      size: 32,
                      color: Colors.grey,
                    ),
                  )
                : Icon(
                    Icons.business,
                    size: 36,
                    color: theme.colorScheme.primary,
                  ),
          ),
          const SizedBox(width: 16),
          // Logo actions & explanation
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Business Logo',
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  hasLogo
                      ? 'Displayed on invoice documents & PDFs'
                      : 'Add your logo to print on invoices',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    OutlinedButton.icon(
                      onPressed: _pickLogo,
                      icon: Icon(
                        hasLogo ? Icons.edit : Icons.upload_file,
                        size: 16,
                      ),
                      label: Text(hasLogo ? 'Change' : 'Upload Logo'),
                      style: OutlinedButton.styleFrom(
                        visualDensity: VisualDensity.compact,
                      ),
                    ),
                    if (hasLogo) ...[
                      const SizedBox(width: 8),
                      TextButton.icon(
                        onPressed: _removeLogo,
                        icon: const Icon(Icons.delete_outline, size: 16),
                        label: const Text('Remove'),
                        style: TextButton.styleFrom(
                          foregroundColor: theme.colorScheme.error,
                          visualDensity: VisualDensity.compact,
                        ),
                      ),
                    ],
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
