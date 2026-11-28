import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:offline_bill/database/app_database.dart';
import 'package:offline_bill/features/business_profile/application/business_profile_providers.dart';
import 'package:offline_bill/features/business_profile/presentation/profile_setup_screen.dart';

void main() {
  late AppDatabase db;

  setUp(() {
    db = AppDatabase.inMemory();
  });

  tearDown(() async {
    await db.close();
  });

  testWidgets('ProfileSetupScreen validates required business name',
      (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          appDatabaseProvider.overrideWithValue(db),
        ],
        child: const MaterialApp(
          home: ProfileSetupScreen(),
        ),
      ),
    );

    // Verify initial screen state
    expect(find.text('Setup Business Profile'), findsOneWidget);
    expect(find.text('Business Name *'), findsOneWidget);

    // Tap submit without entering business name
    final saveButton = find.text('Save & Get Started');
    await tester.ensureVisible(saveButton);
    await tester.tap(saveButton);
    await tester.pumpAndSettle();

    // Verify error is displayed
    expect(find.text('Please enter your business name'), findsOneWidget);
  });

  testWidgets('ProfileSetupScreen validates invalid email format',
      (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          appDatabaseProvider.overrideWithValue(db),
        ],
        child: const MaterialApp(
          home: ProfileSetupScreen(),
        ),
      ),
    );

    // Enter valid business name
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Business Name *'),
      'Good Business',
    );

    // Enter invalid email
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Email Address (Optional)'),
      'not-an-email',
    );

    final saveButton = find.text('Save & Get Started');
    await tester.ensureVisible(saveButton);
    await tester.tap(saveButton);
    await tester.pumpAndSettle();

    expect(find.text('Enter a valid email address'), findsOneWidget);
  });
}
