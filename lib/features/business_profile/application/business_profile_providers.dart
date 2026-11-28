import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:offline_bill/database/app_database.dart';
import 'package:offline_bill/features/business_profile/data/drift_business_profile_repository.dart';
import 'package:offline_bill/features/business_profile/domain/business_profile.dart';
import 'package:offline_bill/features/business_profile/domain/business_profile_repository.dart';

/// Central database provider.
final appDatabaseProvider = Provider<AppDatabase>((ref) {
  final db = AppDatabase();
  ref.onDispose(() => db.close());
  return db;
});

/// Business profile repository provider.
final businessProfileRepositoryProvider =
    Provider<BusinessProfileRepository>((ref) {
  final db = ref.watch(appDatabaseProvider);
  return DriftBusinessProfileRepository(db);
});

/// Stream provider for the active business profile.
final businessProfileStreamProvider = StreamProvider<BusinessProfile?>((ref) {
  final repository = ref.watch(businessProfileRepositoryProvider);
  return repository.watchProfile();
});
