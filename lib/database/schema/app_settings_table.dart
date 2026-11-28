import 'package:drift/drift.dart';

/// Drift table representation for `app_settings`.
///
/// Follows DATABASE_SCHEMA.md:
/// - Business-scoped settings (e.g. theme_mode, onboarding_complete).
/// - Composite primary key `(business_id, setting_key)`.
@DataClassName('AppSettingRow')
class AppSettingsTable extends Table {
  @override
  String get tableName => 'app_settings';

  @override
  Set<Column> get primaryKey => {businessId, settingKey};

  TextColumn get businessId => text().customConstraint(
        'NOT NULL REFERENCES business_profile(id) ON DELETE CASCADE',
      )();
  TextColumn get settingKey => text()();
  TextColumn get valueJson => text()();
  IntColumn get createdAt => integer()();
  IntColumn get updatedAt => integer()();
}
