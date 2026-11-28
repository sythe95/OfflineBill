import 'package:meta/meta.dart';
import 'package:offline_bill/core/dates/app_date.dart';
import 'package:offline_bill/core/errors/app_failure.dart';
import 'package:offline_bill/core/money/money.dart';
import 'package:offline_bill/features/payments/domain/payment_method.dart';
import 'package:offline_bill/features/payments/domain/payment_status.dart';

/// Immutable domain entity representing a manually recorded payment receipt.
///
/// Follows DATABASE_SCHEMA.md, PRD.md, and ARCHITECTURE.md:
/// - P0 payment means a manually recorded receipt, not a processor transaction.
/// - Amount/date/method are immutable once recorded.
/// - A mistaken receipt can be voided with reason and timestamp.
/// - Retains full audit history; voiding reopens the invoice balance.
@immutable
class Payment {
  Payment({
    required this.id,
    required this.businessId,
    this.customerId,
    required this.paymentDate,
    required this.amount,
    this.currencyCode = 'INR',
    required this.method,
    String? reference,
    String? note,
    this.status = PaymentStatus.recorded,
    this.voidedAt,
    String? voidReason,
    required this.idempotencyKey,
    required this.createdAt,
    required this.updatedAt,
  })  : reference = _trimOrNull(reference),
        note = _trimOrNull(note),
        voidReason = _trimOrNull(voidReason) {
    if (id.trim().isEmpty) {
      throw const ValidationFailure(
        message: 'Payment ID cannot be empty',
        code: 'EMPTY_PAYMENT_ID',
      );
    }
    if (businessId.trim().isEmpty) {
      throw const ValidationFailure(
        message: 'Business ID cannot be empty',
        code: 'EMPTY_BUSINESS_ID',
      );
    }
    if (amount <= Money.zero) {
      throw ValidationFailure(
        message: 'Payment amount must be greater than zero: $amount',
        code: 'NON_POSITIVE_PAYMENT_AMOUNT',
      );
    }
    if (idempotencyKey.trim().isEmpty) {
      throw const ValidationFailure(
        message: 'Idempotency key cannot be empty',
        code: 'EMPTY_IDEMPOTENCY_KEY',
      );
    }

    if (status == PaymentStatus.recorded) {
      if (voidedAt != null) {
        throw const ValidationFailure(
          message: 'Active recorded payment cannot have voidedAt timestamp',
          code: 'INVALID_VOIDED_AT_FOR_RECORDED',
        );
      }
      if (this.voidReason != null) {
        throw const ValidationFailure(
          message: 'Active recorded payment cannot have a void reason',
          code: 'INVALID_VOID_REASON_FOR_RECORDED',
        );
      }
    } else if (status == PaymentStatus.voided) {
      if (voidedAt == null) {
        throw const ValidationFailure(
          message: 'Voided payment requires a voidedAt timestamp',
          code: 'MISSING_VOIDED_AT',
        );
      }
      if (this.voidReason == null || this.voidReason!.isEmpty) {
        throw const ValidationFailure(
          message: 'Voided payment requires a non-blank void reason',
          code: 'MISSING_VOID_REASON',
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
  final String? customerId;
  final AppDate paymentDate;
  final Money amount;
  final String currencyCode;
  final PaymentMethod method;
  final String? reference;
  final String? note;
  final PaymentStatus status;
  final int? voidedAt;
  final String? voidReason;
  final String idempotencyKey;
  final int createdAt;
  final int updatedAt;

  bool get isRecorded => status == PaymentStatus.recorded;
  bool get isVoided => status == PaymentStatus.voided;

  Payment copyWith({
    String? id,
    String? businessId,
    String? customerId,
    AppDate? paymentDate,
    Money? amount,
    String? currencyCode,
    PaymentMethod? method,
    String? reference,
    String? note,
    PaymentStatus? status,
    int? voidedAt,
    String? voidReason,
    String? idempotencyKey,
    int? createdAt,
    int? updatedAt,
  }) {
    return Payment(
      id: id ?? this.id,
      businessId: businessId ?? this.businessId,
      customerId: customerId ?? this.customerId,
      paymentDate: paymentDate ?? this.paymentDate,
      amount: amount ?? this.amount,
      currencyCode: currencyCode ?? this.currencyCode,
      method: method ?? this.method,
      reference: reference ?? this.reference,
      note: note ?? this.note,
      status: status ?? this.status,
      voidedAt: voidedAt ?? this.voidedAt,
      voidReason: voidReason ?? this.voidReason,
      idempotencyKey: idempotencyKey ?? this.idempotencyKey,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Payment &&
          runtimeType == other.runtimeType &&
          id == other.id &&
          businessId == other.businessId &&
          customerId == other.customerId &&
          paymentDate == other.paymentDate &&
          amount == other.amount &&
          currencyCode == other.currencyCode &&
          method == other.method &&
          reference == other.reference &&
          note == other.note &&
          status == other.status &&
          voidedAt == other.voidedAt &&
          voidReason == other.voidReason &&
          idempotencyKey == other.idempotencyKey &&
          createdAt == other.createdAt &&
          updatedAt == other.updatedAt;

  @override
  int get hashCode => Object.hash(
        id,
        businessId,
        customerId,
        paymentDate,
        amount,
        currencyCode,
        method,
        reference,
        note,
        status,
        voidedAt,
        voidReason,
        idempotencyKey,
        createdAt,
        updatedAt,
      );

  @override
  String toString() =>
      'Payment(id: $id, date: $paymentDate, amount: $amount, method: ${method.displayName}, status: ${status.displayName})';
}
