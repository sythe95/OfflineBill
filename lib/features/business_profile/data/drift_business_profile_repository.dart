import 'package:drift/drift.dart';
import 'package:offline_bill/database/app_database.dart';
import 'package:offline_bill/features/business_profile/domain/business_profile.dart';
import 'package:offline_bill/features/business_profile/domain/business_profile_repository.dart';
import 'package:offline_bill/features/business_profile/domain/invoice_sequence.dart';

/// Drift implementation of [BusinessProfileRepository].
class DriftBusinessProfileRepository implements BusinessProfileRepository {
  const DriftBusinessProfileRepository(this._db);

  final AppDatabase _db;

  @override
  Future<BusinessProfile?> getProfile() async {
    final query = _db.select(_db.businessProfileTable)..limit(1);
    final row = await query.getSingleOrNull();
    if (row == null) return null;
    return _mapRowToEntity(row);
  }

  @override
  Stream<BusinessProfile?> watchProfile() {
    final query = _db.select(_db.businessProfileTable)..limit(1);
    return query
        .watchSingleOrNull()
        .map((row) => row != null ? _mapRowToEntity(row) : null);
  }

  @override
  Future<BusinessProfile> createProfile(BusinessProfile profile) {
    return _db.transaction(() async {
      await _db.into(_db.businessProfileTable).insert(
            BusinessProfileTableCompanion(
              id: Value(profile.id),
              businessName: Value(profile.businessName),
              phone: Value(profile.phone),
              email: Value(profile.email),
              addressLine1: Value(profile.addressLine1),
              addressLine2: Value(profile.addressLine2),
              city: Value(profile.city),
              stateRegion: Value(profile.stateRegion),
              postalCode: Value(profile.postalCode),
              countryCode: Value(profile.countryCode),
              currencyCode: Value(profile.currencyCode),
              invoicePrefix: Value(profile.invoicePrefix),
              defaultTerms: Value(profile.defaultTerms),
              gstin: Value(profile.gstin),
              signatureImage: Value(profile.signatureImage),
              logoRelativePath: Value(profile.logoRelativePath),
              createdAt: Value(profile.createdAt),
              updatedAt: Value(profile.updatedAt),
            ),
          );

      // Create initial sequence row with next_value = 1
      await _db.into(_db.invoiceSequencesTable).insert(
            InvoiceSequencesTableCompanion(
              businessId: Value(profile.id),
              nextValue: const Value(1),
              updatedAt: Value(profile.createdAt),
            ),
          );

      return profile;
    });
  }

  @override
  Future<BusinessProfile> updateProfile(BusinessProfile profile) async {
    await (_db.update(_db.businessProfileTable)
          ..where((tbl) => tbl.id.equals(profile.id)))
        .write(
      BusinessProfileTableCompanion(
        businessName: Value(profile.businessName),
        phone: Value(profile.phone),
        email: Value(profile.email),
        addressLine1: Value(profile.addressLine1),
        addressLine2: Value(profile.addressLine2),
        city: Value(profile.city),
        stateRegion: Value(profile.stateRegion),
        postalCode: Value(profile.postalCode),
        countryCode: Value(profile.countryCode),
        currencyCode: Value(profile.currencyCode),
        invoicePrefix: Value(profile.invoicePrefix),
        defaultTerms: Value(profile.defaultTerms),
        gstin: Value(profile.gstin),
        signatureImage: Value(profile.signatureImage),
        logoRelativePath: Value(profile.logoRelativePath),
        updatedAt: Value(profile.updatedAt),
      ),
    );
    return profile;
  }

  @override
  Future<InvoiceSequence> getSequence(String businessId) async {
    final row = await (_db.select(_db.invoiceSequencesTable)
          ..where((tbl) => tbl.businessId.equals(businessId)))
        .getSingle();
    return InvoiceSequence(
      businessId: row.businessId,
      nextValue: row.nextValue,
      updatedAt: row.updatedAt,
    );
  }

  BusinessProfile _mapRowToEntity(BusinessProfileRow row) {
    return BusinessProfile(
      id: row.id,
      businessName: row.businessName,
      phone: row.phone,
      email: row.email,
      addressLine1: row.addressLine1,
      addressLine2: row.addressLine2,
      city: row.city,
      stateRegion: row.stateRegion,
      postalCode: row.postalCode,
      countryCode: row.countryCode,
      currencyCode: row.currencyCode,
      invoicePrefix: row.invoicePrefix,
      defaultTerms: row.defaultTerms,
      gstin: row.gstin,
      signatureImage: row.signatureImage,
      logoRelativePath: row.logoRelativePath,
      createdAt: row.createdAt,
      updatedAt: row.updatedAt,
    );
  }
}
