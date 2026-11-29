import 'package:flutter_test/flutter_test.dart';
import 'package:offline_bill/core/config/app_config.dart';

void main() {
  group('AppConfig Tests', () {
    test('Configures correct application identifiers and defaults', () {
      expect(AppConfig.appDisplayName, equals('OfflineBill'));
      expect(AppConfig.applicationId, equals('com.offlinebill.app'));
      expect(AppConfig.appVersion, equals('1.3.2'));
      expect(AppConfig.buildNumber, equals(7));
    });

    test('Ensures Android SDK requirements match technical decisions', () {
      expect(AppConfig.minAndroidSdk, equals(24));
      expect(AppConfig.targetAndroidSdk, equals(36));
    });

    test('Ensures offline-first and INR currency constraints', () {
      expect(AppConfig.offlineOnly, isTrue);
      expect(AppConfig.defaultCurrencyCode, equals('INR'));
      expect(AppConfig.defaultCurrencySymbol, equals('₹'));
    });
  });
}
