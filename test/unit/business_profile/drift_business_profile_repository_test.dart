import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:offline_bill/database/app_database.dart';
import 'package:offline_bill/features/business_profile/data/drift_business_profile_repository.dart';
import 'package:offline_bill/features/business_profile/domain/business_profile.dart';

void main() {
  late AppDatabase db;
  late DriftBusinessProfileRepository repository;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    repository = DriftBusinessProfileRepository(db);
  });

  tearDown(() async {
    await db.close();
  });

  group('DriftBusinessProfileRepository', () {
    test('getProfile returns null when no profile exists', () async {
      final profile = await repository.getProfile();
      expect(profile, isNull);
    });

    test('createProfile persists business profile and initializes sequence row to 1', () async {
      final now = DateTime.now().toUtc().millisecondsSinceEpoch;
      final profile = BusinessProfile(
        id: 'bp-test-1',
        businessName: 'Apex Services',
        phone: '+91 9999999999',
        email: 'info@apex.com',
        invoicePrefix: 'APX',
        defaultTerms: 'Net 30',
        createdAt: now,
        updatedAt: now,
      );

      final created = await repository.createProfile(profile);
      expect(created.id, profile.id);

      // Verify profile is readable
      final retrieved = await repository.getProfile();
      expect(retrieved, isNotNull);
      expect(retrieved!.id, profile.id);
      expect(retrieved.businessName, 'Apex Services');
      expect(retrieved.invoicePrefix, 'APX');

      // Verify sequence row is created atomically with nextValue = 1
      final sequence = await repository.getSequence(profile.id);
      expect(sequence.businessId, profile.id);
      expect(sequence.nextValue, 1);
    });

    test('updateProfile updates attributes while preserving ID and creation timestamp', () async {
      final t1 = DateTime.now().toUtc().millisecondsSinceEpoch;
      final profile = BusinessProfile(
        id: 'bp-test-2',
        businessName: 'Old Name',
        invoicePrefix: 'OLD',
        createdAt: t1,
        updatedAt: t1,
      );

      await repository.createProfile(profile);

      final t2 = t1 + 5000;
      final updated = profile.copyWith(
        businessName: 'New Name',
        phone: '+91 8888888888',
        invoicePrefix: 'NEW',
        updatedAt: t2,
      );

      await repository.updateProfile(updated);

      final retrieved = await repository.getProfile();
      expect(retrieved!.businessName, 'New Name');
      expect(retrieved.phone, '+91 8888888888');
      expect(retrieved.invoicePrefix, 'NEW');
      expect(retrieved.createdAt, t1);
      expect(retrieved.updatedAt, t2);
    });

    test('watchProfile emits live updates as profile changes', () async {
      final stream = repository.watchProfile();
      final emissions = <BusinessProfile?>[];
      final sub = stream.listen(emissions.add);

      await Future<void>.delayed(Duration.zero);
      expect(emissions.last, isNull);

      final now = DateTime.now().toUtc().millisecondsSinceEpoch;
      final profile = BusinessProfile(
        id: 'bp-stream-test',
        businessName: 'Stream Business',
        createdAt: now,
        updatedAt: now,
      );
      await repository.createProfile(profile);

      await Future<void>.delayed(Duration.zero);
      expect(emissions.last?.businessName, 'Stream Business');

      final updated = profile.copyWith(businessName: 'Updated Stream Business');
      await repository.updateProfile(updated);

      await Future<void>.delayed(Duration.zero);
      expect(emissions.last?.businessName, 'Updated Stream Business');

      await sub.cancel();
    });
  });
}
