import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:offline_bill/app/router.dart';
import 'package:offline_bill/app/theme/app_theme.dart';
import 'package:offline_bill/core/config/app_config.dart';
import 'package:offline_bill/features/backup/application/backup_reminders.dart';
import 'package:offline_bill/features/settings/application/settings_providers.dart';
import 'package:offline_bill/features/settings/domain/app_settings.dart';

/// Root widget for the OfflineBill application.
class OfflineBillApp extends ConsumerStatefulWidget {
  const OfflineBillApp({super.key});

  @override
  ConsumerState<OfflineBillApp> createState() => _OfflineBillAppState();
}

class _OfflineBillAppState extends ConsumerState<OfflineBillApp> with WidgetsBindingObserver {
  static const _exitWindow = Duration(seconds: 2);
  final _scaffoldMessengerKey = GlobalKey<ScaffoldMessengerState>();
  Timer? _exitTimer;

  bool get _isAndroid => !kIsWeb && defaultTargetPlatform == TargetPlatform.android;

  late final _routerConfig = RouterConfig(
    routeInformationProvider: appRouter.routeInformationProvider,
    routeInformationParser: appRouter.routeInformationParser,
    routerDelegate: appRouter.routerDelegate,
    backButtonDispatcher: _AppBackButtonDispatcher(_handleUnhandledBack),
  );

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    appRouter.routeInformationProvider.addListener(_resetExitConfirmation);
    backupPlatformChannel.setMethodCallHandler((call) async {
      if (call.method == 'openBackup') _openBackup();
    });
    WidgetsBinding.instance.addPostFrameCallback((_) => _takeReminderLaunch());
  }

  Future<void> _takeReminderLaunch() async {
    if (!mounted) return;
    try {
      if (await backupPlatformChannel.invokeMethod<bool>('takeReminderLaunch') == true) {
        _openBackup();
      }
    } on MissingPluginException {
      // The Android channel is unavailable in widget tests.
    }
  }

  void _openBackup() {
    if (mounted && appRouter.state.uri.path != '/settings/backup') {
      appRouter.pushNamed('backup-restore');
    }
  }

  void _resetExitConfirmation() {
    _exitTimer?.cancel();
    _exitTimer = null;
  }

  Future<bool> _handleUnhandledBack() async {
    if (!mounted || !_isAndroid) return false;
    if (_exitTimer != null) {
      _resetExitConfirmation();
      _scaffoldMessengerKey.currentState?.removeCurrentSnackBar();
      await SystemNavigator.pop();
      return true;
    }

    _exitTimer = Timer(_exitWindow, _resetExitConfirmation);
    _scaffoldMessengerKey.currentState
      ?..clearSnackBars()
      ..showSnackBar(const SnackBar(
        content: Text('Press Back again to exit OfflineBill'),
        duration: _exitWindow,
      ));
    return true;
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      ref.invalidate(backupReminderStatusProvider);
      if (_isAndroid) SystemNavigator.setFrameworkHandlesBack(true);
    } else {
      _resetExitConfirmation();
    }
  }

  @override
  void dispose() {
    _resetExitConfirmation();
    appRouter.routeInformationProvider.removeListener(_resetExitConfirmation);
    backupPlatformChannel.setMethodCallHandler(null);
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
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
      scaffoldMessengerKey: _scaffoldMessengerKey,
      routerConfig: _routerConfig,
      // Android must deliver Back to Flutter even when the router has no page to pop.
      onNavigationNotification: _isAndroid
          ? (_) {
              if (WidgetsBinding.instance.lifecycleState != AppLifecycleState.detached) {
                SystemNavigator.setFrameworkHandlesBack(true);
              }
              return true;
            }
          : null,
    );
  }
}

class _AppBackButtonDispatcher extends RootBackButtonDispatcher {
  _AppBackButtonDispatcher(this.onUnhandledBack);

  final Future<bool> Function() onUnhandledBack;

  @override
  Future<bool> didPopRoute() async {
    if (await super.didPopRoute()) return true;
    return onUnhandledBack();
  }
}
