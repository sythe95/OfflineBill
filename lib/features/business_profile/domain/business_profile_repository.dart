import 'package:offline_bill/features/business_profile/domain/business_profile.dart';
import 'package:offline_bill/features/business_profile/domain/invoice_sequence.dart';

/// Repository interface for business profile and invoice sequence persistence.
abstract interface class BusinessProfileRepository {
  /// Retrieves the active business profile, or `null` if none exists yet.
  Future<BusinessProfile?> getProfile();

  /// Watches the active business profile for changes.
  Stream<BusinessProfile?> watchProfile();

  /// Persists a new business profile and initializes its invoice sequence.
  Future<BusinessProfile> createProfile(BusinessProfile profile);

  /// Updates an existing business profile.
  Future<BusinessProfile> updateProfile(BusinessProfile profile);

  /// Retrieves the invoice sequence for the given [businessId].
  Future<InvoiceSequence> getSequence(String businessId);
}
