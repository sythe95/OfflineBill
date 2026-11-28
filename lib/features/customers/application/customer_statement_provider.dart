import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:offline_bill/features/business_profile/application/business_profile_providers.dart';
import 'package:offline_bill/features/customers/data/drift_customer_statement.dart';
import 'package:offline_bill/features/customers/domain/customer_statement.dart';

final customerTransactionsProvider = StreamProvider.autoDispose.family<
    List<StatementTransaction>,
    ({String businessId, String customerId})>((ref, customer) {
  return watchCustomerTransactions(
    ref.watch(appDatabaseProvider),
    businessId: customer.businessId,
    customerId: customer.customerId,
  );
});
