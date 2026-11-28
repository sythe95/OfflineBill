import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:offline_bill/app/router.dart';
import 'package:offline_bill/app/theme/app_theme.dart';
import 'package:offline_bill/core/config/app_config.dart';
import 'package:offline_bill/features/settings/application/settings_providers.dart';
import 'package:offline_bill/features/settings/domain/app_settings.dart';

/// Root widget for the OfflineBill application.
class OfflineBillApp extends ConsumerWidget {
  const OfflineBillApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final appThemeMode = ref.watch(themeModeNotifierProvider);

    final ThemeMode themeMode = switch (appThemeMode) {
      AppThemeMode.system => ThemeMode.system,
      AppThemeMode.light => ThemeMode.light,
      AppThemeMode.dark => ThemeMode.dark,
    };

    return MaterialApp.router(
      title: AppConfig.appDisplayName,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: themeMode,
      routerConfig: appRouter,
    );
  }
}
