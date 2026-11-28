import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:offline_bill/features/backup/application/backup_providers.dart';

/// Screen allowing users to create encrypted backups and restore data safely.
///
/// Follows UI_UX_GUIDELINES.md Section 3 and PRD.md Section 5.10:
/// - Authenticated encryption with user-entered passphrase.
/// - Never persists or logs passphrases.
/// - Pre-restore inspection card showing business name, backup date, and counts.
/// - Explicit user confirmation and safety snapshot before replacement.
class BackupRestoreScreen extends ConsumerStatefulWidget {
  const BackupRestoreScreen({super.key});

  @override
  ConsumerState<BackupRestoreScreen> createState() => _BackupRestoreScreenState();
}

class _BackupRestoreScreenState extends ConsumerState<BackupRestoreScreen> {
  // Create backup form
  final _createFormKey = GlobalKey<FormState>();
  final _createPassphraseController = TextEditingController();
  final _confirmPassphraseController = TextEditingController();
  bool _obscureCreatePassphrase = true;

  // Restore backup form
  final _restoreFormKey = GlobalKey<FormState>();
  final _restorePassphraseController = TextEditingController();
  bool _obscureRestorePassphrase = true;

  @override
  void dispose() {
    _createPassphraseController.dispose();
    _confirmPassphraseController.dispose();
    _restorePassphraseController.dispose();
    super.dispose();
  }

