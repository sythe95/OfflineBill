import 'package:offline_bill/features/settings/domain/app_settings.dart';

/// Repository interface for business-scoped application settings.
abstract interface class AppSettingsRepository {
  /// Retrieves the persisted theme mode for the given [businessId].
  Future<AppThemeMode> getThemeMode(String businessId);

  /// Persists the selected theme mode for the given [businessId].
  Future<void> setThemeMode(String businessId, AppThemeMode mode);

  /// Watches theme mode changes for the given [businessId].
  Stream<AppThemeMode> watchThemeMode(String businessId);

  /// Checks if onboarding is marked complete.
  Future<bool> isOnboardingComplete(String businessId);

  /// Sets the onboarding completion status.
  Future<void> setOnboardingComplete(String businessId, bool complete);

  /// Retrieves the persisted invoice template for the given [businessId].
  Future<InvoiceTemplate> getInvoiceTemplate(String businessId);

  /// Persists the selected invoice template for the given [businessId].
  Future<void> setInvoiceTemplate(String businessId, InvoiceTemplate template);

  /// Watches invoice template changes for the given [businessId].
  Stream<InvoiceTemplate> watchInvoiceTemplate(String businessId);
}
