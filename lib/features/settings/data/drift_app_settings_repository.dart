import 'dart:convert';
import 'package:drift/drift.dart';
import 'package:offline_bill/database/app_database.dart';
import 'package:offline_bill/features/settings/domain/app_settings.dart';
import 'package:offline_bill/features/settings/domain/app_settings_repository.dart';

/// Drift implementation of [AppSettingsRepository].
class DriftAppSettingsRepository implements AppSettingsRepository {
  const DriftAppSettingsRepository(this._db);

  final AppDatabase _db;

  @override
  Future<AppThemeMode> getThemeMode(String businessId) async {
    final query = _db.select(_db.appSettingsTable)
      ..where((tbl) =>
          tbl.businessId.equals(businessId) &
          tbl.settingKey.equals(SettingKeys.themeMode));
    final row = await query.getSingleOrNull();
    if (row == null) return AppThemeMode.system;

    try {
      final decoded = jsonDecode(row.valueJson);
      if (decoded is String) {
        return AppThemeMode.fromString(decoded);
      }
      return AppThemeMode.system;
    } catch (_) {
      return AppThemeMode.system;
    }
  }

  @override
  Future<void> setThemeMode(String businessId, AppThemeMode mode) async {
    final now = DateTime.now().toUtc().millisecondsSinceEpoch;
    await _db.into(_db.appSettingsTable).insertOnConflictUpdate(
          AppSettingsTableCompanion(
            businessId: Value(businessId),
            settingKey: const Value(SettingKeys.themeMode),
            valueJson: Value(jsonEncode(mode.name)),
            createdAt: Value(now),
            updatedAt: Value(now),
          ),
        );
  }

  @override
  Stream<AppThemeMode> watchThemeMode(String businessId) {
    final query = _db.select(_db.appSettingsTable)
      ..where((tbl) =>
          tbl.businessId.equals(businessId) &
          tbl.settingKey.equals(SettingKeys.themeMode));
    return query.watchSingleOrNull().map((row) {
      if (row == null) return AppThemeMode.system;
      try {
        final decoded = jsonDecode(row.valueJson);
        if (decoded is String) {
          return AppThemeMode.fromString(decoded);
        }
        return AppThemeMode.system;
      } catch (_) {
        return AppThemeMode.system;
      }
    });
  }

  @override
  Future<bool> isOnboardingComplete(String businessId) async {
    final query = _db.select(_db.appSettingsTable)
      ..where((tbl) =>
          tbl.businessId.equals(businessId) &
          tbl.settingKey.equals(SettingKeys.onboardingComplete));
    final row = await query.getSingleOrNull();
    if (row == null) return false;

    try {
      final decoded = jsonDecode(row.valueJson);
      return decoded == true;
    } catch (_) {
      return false;
    }
  }

  @override
  Future<void> setOnboardingComplete(String businessId, bool complete) async {
    final now = DateTime.now().toUtc().millisecondsSinceEpoch;
    await _db.into(_db.appSettingsTable).insertOnConflictUpdate(
          AppSettingsTableCompanion(
            businessId: Value(businessId),
            settingKey: const Value(SettingKeys.onboardingComplete),
            valueJson: Value(jsonEncode(complete)),
            createdAt: Value(now),
            updatedAt: Value(now),
          ),
        );
  }

  @override
  Future<InvoiceTemplate> getInvoiceTemplate(String businessId) async {
    final query = _db.select(_db.appSettingsTable)
      ..where((tbl) =>
          tbl.businessId.equals(businessId) &
          tbl.settingKey.equals(SettingKeys.invoiceTemplate));
    final row = await query.getSingleOrNull();
    if (row == null) return InvoiceTemplate.business;

    try {
      final decoded = jsonDecode(row.valueJson);
      if (decoded is String) {
        return InvoiceTemplate.fromString(decoded);
      }
      return InvoiceTemplate.business;
    } catch (_) {
      return InvoiceTemplate.business;
    }
  }

  @override
  Future<void> setInvoiceTemplate(
    String businessId,
    InvoiceTemplate template,
  ) async {
    final now = DateTime.now().toUtc().millisecondsSinceEpoch;
    await _db.into(_db.appSettingsTable).insertOnConflictUpdate(
          AppSettingsTableCompanion(
            businessId: Value(businessId),
            settingKey: const Value(SettingKeys.invoiceTemplate),
            valueJson: Value(jsonEncode(template.name)),
            createdAt: Value(now),
            updatedAt: Value(now),
          ),
        );
  }

  @override
  Stream<InvoiceTemplate> watchInvoiceTemplate(String businessId) {
    final query = _db.select(_db.appSettingsTable)
      ..where((tbl) =>
          tbl.businessId.equals(businessId) &
          tbl.settingKey.equals(SettingKeys.invoiceTemplate));
    return query.watchSingleOrNull().map((row) {
      if (row == null) return InvoiceTemplate.business;
      try {
        final decoded = jsonDecode(row.valueJson);
        if (decoded is String) {
          return InvoiceTemplate.fromString(decoded);
        }
        return InvoiceTemplate.business;
      } catch (_) {
        return InvoiceTemplate.business;
      }
    });
  }
}
