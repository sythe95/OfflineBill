import 'package:meta/meta.dart';
import 'package:offline_bill/core/errors/app_failure.dart';

/// Customer entity.
///
/// Follows DATABASE_SCHEMA.md and PRD.md:
/// - Represents a client/customer record owned by a business profile.
/// - Identified by unique UUID [id].
/// - Soft-archived with [isArchived]; never hard-deleted if referenced.
@immutable
class Customer {
  Customer({
    required this.id,
    required this.businessId,
    required String displayName,
    String? phone,
    String? email,
    String? addressLine1,
    String? addressLine2,
    String? city,
    String? stateRegion,
    String? postalCode,
    String? countryCode,
    String? notes,
    this.isArchived = false,
    required this.createdAt,
    required this.updatedAt,
  })  : displayName = displayName.trim(),
        phone = _trimOrNull(phone),
        email = _trimOrNull(email),
        addressLine1 = _trimOrNull(addressLine1),
        addressLine2 = _trimOrNull(addressLine2),
        city = _trimOrNull(city),
        stateRegion = _trimOrNull(stateRegion),
        postalCode = _trimOrNull(postalCode),
        countryCode = _trimOrNull(countryCode),
        notes = _trimOrNull(notes) {
    if (this.displayName.isEmpty) {
      throw const ValidationFailure(
        message: 'Customer name is required',
        code: 'EMPTY_CUSTOMER_NAME',
      );
    }
    if (this.displayName.length > 200) {
      throw const ValidationFailure(
        message: 'Customer name cannot exceed 200 characters',
        code: 'CUSTOMER_NAME_TOO_LONG',
      );
    }
    if (this.email != null && this.email!.isNotEmpty) {
      final emailRegex =
          RegExp(r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$');
      if (!emailRegex.hasMatch(this.email!)) {
        throw ValidationFailure(
          message: 'Invalid email address format: "${this.email}"',
          code: 'INVALID_EMAIL_FORMAT',
        );
      }
    }
  }

  static String? _trimOrNull(String? value) {
    if (value == null) return null;
    final trimmed = value.trim();
    return trimmed.isEmpty ? null : trimmed;
  }

  final String id;
  final String businessId;
  final String displayName;
  final String? phone;
  final String? email;
  final String? addressLine1;
  final String? addressLine2;
  final String? city;
  final String? stateRegion;
  final String? postalCode;
  final String? countryCode;
  final String? notes;
  final bool isArchived;
  final int createdAt;
  final int updatedAt;

  String? get billingAddress {
    final parts = [addressLine1, addressLine2, city, stateRegion, postalCode]
        .whereType<String>()
        .toList();
    if (parts.isEmpty) return null;
    if (countryCode != null) parts.add(countryCode!);
    return parts.join(', ');
  }

  Customer copyWith({
    String? displayName,
    String? phone,
    String? email,
    String? addressLine1,
    String? addressLine2,
    String? city,
    String? stateRegion,
    String? postalCode,
    String? countryCode,
    String? notes,
    bool? isArchived,
    int? updatedAt,
  }) {
    return Customer(
      id: id,
      businessId: businessId,
      displayName: displayName ?? this.displayName,
      phone: phone ?? this.phone,
      email: email ?? this.email,
      addressLine1: addressLine1 ?? this.addressLine1,
      addressLine2: addressLine2 ?? this.addressLine2,
      city: city ?? this.city,
      stateRegion: stateRegion ?? this.stateRegion,
      postalCode: postalCode ?? this.postalCode,
      countryCode: countryCode ?? this.countryCode,
      notes: notes ?? this.notes,
      isArchived: isArchived ?? this.isArchived,
      createdAt: createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Customer &&
          id == other.id &&
          businessId == other.businessId &&
          displayName == other.displayName &&
          phone == other.phone &&
          email == other.email &&
          addressLine1 == other.addressLine1 &&
          addressLine2 == other.addressLine2 &&
          city == other.city &&
          stateRegion == other.stateRegion &&
          postalCode == other.postalCode &&
          countryCode == other.countryCode &&
          notes == other.notes &&
          isArchived == other.isArchived &&
          createdAt == other.createdAt &&
          updatedAt == other.updatedAt;

  @override
  int get hashCode => Object.hash(
        id,
        businessId,
        displayName,
        phone,
        email,
        addressLine1,
        addressLine2,
        city,
        stateRegion,
        postalCode,
        countryCode,
        notes,
        isArchived,
        createdAt,
        updatedAt,
      );

  @override
  String toString() =>
      'Customer(id: $id, name: $displayName, archived: $isArchived)';
}
