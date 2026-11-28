import 'package:offline_bill/features/customers/domain/customer.dart';

/// Repository interface for Customer management.
abstract class CustomerRepository {
  /// Creates a new customer record.
  Future<Customer> createCustomer(Customer customer);

  /// Updates an existing customer record.
  Future<void> updateCustomer(Customer customer);

  /// Soft-archives a customer record (`is_archived = 1`).
  Future<void> archiveCustomer(String id);

  /// Restores a soft-archived customer record (`is_archived = 0`).
  Future<void> unarchiveCustomer(String id);

  /// Retrieves a single customer by [id], or null if not found.
  Future<Customer?> getCustomerById(String id);

  /// One-time fetch of customers for [businessId], filtered by archive status and optional search term.
  Future<List<Customer>> getCustomers({
    required String businessId,
    bool includeArchived = false,
    String? searchQuery,
  });

  /// Real-time stream of customers for [businessId], filtered by archive status and optional search term.
  Stream<List<Customer>> watchCustomers({
    required String businessId,
    bool includeArchived = false,
    String? searchQuery,
  });

  /// Checks if another customer with [displayName] (case-insensitive) already exists in [businessId].
  Future<bool> hasDuplicateDisplayName({
    required String businessId,
    required String displayName,
    String? excludeCustomerId,
  });
}
