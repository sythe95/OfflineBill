import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:offline_bill/app/app.dart';
import 'package:offline_bill/core/logging/app_logger.dart';

/// Bootstraps the application with global error handling, bundled
/// license registration, logging, and Riverpod ProviderScope configuration.
Future<void> bootstrap() async {
  // Ensure engine bindings are initialized
  WidgetsFlutterBinding.ensureInitialized();

  // Register the app and bundled font licenses for the Open-Source Licenses page.
  LicenseRegistry.addLicense(() async* {
    yield LicenseEntryWithLineBreaks(
      const <String>['OfflineBill (GPL-3.0-only)'],
      await rootBundle.loadString('LICENSE'),
    );
    final licenseText = await rootBundle.loadString('assets/fonts/roboto_license.txt');
    yield LicenseEntryWithLineBreaks(
      <String>['Roboto Font (Google Fonts)'],
      licenseText,
    );
  });

  // Register Flutter framework error handler
  FlutterError.onError = (FlutterErrorDetails details) {
    AppLogger.error(
      'FlutterError',
      category: 'UI_FRAMEWORK',
      error: details.exceptionAsString(),
      stackTrace: details.stack,
    );
  };

  // Register platform dispatcher unhandled error handler
  PlatformDispatcher.instance.onError = (Object error, StackTrace stack) {
    AppLogger.error(
      'PlatformDispatcherError',
      category: 'UNHANDLED_ASYNC',
      error: error.toString(),
      stackTrace: stack,
    );
    return true;
  };

  AppLogger.info('Bootstrap', details: 'Application initialization starting.');

  // Run app inside root ProviderScope
  runApp(
    const ProviderScope(
      child: OfflineBillApp(),
    ),
  );
}
