import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:offline_bill/features/business_profile/application/business_profile_providers.dart';
import 'package:offline_bill/features/services/data/drift_product_service_repository.dart';
import 'package:offline_bill/features/services/domain/product_service.dart';
import 'package:offline_bill/features/services/domain/product_service_repository.dart';

/// Provider for ProductServiceRepository.
final productServiceRepositoryProvider =
    Provider<ProductServiceRepository>((ref) {
  final db = ref.watch(appDatabaseProvider);
  return DriftProductServiceRepository(db);
});

/// Search query state for services list.
class ServiceSearchQueryNotifier extends Notifier<String> {
  @override
  String build() => '';

  void setQuery(String query) => state = query;
  void clear() => state = '';
}

final serviceSearchQueryProvider =
    NotifierProvider<ServiceSearchQueryNotifier, String>(
  ServiceSearchQueryNotifier.new,
);

/// Filter toggle for archived services.
class ServiceIncludeArchivedNotifier extends Notifier<bool> {
  @override
  bool build() => false;

  void toggle() => state = !state;
  void setInclude(bool value) => state = value;
}

final serviceIncludeArchivedProvider =
    NotifierProvider<ServiceIncludeArchivedNotifier, bool>(
  ServiceIncludeArchivedNotifier.new,
);

/// Live stream provider of catalogue services for the active business.
final servicesStreamProvider = StreamProvider<List<ProductService>>((ref) {
  final repository = ref.watch(productServiceRepositoryProvider);
  final profileAsync = ref.watch(businessProfileStreamProvider);
  final profile = profileAsync.value;

  if (profile == null) {
    return Stream.value(const <ProductService>[]);
  }

  final searchQuery = ref.watch(serviceSearchQueryProvider);
  final includeArchived = ref.watch(serviceIncludeArchivedProvider);

  return repository.watchProductServices(
    businessId: profile.id,
    includeArchived: includeArchived,
    searchQuery: searchQuery,
  );
});

/// Fetches a single catalogue item by ID.
final serviceByIdProvider =
    FutureProvider.family<ProductService?, String>((ref, id) {
  final repository = ref.watch(productServiceRepositoryProvider);
  return repository.getProductServiceById(id);
});
