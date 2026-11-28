import 'package:meta/meta.dart';
import 'package:offline_bill/core/errors/app_failure.dart';

/// Business profile entity.
///
/// Follows DATABASE_SCHEMA.md and PRD.md:
/// - Represents the single active business profile in the MVP.
/// - Root entity for invoice numbering, customer and service records.
@immutable
class BusinessProfile {
  BusinessProfile({
    required this.id,
    required String businessName,
    String? phone,
    String? email,
    this.addressLine1,
    this.addressLine2,
    this.city,
    this.stateRegion,
    this.postalCode,
    this.countryCode = 'IN',
    this.currencyCode = 'INR',
    String invoicePrefix = 'INV',
    this.defaultTerms,
    this.gstin,
    this.signatureImage,
    this.logoRelativePath,
    required this.createdAt,
    required this.updatedAt,
  })  : businessName = businessName.trim(),
        phone = phone?.trim(),
        email = email?.trim(),
        invoicePrefix = invoicePrefix.trim().toUpperCase() {
    if (this.businessName.isEmpty) {
      throw const ValidationFailure(
        message: 'Business name is required',
        code: 'EMPTY_BUSINESS_NAME',
      );
    }
    if (this.businessName.length > 200) {
      throw const ValidationFailure(
        message: 'Business name cannot exceed 200 characters',
        code: 'BUSINESS_NAME_TOO_LONG',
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
    if (this.invoicePrefix.isEmpty || this.invoicePrefix.length > 12) {
      throw ValidationFailure(
        message:
            'Invoice prefix must be between 1 and 12 characters: "${this.invoicePrefix}"',
        code: 'INVALID_INVOICE_PREFIX',
      );
    }
  }

  final String id;
  final String businessName;
  final String? phone;
  final String? email;
  final String? addressLine1;
  final String? addressLine2;
  final String? city;
  final String? stateRegion;
  final String? postalCode;
  final String countryCode;
  final String currencyCode;
  final String invoicePrefix;
  final String? defaultTerms;
  final String? gstin;
  final String? signatureImage;
  final String? logoRelativePath;
  final int createdAt;
  final int updatedAt;

  BusinessProfile copyWith({
    String? businessName,
    String? phone,
    String? email,
    String? addressLine1,
    String? addressLine2,
    String? city,
    String? stateRegion,
    String? postalCode,
    String? countryCode,
    String? currencyCode,
    String? invoicePrefix,
    String? defaultTerms,
    String? gstin,
    String? signatureImage,
    String? logoRelativePath,
    bool clearLogo = false,
    int? updatedAt,
  }) {
    return BusinessProfile(
      id: id,
      businessName: businessName ?? this.businessName,
      phone: phone ?? this.phone,
      email: email ?? this.email,
      addressLine1: addressLine1 ?? this.addressLine1,
      addressLine2: addressLine2 ?? this.addressLine2,
      city: city ?? this.city,
      stateRegion: stateRegion ?? this.stateRegion,
      postalCode: postalCode ?? this.postalCode,
      countryCode: countryCode ?? this.countryCode,
      currencyCode: currencyCode ?? this.currencyCode,
      invoicePrefix: invoicePrefix ?? this.invoicePrefix,
      defaultTerms: defaultTerms ?? this.defaultTerms,
      gstin: gstin ?? this.gstin,
      signatureImage: signatureImage ?? this.signatureImage,
      logoRelativePath:
          clearLogo ? null : (logoRelativePath ?? this.logoRelativePath),
      createdAt: createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is BusinessProfile &&
          id == other.id &&
          businessName == other.businessName &&
          phone == other.phone &&
          email == other.email &&
          addressLine1 == other.addressLine1 &&
          addressLine2 == other.addressLine2 &&
          city == other.city &&
          stateRegion == other.stateRegion &&
          postalCode == other.postalCode &&
          countryCode == other.countryCode &&
          currencyCode == other.currencyCode &&
          invoicePrefix == other.invoicePrefix &&
          defaultTerms == other.defaultTerms &&
          gstin == other.gstin &&
          signatureImage == other.signatureImage &&
          logoRelativePath == other.logoRelativePath &&
          createdAt == other.createdAt &&
          updatedAt == other.updatedAt;

  @override
  int get hashCode => Object.hash(
        id,
        businessName,
        phone,
        email,
        addressLine1,
        addressLine2,
        city,
        stateRegion,
        postalCode,
        countryCode,
        currencyCode,
        invoicePrefix,
        defaultTerms,
        gstin,
        signatureImage,
        logoRelativePath,
        createdAt,
        updatedAt,
      );

  @override
  String toString() =>
      'BusinessProfile(id: $id, name: $businessName, prefix: $invoicePrefix)';
}
