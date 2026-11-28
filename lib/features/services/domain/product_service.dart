import 'package:meta/meta.dart';
import 'package:offline_bill/core/errors/app_failure.dart';
import 'package:offline_bill/core/money/money.dart';

/// Product or Service catalogue entity.
///
/// Follows DATABASE_SCHEMA.md and PRD.md:
/// - Represents a reusable service or non-stock product in the catalogue.
/// - Price stored as non-negative [Money] (integer paise).
/// - Quantity precision supports up to 3 decimal places in lines.
/// - Soft-archived with [isArchived]; historical invoice snapshots remain unchanged.
@immutable
class ProductService {
  ProductService({
    required this.id,
    required this.businessId,
    required String name,
    String? description,
    String unitLabel = 'service',
    required this.defaultUnitPrice,
    this.kind = 'service',
    this.isArchived = false,
    required this.createdAt,
    required this.updatedAt,
  })  : name = name.trim(),
        description = _trimOrNull(description),
        unitLabel = unitLabel.trim().isEmpty ? 'service' : unitLabel.trim() {
    if (this.name.isEmpty) {
      throw const ValidationFailure(
        message: 'Service name is required',
        code: 'EMPTY_SERVICE_NAME',
      );
    }
    if (this.name.length > 200) {
      throw const ValidationFailure(
        message: 'Service name cannot exceed 200 characters',
        code: 'SERVICE_NAME_TOO_LONG',
      );
    }
    if (defaultUnitPrice.isNegative) {
      throw const ValidationFailure(
        message: 'Default unit price cannot be negative',
        code: 'NEGATIVE_UNIT_PRICE',
      );
    }
    if (kind != 'service' && kind != 'product' && kind != 'item') {
      throw ValidationFailure(
        message: 'Invalid catalogue kind: "$kind". Must be "service", "product", or "item"',
        code: 'INVALID_CATALOGUE_KIND',
      );
    }
  }

  static String? _trimOrNull(String? value) {
    if (value == null) return null;
    final trimmed = value.trim();
    return trimmed.isEmpty ? null : trimmed;
  }

  final String id;
  final String businessId;
  final String name;
  final String? description;
  final String unitLabel;
  final Money defaultUnitPrice;
  final String kind;
  final bool isArchived;
  final int createdAt;
  final int updatedAt;

  ProductService copyWith({
    String? name,
    String? description,
    String? unitLabel,
    Money? defaultUnitPrice,
    String? kind,
    bool? isArchived,
    int? updatedAt,
  }) {
    return ProductService(
      id: id,
      businessId: businessId,
      name: name ?? this.name,
      description: description ?? this.description,
      unitLabel: unitLabel ?? this.unitLabel,
      defaultUnitPrice: defaultUnitPrice ?? this.defaultUnitPrice,
      kind: kind ?? this.kind,
      isArchived: isArchived ?? this.isArchived,
      createdAt: createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ProductService &&
          id == other.id &&
          businessId == other.businessId &&
          name == other.name &&
          description == other.description &&
          unitLabel == other.unitLabel &&
          defaultUnitPrice == other.defaultUnitPrice &&
          kind == other.kind &&
          isArchived == other.isArchived &&
          createdAt == other.createdAt &&
          updatedAt == other.updatedAt;

  @override
  int get hashCode => Object.hash(
        id,
        businessId,
        name,
        description,
        unitLabel,
        defaultUnitPrice,
        kind,
        isArchived,
        createdAt,
        updatedAt,
      );

  @override
  String toString() =>
      'ProductService(id: $id, name: $name, price: $defaultUnitPrice, archived: $isArchived)';
}
