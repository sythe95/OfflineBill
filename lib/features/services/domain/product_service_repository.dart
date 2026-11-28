import 'package:offline_bill/features/services/domain/product_service.dart';

/// Repository interface for Product/Service catalogue management.
abstract class ProductServiceRepository {
  /// Creates a new catalogue item.
  Future<ProductService> createProductService(ProductService item);

  /// Updates an existing catalogue item.
  Future<void> updateProductService(ProductService item);

  /// Soft-archives a catalogue item (`is_archived = 1`).
  Future<void> archiveProductService(String id);

  /// Restores a soft-archived catalogue item (`is_archived = 0`).
  Future<void> unarchiveProductService(String id);

  /// Retrieves a single catalogue item by [id], or null if not found.
  Future<ProductService?> getProductServiceById(String id);

  /// One-time fetch of catalogue items for [businessId], filtered by archive status and optional search term.
  Future<List<ProductService>> getProductServices({
    required String businessId,
    bool includeArchived = false,
    String? searchQuery,
  });

  /// Real-time stream of catalogue items for [businessId], filtered by archive status and optional search term.
  Stream<List<ProductService>> watchProductServices({
    required String businessId,
    bool includeArchived = false,
    String? searchQuery,
  });

  /// Checks if another catalogue item with [name] (case-insensitive) already exists in [businessId].
  Future<bool> hasDuplicateName({
    required String businessId,
    required String name,
    String? excludeId,
  });
}
