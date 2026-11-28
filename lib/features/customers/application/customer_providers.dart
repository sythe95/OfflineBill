import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:offline_bill/features/business_profile/application/business_profile_providers.dart';
import 'package:offline_bill/features/customers/data/drift_customer_repository.dart';
import 'package:offline_bill/features/customers/domain/customer.dart';
import 'package:offline_bill/features/customers/domain/customer_repository.dart';

/// Provider for CustomerRepository.
final customerRepositoryProvider = Provider<CustomerRepository>((ref) {
  final db = ref.watch(appDatabaseProvider);
  return DriftCustomerRepository(db);
});

/// Search query state for customer list.
class CustomerSearchQueryNotifier extends Notifier<String> {
  @override
  String build() => '';

  void setQuery(String query) => state = query;
  void clear() => state = '';
}

final customerSearchQueryProvider =
    NotifierProvider<CustomerSearchQueryNotifier, String>(
  CustomerSearchQueryNotifier.new,
);

/// Filter toggle for archived customers.
class CustomerIncludeArchivedNotifier extends Notifier<bool> {
  @override
  bool build() => false;

  void toggle() => state = !state;
  void setInclude(bool value) => state = value;
}

final customerIncludeArchivedProvider =
    NotifierProvider<CustomerIncludeArchivedNotifier, bool>(
  CustomerIncludeArchivedNotifier.new,
);

/// Live stream provider of customers for the active business.
final customersStreamProvider = StreamProvider<List<Customer>>((ref) {
  final repository = ref.watch(customerRepositoryProvider);
  final profileAsync = ref.watch(businessProfileStreamProvider);
  final profile = profileAsync.value;

  if (profile == null) {
    return Stream.value(const <Customer>[]);
  }

  final searchQuery = ref.watch(customerSearchQueryProvider);
  final includeArchived = ref.watch(customerIncludeArchivedProvider);

  return repository.watchCustomers(
    businessId: profile.id,
    includeArchived: includeArchived,
    searchQuery: searchQuery,
  );
});

/// Fetches a single customer by ID.
final customerByIdProvider =
    FutureProvider.family<Customer?, String>((ref, id) {
  final repository = ref.watch(customerRepositoryProvider);
  return repository.getCustomerById(id);
});
