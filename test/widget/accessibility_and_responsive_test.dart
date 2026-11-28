import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:offline_bill/core/dates/app_date.dart';
import 'package:offline_bill/core/money/money.dart';
import 'package:offline_bill/core/quantity/quantity.dart';
import 'package:offline_bill/features/backup/application/backup_providers.dart';
import 'package:offline_bill/features/backup/data/backup_file_service.dart';
import 'package:offline_bill/features/backup/domain/backup_inspection.dart';
import 'package:offline_bill/features/backup/domain/backup_repository.dart';
import 'package:offline_bill/features/backup/presentation/backup_restore_screen.dart';
import 'package:offline_bill/features/business_profile/application/business_profile_providers.dart';
import 'package:offline_bill/features/business_profile/domain/business_profile.dart';
import 'package:offline_bill/features/customers/application/customer_providers.dart';
import 'package:offline_bill/features/customers/domain/customer.dart';
import 'package:offline_bill/features/customers/presentation/customers_list_screen.dart';
import 'package:offline_bill/features/dashboard/application/dashboard_providers.dart';
import 'package:offline_bill/features/dashboard/domain/dashboard_summary.dart';
import 'package:offline_bill/features/dashboard/presentation/home_screen.dart';
import 'package:offline_bill/features/invoices/application/invoice_providers.dart';
import 'package:offline_bill/features/invoices/domain/invoice.dart';
import 'package:offline_bill/features/invoices/domain/invoice_item.dart';
import 'package:offline_bill/features/invoices/domain/invoice_status.dart';
import 'package:offline_bill/features/invoices/presentation/invoices_list_screen.dart';
import 'package:offline_bill/features/services/application/service_providers.dart';
import 'package:offline_bill/features/services/domain/product_service.dart';
import 'package:offline_bill/features/services/presentation/services_list_screen.dart';
import 'package:offline_bill/features/settings/presentation/help_guide_screen.dart';
import 'package:offline_bill/features/settings/presentation/settings_screen.dart';
import 'dart:typed_data';

class _NoOpBackupFileService implements BackupFileService {
  @override
  Future<bool> exportBackupFile(Uint8List bytes, String filename) async => true;
  @override
  Future<({Uint8List bytes, String filename})?> pickBackupFile() async => null;
}

class _NoOpBackupRepo implements BackupRepository {
  @override
  Future<Uint8List> createEncryptedBackup({required String passphrase}) async => Uint8List(0);
  @override
  Future<String> createSafetySnapshot() async => '';
  @override
  Future<BackupInspection> inspectEncryptedBackup({
    required Uint8List archiveBytes,
    required String passphrase,
  }) async =>
      throw UnimplementedError();
  @override
  Future<void> restoreFromEncryptedBackup({
    required Uint8List archiveBytes,
    required String passphrase,
  }) async {}
}

