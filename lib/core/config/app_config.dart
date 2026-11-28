/// Central application configuration for OfflineBill.
class AppConfig {
  const AppConfig._();

  /// User-facing display name of the application.
  static const String appDisplayName = 'OfflineBill';

  /// Internal package / application identifier.
  static const String applicationId = 'com.offlinebill.app';

  /// Semantic version string.
  static const String appVersion = '1.3.1';

  /// Build number.
  static const int buildNumber = 5;

  /// Minimum supported Android SDK version (Android 7.0 Nougat).
  /// Chosen to support Java 17 / modern language desugaring,
  /// native SQLite libraries, and SAF without legacy workarounds.
  static const int minAndroidSdk = 24;

  /// Target Android SDK version.
  static const int targetAndroidSdk = 36;

  /// Default currency code for MVP (Indian Rupee).
  static const String defaultCurrencyCode = 'INR';

  /// Default currency symbol for MVP.
  static const String defaultCurrencySymbol = '₹';

  /// Explicit offline-only flag: no remote servers, syncing, or telemetry.
  static const bool offlineOnly = true;
}
