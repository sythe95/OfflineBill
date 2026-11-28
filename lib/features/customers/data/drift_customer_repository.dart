import 'package:drift/drift.dart';
import 'package:offline_bill/database/app_database.dart';
import 'package:offline_bill/features/customers/domain/customer.dart';
import 'package:offline_bill/features/customers/domain/customer_repository.dart';

/// Drift implementation of [CustomerRepository].
class DriftCustomerRepository implements CustomerRepository {
  const DriftCustomerRepository(this._db);

  final AppDatabase _db;

  @override
  Future<Customer> createCustomer(Customer customer) async {
    await _db.into(_db.customersTable).insert(
          CustomersTableCompanion(
            id: Value(customer.id),
            businessId: Value(customer.businessId),
            displayName: Value(customer.displayName),
            phone: Value(customer.phone),
            email: Value(customer.email),
            addressLine1: Value(customer.addressLine1),
            addressLine2: Value(customer.addressLine2),
            city: Value(customer.city),
            stateRegion: Value(customer.stateRegion),
            postalCode: Value(customer.postalCode),
            countryCode: Value(customer.countryCode),
            notes: Value(customer.notes),
            isArchived: Value(customer.isArchived),
            createdAt: Value(customer.createdAt),
            updatedAt: Value(customer.updatedAt),
          ),
        );
    return customer;
  }

  @override
  Future<void> updateCustomer(Customer customer) async {
    await (_db.update(_db.customersTable)
          ..where((tbl) => tbl.id.equals(customer.id)))
        .write(
      CustomersTableCompanion(
        displayName: Value(customer.displayName),
        phone: Value(customer.phone),
        email: Value(customer.email),
        addressLine1: Value(customer.addressLine1),
        addressLine2: Value(customer.addressLine2),
        city: Value(customer.city),
        stateRegion: Value(customer.stateRegion),
        postalCode: Value(customer.postalCode),
        countryCode: Value(customer.countryCode),
        notes: Value(customer.notes),
        isArchived: Value(customer.isArchived),
        updatedAt: Value(customer.updatedAt),
      ),
    );
  }

  @override
  Future<void> archiveCustomer(String id) async {
    final now = DateTime.now().toUtc().millisecondsSinceEpoch;
    await (_db.update(_db.customersTable)..where((tbl) => tbl.id.equals(id)))
        .write(
      CustomersTableCompanion(
        isArchived: const Value(true),
        updatedAt: Value(now),
      ),
    );
  }

  @override
  Future<void> unarchiveCustomer(String id) async {
    final now = DateTime.now().toUtc().millisecondsSinceEpoch;
    await (_db.update(_db.customersTable)..where((tbl) => tbl.id.equals(id)))
        .write(
      CustomersTableCompanion(
        isArchived: const Value(false),
        updatedAt: Value(now),
      ),
    );
  }

  @override
  Future<Customer?> getCustomerById(String id) async {
    final query = _db.select(_db.customersTable)
      ..where((tbl) => tbl.id.equals(id))
      ..limit(1);
    final row = await query.getSingleOrNull();
    return row != null ? _mapRowToEntity(row) : null;
  }

  @override
  Future<List<Customer>> getCustomers({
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
  Stream<List<Customer>> watchCustomers({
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
  Future<bool> hasDuplicateDisplayName({
    required String businessId,
    required String displayName,
    String? excludeCustomerId,
  }) async {
    final trimmed = displayName.trim().toLowerCase();
    final query = _db.select(_db.customersTable)
      ..where((tbl) {
        var predicate = tbl.businessId.equals(businessId) &
            tbl.displayName.lower().equals(trimmed);
        if (excludeCustomerId != null) {
          predicate = predicate & tbl.id.equals(excludeCustomerId).not();
        }
        return predicate;
      })
      ..limit(1);
    final match = await query.getSingleOrNull();
    return match != null;
  }

  SimpleSelectStatement<$CustomersTableTable, CustomerRow> _buildQuery({
    required String businessId,
    bool includeArchived = false,
    String? searchQuery,
  }) {
    final query = _db.select(_db.customersTable);
    query.where((tbl) {
      Expression<bool> predicate = tbl.businessId.equals(businessId);
      if (!includeArchived) {
        predicate = predicate & tbl.isArchived.equals(false);
      }
      if (searchQuery != null && searchQuery.trim().isNotEmpty) {
        final term = '%${searchQuery.trim().toLowerCase()}%';
        predicate = predicate &
            (tbl.displayName.lower().like(term) |
                tbl.phone.lower().like(term) |
                tbl.email.lower().like(term));
      }
      return predicate;
    });
    query.orderBy([
      (tbl) => OrderingTerm(
            expression: tbl.displayName.collate(Collate.noCase),
            mode: OrderingMode.asc,
          ),
    ]);
    return query;
  }

  static Customer _mapRowToEntity(CustomerRow row) {
    return Customer(
      id: row.id,
      businessId: row.businessId,
      displayName: row.displayName,
      phone: row.phone,
      email: row.email,
      addressLine1: row.addressLine1,
      addressLine2: row.addressLine2,
      city: row.city,
      stateRegion: row.stateRegion,
      postalCode: row.postalCode,
      countryCode: row.countryCode,
      notes: row.notes,
      isArchived: row.isArchived,
      createdAt: row.createdAt,
      updatedAt: row.updatedAt,
    );
  }
}
