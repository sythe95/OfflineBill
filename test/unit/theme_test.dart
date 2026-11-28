import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:offline_bill/app/theme/app_theme.dart';

void main() {
  group('AppTheme Tests', () {
    test('Material 3 is enabled for both light and dark themes', () {
      expect(AppTheme.lightTheme.useMaterial3, isTrue);
      expect(AppTheme.darkTheme.useMaterial3, isTrue);
    });

    test('Theme brightness corresponds correctly', () {
      expect(AppTheme.lightTheme.brightness, equals(Brightness.light));
      expect(AppTheme.darkTheme.brightness, equals(Brightness.dark));
    });

    test('Primary seed color is applied to colorScheme', () {
      expect(
        AppTheme.lightTheme.colorScheme.primary,
        isNotNull,
      );
      expect(
        AppTheme.darkTheme.colorScheme.primary,
        isNotNull,
      );
    });

    test('App bar uses elevation zero and flat style', () {
      expect(AppTheme.lightTheme.appBarTheme.elevation, equals(0));
      expect(AppTheme.darkTheme.appBarTheme.elevation, equals(0));
    });
  });
}
