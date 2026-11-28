import 'package:drift/drift.dart';
import 'package:offline_bill/core/money/money.dart';
import 'package:offline_bill/database/app_database.dart';
import 'package:offline_bill/features/services/domain/product_service.dart';
import 'package:offline_bill/features/services/domain/product_service_repository.dart';

/// Drift implementation of [ProductServiceRepository].
class DriftProductServiceRepository implements ProductServiceRepository {
  const DriftProductServiceRepository(this._db);

  final AppDatabase _db;

  @override
  Future<ProductService> createProductService(ProductService item) async {
    await _db.into(_db.productsServicesTable).insert(
          ProductsServicesTableCompanion(
            id: Value(item.id),
            businessId: Value(item.businessId),
            name: Value(item.name),
            description: Value(item.description),
            unitLabel: Value(item.unitLabel),
            defaultUnitPricePaise: Value(item.defaultUnitPrice.paise),
            kind: Value(item.kind),
            isArchived: Value(item.isArchived),
            createdAt: Value(item.createdAt),
            updatedAt: Value(item.updatedAt),
          ),
        );
    return item;
  }

  @override
  Future<void> updateProductService(ProductService item) async {
    await (_db.update(_db.productsServicesTable)
          ..where((tbl) => tbl.id.equals(item.id)))
        .write(
      ProductsServicesTableCompanion(
        name: Value(item.name),
        description: Value(item.description),
        unitLabel: Value(item.unitLabel),
        defaultUnitPricePaise: Value(item.defaultUnitPrice.paise),
        kind: Value(item.kind),
        isArchived: Value(item.isArchived),
        updatedAt: Value(item.updatedAt),
      ),
    );
  }

  @override
  Future<void> archiveProductService(String id) async {
    final now = DateTime.now().toUtc().millisecondsSinceEpoch;
    await (_db.update(_db.productsServicesTable)..where((tbl) => tbl.id.equals(id)))
        .write(
      ProductsServicesTableCompanion(
        isArchived: const Value(true),
        updatedAt: Value(now),
      ),
    );
  }

  @override
  Future<void> unarchiveProductService(String id) async {
    final now = DateTime.now().toUtc().millisecondsSinceEpoch;
    await (_db.update(_db.productsServicesTable)..where((tbl) => tbl.id.equals(id)))
        .write(
      ProductsServicesTableCompanion(
        isArchived: const Value(false),
        updatedAt: Value(now),
      ),
    );
  }

  @override
  Future<ProductService?> getProductServiceById(String id) async {
    final query = _db.select(_db.productsServicesTable)
      ..where((tbl) => tbl.id.equals(id))
      ..limit(1);
    final row = await query.getSingleOrNull();
    return row != null ? _mapRowToEntity(row) : null;
  }

  @override
  Future<List<ProductService>> getProductServices({
    required String businessId,
    bool includeArchived = false,
    String? searchQuery,
  }) async {
    final query = _buildQuery(
      businessId: businessId,
      includeArchived: includeArchived,
      searchQuery: searchQuery,
    );
    final rows = await query.get();
    return rows.map(_mapRowToEntity).toList();
  }

  @override
  Stream<List<ProductService>> watchProductServices({
    required String businessId,
    bool includeArchived = false,
    String? searchQuery,
  }) {
    final query = _buildQuery(
      businessId: businessId,
      includeArchived: includeArchived,
      searchQuery: searchQuery,
    );
    return query
        .watch()
        .map((rows) => rows.map(_mapRowToEntity).toList());
  }

  @override
  Future<bool> hasDuplicateName({
    required String businessId,
    required String name,
    String? excludeId,
  }) async {
    final trimmed = name.trim().toLowerCase();
    final query = _db.select(_db.productsServicesTable)
      ..where((tbl) {
        var predicate = tbl.businessId.equals(businessId) &
            tbl.name.lower().equals(trimmed);
        if (excludeId != null) {
          predicate = predicate & tbl.id.equals(excludeId).not();
        }
        return predicate;
      })
      ..limit(1);
    final match = await query.getSingleOrNull();
    return match != null;
  }

  SimpleSelectStatement<$ProductsServicesTableTable, ProductServiceRow> _buildQuery({
    required String businessId,
    bool includeArchived = false,
    String? searchQuery,
  }) {
    final query = _db.select(_db.productsServicesTable);
    query.where((tbl) {
      Expression<bool> predicate = tbl.businessId.equals(businessId);
      if (!includeArchived) {
        predicate = predicate & tbl.isArchived.equals(false);
      }
      if (searchQuery != null && searchQuery.trim().isNotEmpty) {
        final term = '%${searchQuery.trim().toLowerCase()}%';
        predicate = predicate &
            (tbl.name.lower().like(term) |
                tbl.description.lower().like(term));
      }
      return predicate;
    });
    query.orderBy([
      (tbl) => OrderingTerm(
            expression: tbl.name.collate(Collate.noCase),
            mode: OrderingMode.asc,
          ),
    ]);
    return query;
  }

  static ProductService _mapRowToEntity(ProductServiceRow row) {
    return ProductService(
      id: row.id,
      businessId: row.businessId,
      name: row.name,
      description: row.description,
      unitLabel: row.unitLabel,
      defaultUnitPrice: Money.fromPaise(row.defaultUnitPricePaise),
      kind: row.kind,
      isArchived: row.isArchived,
      createdAt: row.createdAt,
      updatedAt: row.updatedAt,
    );
  }
}