  void _showInspectionDialog(BuildContext context, BackupInspectionReadyState state) {
    final theme = Theme.of(context);
    final inspection = state.inspection;
    final dateStr = inspection.createdAt.toLocal().toString().split('.').first;
    final sizeKb = (inspection.fileSizeBytes / 1024).toStringAsFixed(1);

    showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) {
        return AlertDialog(
          icon: Icon(Icons.warning_amber_rounded, size: 40, color: theme.colorScheme.error),
          title: const Text('Confirm Database Restore'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'The backup archive was successfully decrypted and verified:',
                  style: theme.textTheme.bodyMedium,
                ),
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: theme.colorScheme.surfaceContainerHighest,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildInspectionRow('Business', inspection.businessName, isBold: true),
                      _buildInspectionRow('Backup Date', dateStr),
                      _buildInspectionRow('Invoices', '${inspection.invoiceCount}'),
                      _buildInspectionRow('Customers', '${inspection.customerCount}'),
                      _buildInspectionRow('Catalogue', '${inspection.serviceCount}'),
                      _buildInspectionRow('Archive Size', '$sizeKb KB'),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: theme.colorScheme.errorContainer.withValues(alpha: 0.5),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: theme.colorScheme.error),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.info_outline, size: 20, color: theme.colorScheme.error),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'Warning: Restoring will completely replace your current database. An automatic safety snapshot will be created before replacement.',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: theme.colorScheme.onErrorContainer,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(dialogContext).pop();
                ref.read(backupControllerProvider.notifier).reset();
              },
              child: const Text('Cancel'),
            ),
            FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: theme.colorScheme.error,
                foregroundColor: theme.colorScheme.onError,
              ),
              onPressed: () {
                Navigator.of(dialogContext).pop();
                ref.read(backupControllerProvider.notifier).restoreConfirmed(
                      archiveBytes: state.archiveBytes,
                      passphrase: state.passphrase,
                      businessName: state.inspection.businessName,
                    );
              },
              child: const Text('Replace & Restore'),
            ),
          ],
        );
      },
    );
  }

  Widget _buildInspectionRow(String label, String value, {bool isBold = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(fontSize: 13, color: Colors.black54)),
          Text(
            value,
            style: TextStyle(
              fontSize: 13,
              fontWeight: isBold ? FontWeight.bold : FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final uiState = ref.watch(backupControllerProvider);

    ref.listen<BackupUiState>(backupControllerProvider, (prev, next) {
      if (next is BackupInspectionReadyState) {
        _showInspectionDialog(context, next);
      } else if (next is BackupExportSuccessState) {
        _createPassphraseController.clear();
        _confirmPassphraseController.clear();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Encrypted backup exported: ${next.filename}'),
            backgroundColor: Colors.green.shade800,
          ),
        );
      } else if (next is BackupRestoreSuccessState) {
        _restorePassphraseController.clear();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Database successfully restored for "${next.businessName}"!'),
            backgroundColor: Colors.green.shade800,
          ),
        );
      } else if (next is BackupErrorState) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(next.message),
            backgroundColor: theme.colorScheme.error,
          ),
        );
      }
    });

    final isLoading = uiState is BackupLoadingState;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Backup & Restore'),
      ),
      body: Stack(
        children: [
          ListView(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
            children: [
              // SECTION 1: CREATE BACKUP
              Card(
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                  side: BorderSide(color: theme.colorScheme.outlineVariant),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(18.0),
                  child: Form(
                    key: _createFormKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(Icons.shield_outlined, color: theme.colorScheme.primary),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                'Create Encrypted Backup',
                                style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Export an authenticated, AES-256-GCM encrypted backup of your business profile, invoices, catalogue items, and customer records.',
                          style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                        ),
                        const SizedBox(height: 16),

                        // Passphrase
                        TextFormField(
                          controller: _createPassphraseController,
                          obscureText: _obscureCreatePassphrase,
                          enabled: !isLoading,
                          decoration: InputDecoration(
                            labelText: 'Backup Passphrase',
                            hintText: 'Minimum 8 characters',
                            border: const OutlineInputBorder(),
                            helperText: 'Used to encrypt your backup file',
                            suffixIcon: IconButton(
                              tooltip: _obscureCreatePassphrase
                                  ? 'Show passphrase'
                                  : 'Hide passphrase',
                              icon: Icon(_obscureCreatePassphrase ? Icons.visibility : Icons.visibility_off),
                              onPressed: () {
                                setState(() {
                                  _obscureCreatePassphrase = !_obscureCreatePassphrase;
                                });
                              },
                            ),
                          ),
                          validator: (val) {
                            final text = val?.trim() ?? '';
                            if (text.isEmpty) return 'Passphrase is required';
                            if (text.length < 8) return 'Passphrase must be at least 8 characters';
                            return null;
                          },
                        ),
                        const SizedBox(height: 14),

                        // Confirm Passphrase
                        TextFormField(
                          controller: _confirmPassphraseController,
                          obscureText: _obscureCreatePassphrase,
                          enabled: !isLoading,
                          decoration: const InputDecoration(
                            labelText: 'Confirm Passphrase',
                            border: OutlineInputBorder(),
                          ),
                          validator: (val) {
                            if (val != _createPassphraseController.text) {
                              return 'Passphrases do not match';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 12),

                        // Security notice
                        Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: theme.colorScheme.surfaceContainerHighest,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Icon(Icons.lock_clock_outlined, size: 18, color: theme.colorScheme.primary),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  'Important: Keep your passphrase safe. For privacy, your passphrase is never stored and cannot be recovered if forgotten.',
                                  style: theme.textTheme.bodySmall?.copyWith(fontSize: 12),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 16),

                        // Create & Export Button
                        FilledButton.icon(
                          style: FilledButton.styleFrom(
                            minimumSize: const Size.fromHeight(48),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                          ),
                          onPressed: isLoading
                              ? null
                              : () {
                                  if (_createFormKey.currentState?.validate() != true) return;
                                  ref.read(backupControllerProvider.notifier).createAndExportBackup(
                                        passphrase: _createPassphraseController.text,
                                      );
                                },
                          icon: const Icon(Icons.file_download_outlined),
                          label: const Text('Create & Export Backup'),
                        ),
                      ],
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 24),

              // SECTION 2: RESTORE BACKUP
              Card(
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                  side: BorderSide(color: theme.colorScheme.outlineVariant),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(18.0),
                  child: Form(
                    key: _restoreFormKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(Icons.settings_backup_restore, color: theme.colorScheme.primary),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                'Restore From Backup',
                                style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Restore your business data from an existing encrypted (.obak) file. You will inspect the contents before confirming replacement.',
                          style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                        ),
                        const SizedBox(height: 16),

                        // Restore Passphrase
                        TextFormField(
                          controller: _restorePassphraseController,
                          obscureText: _obscureRestorePassphrase,
                          enabled: !isLoading,
                          decoration: InputDecoration(
                            labelText: 'Backup Passphrase',
                            hintText: 'Passphrase set during backup creation',
                            border: const OutlineInputBorder(),
                            suffixIcon: IconButton(
                              tooltip: _obscureRestorePassphrase
                                  ? 'Show passphrase'
                                  : 'Hide passphrase',
                              icon: Icon(_obscureRestorePassphrase ? Icons.visibility : Icons.visibility_off),
                              onPressed: () {
                                setState(() {
                                  _obscureRestorePassphrase = !_obscureRestorePassphrase;
                                });
                              },
                            ),
                          ),
                          validator: (val) {
                            if (val == null || val.trim().isEmpty) {
                              return 'Enter the backup passphrase';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 16),

                        // Select File & Inspect Button
                        OutlinedButton.icon(
                          style: OutlinedButton.styleFrom(
                            minimumSize: const Size.fromHeight(48),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                          ),
                          onPressed: isLoading
                              ? null
                              : () {
                                  if (_restoreFormKey.currentState?.validate() != true) return;
                                  ref.read(backupControllerProvider.notifier).pickAndInspectBackup(
                                        passphrase: _restorePassphraseController.text,
                                      );
                                },
                          icon: const Icon(Icons.folder_open_outlined),
                          label: const Text('Select File & Inspect Backup'),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),

          // Loading overlay
          if (isLoading)
            Container(
              color: Colors.black.withValues(alpha: 0.35),
              child: Center(
                child: Card(
                  child: Padding(
                    padding: const EdgeInsets.all(24.0),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const CircularProgressIndicator(),
                        const SizedBox(height: 16),
                        Text(
                          uiState.message,
                          style: theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w500),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
