import 'package:material_ui/material_ui.dart';
import 'package:offline_bill/core/config/app_config.dart';

/// Concise offline user guide covering local storage, encrypted backups,
/// invoice cancellation/replacement, and offline PDF export.
class HelpGuideScreen extends StatelessWidget {
  const HelpGuideScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Help & User Guide'),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
        children: const [
          _HelpSectionCard(
            icon: Icons.phonelink_lock_outlined,
            title: 'Offline Storage & Privacy',
            bullets: [
              '${AppConfig.appDisplayName} works 100% offline with zero accounts, ads, telemetry, or cloud sync.',
              'All business details, customers, items, and invoices stay in an app-private SQLite database on your device.',
              'Android Auto Backup is disabled so unencrypted local database files are never uploaded automatically.',
            ],
          ),
          SizedBox(height: 12),
          _HelpSectionCard(
            icon: Icons.enhanced_encryption_outlined,
            title: 'Backup Passphrase & Data Recovery',
            bullets: [
              'Backups export as AES-256-GCM encrypted archives (.obak) protected by a passphrase you choose.',
              'Your passphrase is never stored anywhere. If you forget it, the backup file cannot be decrypted.',
              'Restoring a backup replaces the active database completely after passing integrity checks and saving an automatic pre-restore safety snapshot.',
            ],
          ),
          SizedBox(height: 12),
          _HelpSectionCard(
            icon: Icons.cancel_outlined,
            title: 'Invoice Cancellation & Replacement',
            bullets: [
              'Draft invoices can be edited or deleted freely before issuing.',
              'Issued invoices receive a permanent sequential number and immutable snapshots so past totals never change.',
              'Issued invoices can be cancelled with a mandatory audit reason. Cancelled records keep their number; use "Create Replacement Invoice" to issue a corrected invoice.',
            ],
          ),
          SizedBox(height: 12),
          _HelpSectionCard(
            icon: Icons.picture_as_pdf_outlined,
            title: 'PDF Sharing & Printing',
            bullets: [
              'PDFs render completely offline using bundled Apache-2.0 fonts.',
              'Use Share or Print from the invoice preview screen to export via your device share sheet or print spooler.',
            ],
          ),
        ],
      ),
    );
  }
}

class _HelpSectionCard extends StatelessWidget {
  const _HelpSectionCard({
    required this.icon,
    required this.title,
    required this.bullets,
  });

  final IconData icon;
  final String title;
  final List<String> bullets;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Card(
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
              children: [
                Icon(icon, color: theme.colorScheme.primary),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    title,
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            for (var i = 0; i < bullets.length; i++) ...[
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '•  ',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.primary,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Expanded(
                    child: Text(
                      bullets[i],
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                        height: 1.4,
                      ),
                    ),
                  ),
                ],
              ),
              if (i < bullets.length - 1) const SizedBox(height: 8),
            ],
          ],
        ),
      ),
    );
  }
}
