import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:offline_bill/features/business_profile/application/business_profile_providers.dart';
import 'package:offline_bill/features/dashboard/domain/dashboard_summary.dart';
import 'package:offline_bill/features/invoices/application/invoice_providers.dart';

/// Live stream provider for the dashboard summary metrics.
///
/// Automatically recalculates when invoices or payment receipts are created,
/// updated, voided, or cancelled.
final dashboardSummaryProvider = StreamProvider<DashboardSummary>((ref) {
  final profileAsync = ref.watch(businessProfileStreamProvider);
  final profile = profileAsync.value;

  if (profile == null) {
    return Stream.value(DashboardSummary.empty);
  }

  final repository = ref.watch(invoiceRepositoryProvider);
  return repository.watchInvoices(businessId: profile.id).map((invoices) {
    return calculateDashboardSummary(invoices);
  });
});