void main() {
  const narrowPhoneSize = Size(320, 640);
  final now = DateTime.now().toUtc().millisecondsSinceEpoch;

  final testProfile = BusinessProfile(
    id: 'biz-a11y',
    businessName: 'Very Long Business Name For 320dp Narrow Screen Fit Check',
    phone: '+91 9876543210',
    invoicePrefix: 'INV',
    createdAt: now,
    updatedAt: now,
  );

  final overdueInvoice = Invoice(
    id: 'inv-a11y-1',
    businessId: 'biz-a11y',
    invoiceNumber: 'INV-000099',
    sequenceNumber: 99,
    status: InvoiceStatus.issued,
    invoiceDate: const AppDate(2025, 1, 1),
    dueDate: const AppDate(2025, 1, 10),
    sellerNameSnapshot: testProfile.businessName,
    customerNameSnapshot: 'A Very Long Customer Name That Must Wrap Or Ellipsize Cleanly',
    items: [
      InvoiceItem(
        id: 'item-a11y-1',
        invoiceId: 'inv-a11y-1',
        lineOrder: 0,
        nameSnapshot: 'Comprehensive Consulting Service',
        quantity: Quantity.one,
        unitPrice: Money.fromRupees(15000),
        grossAmount: Money.fromRupees(15000),
        discountAmount: Money.zero,
        netBeforeInvoiceDiscount: Money.fromRupees(15000),
        taxableAmount: Money.fromRupees(15000),
        lineTotal: Money.fromRupees(15000),
        createdAt: now,
        updatedAt: now,
      ),
    ],
    subtotal: Money.fromRupees(15000),
    grandTotal: Money.fromRupees(15000),
    issuedAt: now,
    createdAt: now,
    updatedAt: now,
  );

  Widget wrapForNarrow2x({required Widget child}) {
    return ProviderScope(
      overrides: [
        businessProfileStreamProvider.overrideWith((ref) => Stream.value(testProfile)),
        dashboardSummaryProvider.overrideWith(
          (ref) => Stream.value(calculateDashboardSummary([overdueInvoice])),
        ),
        invoicesStreamProvider.overrideWith((ref) => Stream.value([overdueInvoice])),
        customersStreamProvider.overrideWith(
          (ref) => Stream.value([
            Customer(
              id: 'cust-1',
              businessId: 'biz-a11y',
              displayName: 'Long Customer Display Name For Narrow Viewport',
              phone: '9876543210',
              createdAt: now,
              updatedAt: now,
            ),
          ]),
        ),
        servicesStreamProvider.overrideWith(
          (ref) => Stream.value([
            ProductService(
              id: 'svc-1',
              businessId: 'biz-a11y',
              name: 'Long Service Catalogue Title For Narrow Viewport',
              defaultUnitPrice: Money.fromRupees(4500),
              createdAt: now,
              updatedAt: now,
            ),
          ]),
        ),
        backupFileServiceProvider.overrideWithValue(_NoOpBackupFileService()),
        backupRepositoryProvider.overrideWithValue(_NoOpBackupRepo()),
      ],
      child: MaterialApp(
        home: MediaQuery(
          data: const MediaQueryData(
            size: narrowPhoneSize,
            textScaler: TextScaler.linear(2.0),
          ),
          child: child,
        ),
      ),
    );
  }

  group('Accessibility & Narrow 320dp / 2.0x Text Scale Checks', () {
    testWidgets('HomeScreen renders without overflow at 320dp & 2.0x scale and has Settings tooltip',
        (tester) async {
      tester.view.physicalSize = narrowPhoneSize;
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(wrapForNarrow2x(child: const HomeScreen()));
      await tester.pumpAndSettle();

      expect(find.byTooltip('Settings'), findsOneWidget);
      expect(find.text('Total Billed'), findsOneWidget);
      expect(find.text('Issued'), findsOneWidget);
      expect(find.text('Unpaid'), findsNothing);
    });

    testWidgets('InvoicesListScreen renders without overflow at 320dp & 2.0x scale with action tooltips',
        (tester) async {
      tester.view.physicalSize = narrowPhoneSize;
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(wrapForNarrow2x(child: const InvoicesListScreen()));
      await tester.pumpAndSettle();

      expect(find.byTooltip('Filter by date range'), findsOneWidget);
      expect(find.byTooltip('Sort invoices'), findsOneWidget);
    });

    testWidgets('CustomersListScreen renders without overflow at 320dp & 2.0x scale',
        (tester) async {
      tester.view.physicalSize = narrowPhoneSize;
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(wrapForNarrow2x(child: const CustomersListScreen()));
      await tester.pumpAndSettle();

      expect(find.text('Customers'), findsOneWidget);
    });

    testWidgets('ServicesListScreen renders without overflow at 320dp & 2.0x scale',
        (tester) async {
      tester.view.physicalSize = narrowPhoneSize;
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(wrapForNarrow2x(child: const ServicesListScreen()));
      await tester.pumpAndSettle();

      expect(find.text('Items'), findsOneWidget);
    });

    testWidgets('SettingsScreen and HelpGuideScreen render without overflow at 320dp & 2.0x scale',
        (tester) async {
      tester.view.physicalSize = narrowPhoneSize;
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(wrapForNarrow2x(child: const SettingsScreen()));
      await tester.pumpAndSettle();

      await tester.pumpWidget(wrapForNarrow2x(child: const HelpGuideScreen()));
      await tester.pumpAndSettle();
      expect(find.text('Offline Storage & Privacy'), findsOneWidget);

      await tester.scrollUntilVisible(
        find.text('Invoice Cancellation & Replacement'),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.text('Backup Passphrase & Data Recovery'), findsOneWidget);
      expect(find.text('Invoice Cancellation & Replacement'), findsOneWidget);
    });

    testWidgets('BackupRestoreScreen renders without overflow at 320dp & 2.0x scale and has visibility tooltips',
        (tester) async {
      tester.view.physicalSize = narrowPhoneSize;
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(wrapForNarrow2x(child: const BackupRestoreScreen()));
      await tester.pumpAndSettle();

      expect(find.byTooltip('Show passphrase'), findsOneWidget);
      await tester.scrollUntilVisible(
        find.text('Select File & Inspect Backup'),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.byTooltip('Show passphrase'), findsWidgets);
    });
  });
}
