import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:offline_bill/database/app_database.dart';
import 'package:offline_bill/features/settings/data/drift_app_settings_repository.dart';
import 'package:offline_bill/features/settings/domain/app_settings.dart';

void main() {
  late AppDatabase db;
  late DriftAppSettingsRepository repository;
  const businessId = 'biz-settings-test';

  setUp(() async {
    db = AppDatabase(NativeDatabase.memory());
    repository = DriftAppSettingsRepository(db);

    // Create business profile for foreign key
    final now = DateTime.now().toUtc().millisecondsSinceEpoch;
    await db.into(db.businessProfileTable).insert(
          BusinessProfileTableCompanion(
            id: const Value(businessId),
            businessName: const Value('Settings Test Biz'),
            createdAt: Value(now),
            updatedAt: Value(now),
          ),
        );
  });

  tearDown(() async {
    await db.close();
  });

  group('DriftAppSettingsRepository', () {
    test('getThemeMode defaults to system when not configured', () async {
      final mode = await repository.getThemeMode(businessId);
      expect(mode, AppThemeMode.system);
    });

    test('setThemeMode persists and retrieves theme mode correctly', () async {
      await repository.setThemeMode(businessId, AppThemeMode.dark);
      expect(await repository.getThemeMode(businessId), AppThemeMode.dark);

      await repository.setThemeMode(businessId, AppThemeMode.light);
      expect(await repository.getThemeMode(businessId), AppThemeMode.light);

      await repository.setThemeMode(businessId, AppThemeMode.system);
      expect(await repository.getThemeMode(businessId), AppThemeMode.system);
    });

    test('watchThemeMode emits updates on theme change', () async {
      final stream = repository.watchThemeMode(businessId);
      final emissions = <AppThemeMode>[];
      final sub = stream.listen(emissions.add);

      await Future<void>.delayed(Duration.zero);
      expect(emissions.last, AppThemeMode.system);

      await repository.setThemeMode(businessId, AppThemeMode.dark);
      await Future<void>.delayed(Duration.zero);
      expect(emissions.last, AppThemeMode.dark);

      await sub.cancel();
    });

    test('isOnboardingComplete defaults to false and updates to true', () async {
      expect(await repository.isOnboardingComplete(businessId), isFalse);

      await repository.setOnboardingComplete(businessId, true);
      expect(await repository.isOnboardingComplete(businessId), isTrue);
    });
  });
}
