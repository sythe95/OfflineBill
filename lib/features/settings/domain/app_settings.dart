/// Supported application theme modes.
enum AppThemeMode {
  system,
  light,
  dark;

  static AppThemeMode fromString(String? value) {
    switch (value) {
      case 'light':
        return AppThemeMode.light;
      case 'dark':
        return AppThemeMode.dark;
      case 'system':
      default:
        return AppThemeMode.system;
    }
  }

  String get displayName {
    switch (this) {
      case AppThemeMode.system:
        return 'System';
      case AppThemeMode.light:
        return 'Light';
      case AppThemeMode.dark:
        return 'Dark';
    }
  }
}

/// Full-page A4 invoice layouts.
enum InvoiceTemplate {
  business(
      'Business Invoice', 'Navy letterhead with a full-width billing table.'),
  trade(
      'Trade Invoice', 'Terracotta invoice header with alternating item rows.'),
  service('Service Invoice',
      'Green letterhead with room for service descriptions.'),
  taxRegister(
      'Violet Tax Register', 'Lavender bands and a ruled GST item register.');

  const InvoiceTemplate(this.displayName, this.description);

  final String displayName;
  final String description;

  static InvoiceTemplate fromString(String? value) => switch (value) {
        'classic' || 'trade' => trade,
        'compact' || 'service' => service,
        'industrial' || 'taxRegister' => taxRegister,
        _ => business,
      };
}

/// Setting keys allowlisted by DATABASE_SCHEMA.md.
class SettingKeys {
  static const String themeMode = 'theme_mode';
  static const String onboardingComplete = 'onboarding_complete';
  static const String invoiceTemplate = 'invoice_template';
}
