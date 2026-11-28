import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:offline_bill/core/config/app_config.dart';
import 'package:offline_bill/core/errors/error_copy.dart';
import 'package:offline_bill/features/business_profile/application/business_profile_providers.dart';
import 'package:offline_bill/features/business_profile/domain/business_profile.dart';
import 'package:offline_bill/features/business_profile/presentation/edit_profile_screen.dart';
import 'package:offline_bill/features/business_profile/presentation/profile_setup_screen.dart';
import 'package:offline_bill/features/settings/application/settings_providers.dart';
import 'package:offline_bill/features/settings/domain/app_settings.dart';

/// Settings screen allowing the user to configure business details, appearance, and app preferences.
class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  void _showThemeDialog(BuildContext context, WidgetRef ref, AppThemeMode current) {
    showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return SimpleDialog(
          title: const Text('Choose Theme'),
          children: AppThemeMode.values.map((mode) {
            final isSelected = mode == current;
            return ListTile(
              title: Text(mode.displayName),
              trailing: isSelected
                  ? Icon(Icons.check, color: Theme.of(context).colorScheme.primary)
                  : null,
              onTap: () {
                ref
                    .read(themeModeNotifierProvider.notifier)
                    .setThemeMode(mode);
                Navigator.of(dialogContext).pop();
              },
            );
          }).toList(),
        );
      },
    );
  }

  void _showTemplateDialog(
    BuildContext context,
    WidgetRef ref,
    InvoiceTemplate current,
  ) {
    showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return SimpleDialog(
          title: const Text('Default Invoice Template'),
          children: InvoiceTemplate.values.map((template) {
            final isSelected = template == current;
            return ListTile(
              title: Text(
                template.displayName,
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              subtitle: Text(
                template.description,
                style: const TextStyle(fontSize: 12),
              ),
              trailing: isSelected
                  ? Icon(Icons.check, color: Theme.of(context).colorScheme.primary)
                  : null,
              onTap: () {
                ref
                    .read(invoiceTemplateNotifierProvider.notifier)
                    .setTemplate(template);
                Navigator.of(dialogContext).pop();
              },
            );
          }).toList(),
        );
      },
    );
  }

  void _showPrefixDialog(
    BuildContext context,
    WidgetRef ref,
    BusinessProfile profile,
  ) {
    final controller = TextEditingController(text: profile.invoicePrefix);
    final formKey = GlobalKey<FormState>();

    showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Invoice Numbering Prefix'),
          content: Form(
            key: formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Set the prefix for future issued invoice numbers (e.g. INV, BILL, ACME). Existing issued invoice numbers cannot be changed.',
                  style: TextStyle(fontSize: 13),
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: controller,
                  autofocus: true,
                  textCapitalization: TextCapitalization.characters,
                  decoration: const InputDecoration(
                    labelText: 'Invoice Prefix',
                    hintText: 'e.g. INV',
                    border: OutlineInputBorder(),
                    helperText: '1–12 characters',
                  ),
                  validator: (value) {
                    final trimmed = value?.trim() ?? '';
                    if (trimmed.isEmpty) {
                      return 'Prefix cannot be empty';
                    }
                    if (trimmed.length > 12) {
                      return 'Prefix cannot exceed 12 characters';
                    }
                    return null;
                  },
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () async {
                if (formKey.currentState?.validate() != true) return;
                final newPrefix = controller.text.trim().toUpperCase();
                final now = DateTime.now().toUtc().millisecondsSinceEpoch;
                final updated = profile.copyWith(
                  invoicePrefix: newPrefix,
                  updatedAt: now,
                );

                try {
                  await ref.read(businessProfileRepositoryProvider).updateProfile(updated);
                  if (dialogContext.mounted) {
                    Navigator.of(dialogContext).pop();
                  }
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('Invoice prefix updated to "$newPrefix"')),
                    );
                  }
                } catch (e) {
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          userFriendlyErrorMessage(
                            e,
                            fallback: 'Could not update invoice prefix. Please try again.',
                            operation: 'UpdateInvoicePrefix',
                          ),
                        ),
                      ),
                    );
                  }
                }
              },
              child: const Text('Save'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final profileAsync = ref.watch(businessProfileStreamProvider);
    final currentThemeMode = ref.watch(themeModeNotifierProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Settings'),
      ),
      body: ListView(
        children: [
          // Section 1: Business Profile & Numbering
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
            child: Text(
              'Business',
              style: theme.textTheme.labelLarge?.copyWith(
                color: theme.colorScheme.primary,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          profileAsync.when(
            data: (profile) {
              if (profile == null) {
                return ListTile(
                  leading: const Icon(Icons.business_outlined),
                  title: const Text('Business Profile'),
                  subtitle: const Text('Not configured. Tap to setup.'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => const ProfileSetupScreen(),
                      ),
                    );
                  },
                );
              }

              return Column(
                children: [
                  ListTile(
                    leading: const Icon(Icons.business_outlined),
                    title: Text(profile.businessName),
                    subtitle: Text(
                      profile.phone?.isNotEmpty == true
                          ? profile.phone!
                          : 'Edit business profile and contact',
                    ),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () {
                      Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) =>
                              EditProfileScreen(initialProfile: profile),
                        ),
                      );
                    },
                  ),
                  ListTile(
                    leading: const Icon(Icons.tag_outlined),
                    title: const Text('Invoice Numbering'),
                    subtitle: Text(
                      'Prefix: ${profile.invoicePrefix} (e.g. ${profile.invoicePrefix}-000001)',
                    ),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => _showPrefixDialog(context, ref, profile),
                  ),
                ],
              );
            },
            loading: () => const ListTile(
              leading: Icon(Icons.business_outlined),
              title: Text('Loading business profile...'),
            ),
            error: (err, _) => ListTile(
              leading: const Icon(Icons.error_outline),
              title: const Text('Error loading business profile'),
              subtitle: Text(
                userFriendlyErrorMessage(
                  err,
                  fallback: 'Could not load business details. Please try again.',
                  operation: 'LoadSettingsProfile',
                ),
              ),
            ),
          ),
          const Divider(),

          // Section 2: Appearance
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
            child: Text(
              'Appearance & Templates',
              style: theme.textTheme.labelLarge?.copyWith(
                color: theme.colorScheme.primary,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          ListTile(
            leading: const Icon(Icons.palette_outlined),
            title: const Text('Theme'),
            subtitle: Text(currentThemeMode.displayName),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => _showThemeDialog(context, ref, currentThemeMode),
          ),
          ListTile(
            leading: const Icon(Icons.picture_as_pdf_outlined),
            title: const Text('Invoice Template'),
            subtitle: Text(ref.watch(invoiceTemplateNotifierProvider).displayName),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => _showTemplateDialog(
              context,
              ref,
              ref.watch(invoiceTemplateNotifierProvider),
            ),
          ),
          const Divider(),

          // Section 3: Data & Storage
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
            child: Text(
              'Data & Storage',
              style: theme.textTheme.labelLarge?.copyWith(
                color: theme.colorScheme.primary,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          ListTile(
            leading: const Icon(Icons.backup_outlined),
            title: const Text('Backup & Restore'),
            subtitle: const Text('Export encrypted archive or restore database'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => context.push('/settings/backup'),
          ),
          const Divider(),

          // Section 4: About
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
            child: Text(
              'About & Privacy',
              style: theme.textTheme.labelLarge?.copyWith(
                color: theme.colorScheme.primary,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          const ListTile(
            leading: Icon(Icons.security_outlined),
            title: Text('100% Offline & Private'),
            subtitle: Text('Data is stored locally on this device. No tracking, ads, or accounts.'),
          ),
          ListTile(
            leading: const Icon(Icons.help_outline),
            title: const Text('Help & User Guide'),
            subtitle: const Text('Offline storage, backup passphrase, and cancellation rules'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => context.push('/settings/help'),
          ),
          ListTile(
            leading: const Icon(Icons.description_outlined),
            title: const Text('Open-Source Licenses'),
            subtitle: const Text('OfflineBill, third-party packages, and bundled fonts'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () {
              showLicensePage(
                context: context,
                applicationName: AppConfig.appDisplayName,
                applicationVersion: 'v${AppConfig.appVersion}',
                applicationLegalese: 'OfflineBill is licensed under GPLv3 only. It comes with no warranty to the extent permitted by law.',
              );
            },
          ),
          const ListTile(
            leading: Icon(Icons.info_outline),
            title: Text('Version'),
            subtitle: Text('${AppConfig.appDisplayName} v${AppConfig.appVersion}'),
          ),
        ],
      ),
    );
  }
}
