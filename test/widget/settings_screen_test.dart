import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:offline_bill/features/business_profile/application/business_profile_providers.dart';
import 'package:offline_bill/features/business_profile/domain/business_profile.dart';
import 'package:offline_bill/features/business_profile/domain/business_profile_repository.dart';
import 'package:offline_bill/features/business_profile/domain/invoice_sequence.dart';
import 'package:offline_bill/features/settings/domain/app_settings.dart';
import 'package:offline_bill/features/settings/presentation/settings_screen.dart';

class _MockProfileRepo implements BusinessProfileRepository {
  _MockProfileRepo(this.profile);
  BusinessProfile? profile;

  @override
  Future<BusinessProfile> createProfile(BusinessProfile p) async {
    profile = p;
    return p;
  }

  @override
  Future<BusinessProfile?> getProfile() async => profile;

  @override
  Future<InvoiceSequence> getSequence(String businessId) async =>
      InvoiceSequence(businessId: businessId, nextValue: 1, updatedAt: 0);

  @override
  Future<BusinessProfile> updateProfile(BusinessProfile p) async {
    profile = p;
    return p;
  }

  @override
  Stream<BusinessProfile?> watchProfile() => Stream.value(profile);
}

void main() {
  test('existing invoice layout settings map to their replacements', () {
    expect(InvoiceTemplate.fromString('modern'), InvoiceTemplate.business);
    expect(InvoiceTemplate.fromString('classic'), InvoiceTemplate.trade);
    expect(InvoiceTemplate.fromString('compact'), InvoiceTemplate.service);
    expect(InvoiceTemplate.fromString('industrial'), InvoiceTemplate.taxRegister);
  });

  testWidgets('SettingsScreen displays business, appearance, and opens theme dialog',
      (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          businessProfileStreamProvider.overrideWith(
            (ref) => Stream.value(null),
          ),
        ],
        child: const MaterialApp(
          home: SettingsScreen(),
        ),
      ),
    );

    await tester.pumpAndSettle();

    expect(find.text('Settings'), findsOneWidget);
    expect(find.text('Business'), findsOneWidget);
    expect(find.text('Appearance & Templates'), findsOneWidget);
    expect(find.text('Theme'), findsOneWidget);
    expect(find.text('Invoice Template'), findsOneWidget);

    // Tap on Theme tile
    await tester.tap(find.text('Theme'));
    await tester.pumpAndSettle();

    // Verify dialog opened with options
    expect(find.text('Choose Theme'), findsOneWidget);
    expect(find.text('System'), findsNWidgets(2)); // subtitle + dialog option
    expect(find.text('Light'), findsOneWidget);
    expect(find.text('Dark'), findsOneWidget);

    // Tap 'Dark'
    await tester.tap(find.text('Dark'));
    await tester.pumpAndSettle();

    // Dialog dismissed and selected
    expect(find.text('Choose Theme'), findsNothing);
    expect(find.text('Dark'), findsOneWidget);

    // Tap on Invoice Template tile
    await tester.tap(find.text('Invoice Template'));
    await tester.pumpAndSettle();

    // Verify template dialog shows all 4 business templates
    expect(find.text('Default Invoice Template'), findsOneWidget);
    expect(find.text('Business Invoice'), findsWidgets);
    expect(find.text('Trade Invoice'), findsOneWidget);
    expect(find.text('Service Invoice'), findsOneWidget);
    expect(find.text('Violet Tax Register'), findsOneWidget);

    // Tap Trade Invoice
    await tester.tap(find.text('Trade Invoice'));
    await tester.pumpAndSettle();

    expect(find.text('Default Invoice Template'), findsNothing);
    expect(find.text('Trade Invoice'), findsOneWidget);
  });

  testWidgets('SettingsScreen displays Invoice Numbering tile and allows editing prefix',
      (tester) async {
    final now = DateTime.now().toUtc().millisecondsSinceEpoch;
    final initialProfile = BusinessProfile(
      id: 'biz-1',
      businessName: 'Acme Design',
      invoicePrefix: 'INV',
      createdAt: now,
      updatedAt: now,
    );
    final mockRepo = _MockProfileRepo(initialProfile);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          businessProfileRepositoryProvider.overrideWithValue(mockRepo),
          businessProfileStreamProvider.overrideWith(
            (ref) => Stream.value(initialProfile),
          ),
        ],
        child: const MaterialApp(
          home: SettingsScreen(),
        ),
      ),
    );

    await tester.pumpAndSettle();

    expect(find.text('Acme Design'), findsOneWidget);
    expect(find.text('Invoice Numbering'), findsOneWidget);
    expect(find.text('Prefix: INV (e.g. INV-000001)'), findsOneWidget);

    // Tap on Invoice Numbering tile
    await tester.tap(find.text('Invoice Numbering'));
    await tester.pumpAndSettle();

    // Dialog opened
    expect(find.text('Invoice Numbering Prefix'), findsOneWidget);
    expect(find.text('Cancel'), findsOneWidget);
    expect(find.text('Save'), findsOneWidget);

    // Try clearing the text to test validation
    await tester.enterText(find.byType(TextFormField), '');
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();

    expect(find.text('Prefix cannot be empty'), findsOneWidget);

    // Enter new valid prefix
    await tester.enterText(find.byType(TextFormField), 'BILL');
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();

    // Dialog dismissed and profile updated
    expect(find.text('Invoice Numbering Prefix'), findsNothing);
    expect(mockRepo.profile?.invoicePrefix, 'BILL');
  });

  testWidgets('SettingsScreen displays Help & User Guide and Open-Source Licenses tiles',
      (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          businessProfileStreamProvider.overrideWith(
            (ref) => Stream.value(null),
          ),
        ],
        child: const MaterialApp(
          home: SettingsScreen(),
        ),
      ),
    );

    await tester.pumpAndSettle();

    final listFinder = find.byType(Scrollable).first;
    await tester.scrollUntilVisible(find.text('Open-Source Licenses'), 200, scrollable: listFinder);

    expect(find.text('Help & User Guide'), findsOneWidget);
    expect(find.text('Open-Source Licenses'), findsOneWidget);

    await tester.tap(find.text('Open-Source Licenses'));
    await tester.pumpAndSettle();

    // Flutter built-in LicensePage renders
    expect(find.text('OfflineBill'), findsWidgets);
  });
}
