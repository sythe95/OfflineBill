import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:offline_bill/core/money/money.dart';
import 'package:offline_bill/features/business_profile/application/business_profile_providers.dart';
import 'package:offline_bill/features/payments/data/drift_payment_repository.dart';
import 'package:offline_bill/features/payments/domain/payment.dart';
import 'package:offline_bill/features/payments/domain/payment_repository.dart';

/// Provider for the PaymentRepository.
final paymentRepositoryProvider = Provider<PaymentRepository>((ref) {
  final db = ref.watch(appDatabaseProvider);
  return DriftPaymentRepository(db);
});

/// Live stream provider for all payments associated with an invoice (newest first).
final invoicePaymentsProvider =
    StreamProvider.family<List<Payment>, String>((ref, invoiceId) {
  final repository = ref.watch(paymentRepositoryProvider);
  return repository.watchPaymentsForInvoice(invoiceId);
});

/// Live stream provider for the active (non-voided) paid amount for an invoice.
final invoiceActiveAmountPaidProvider =
    StreamProvider.family<Money, String>((ref, invoiceId) {
  final repository = ref.watch(paymentRepositoryProvider);
  return repository.watchActiveAmountPaidForInvoice(invoiceId);
});

/// Checks if an invoice has any payment history (recorded or voided).
final invoiceHasPaymentHistoryProvider =
    FutureProvider.family<bool, String>((ref, invoiceId) {
  final repository = ref.watch(paymentRepositoryProvider);
  return repository.hasAnyPaymentHistory(invoiceId);
});
