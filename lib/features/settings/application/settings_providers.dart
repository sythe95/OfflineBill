import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:offline_bill/features/business_profile/application/business_profile_providers.dart';
import 'package:offline_bill/features/settings/data/drift_app_settings_repository.dart';
import 'package:offline_bill/features/settings/domain/app_settings.dart';
import 'package:offline_bill/features/settings/domain/app_settings_repository.dart';

/// App settings repository provider.
final appSettingsRepositoryProvider = Provider<AppSettingsRepository>((ref) {
  final db = ref.watch(appDatabaseProvider);
  return DriftAppSettingsRepository(db);
});

/// Theme mode notifier coordinating with the active business profile and persisting changes.
class ThemeModeNotifier extends Notifier<AppThemeMode> {
  @override
  AppThemeMode build() {
    return AppThemeMode.system;
  }

  void setThemeMode(AppThemeMode mode) {
    state = mode;
    final businessId = ref.read(businessProfileStreamProvider).value?.id;
    if (businessId != null) {
      ref.read(appSettingsRepositoryProvider).setThemeMode(businessId, mode);
    }
  }
}

/// Provider for the theme mode notifier.
final themeModeNotifierProvider =
    NotifierProvider<ThemeModeNotifier, AppThemeMode>(ThemeModeNotifier.new);

/// Stream provider for the persisted invoice template.
final invoiceTemplateStreamProvider = StreamProvider<InvoiceTemplate>((ref) {
  final profile = ref.watch(businessProfileStreamProvider).value;
  if (profile == null) return Stream.value(InvoiceTemplate.business);
  final repo = ref.watch(appSettingsRepositoryProvider);
  return repo.watchInvoiceTemplate(profile.id);
});

/// Invoice template notifier coordinating with the active business profile.
class InvoiceTemplateNotifier extends Notifier<InvoiceTemplate> {
  @override
  InvoiceTemplate build() {
    return InvoiceTemplate.business;
  }

  Future<void> setTemplate(InvoiceTemplate template) async {
    state = template;
    final businessId = ref.read(businessProfileStreamProvider).value?.id;
    if (businessId != null) {
      await ref
          .read(appSettingsRepositoryProvider)
          .setInvoiceTemplate(businessId, template);
    }
  }
}

/// Provider for the invoice template notifier.
final invoiceTemplateNotifierProvider =
    NotifierProvider<InvoiceTemplateNotifier, InvoiceTemplate>(
  InvoiceTemplateNotifier.new,
);
