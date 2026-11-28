import 'dart:typed_data';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:offline_bill/features/backup/application/backup_providers.dart';
import 'package:offline_bill/features/backup/data/backup_file_service.dart';
import 'package:offline_bill/features/backup/domain/backup_inspection.dart';
import 'package:offline_bill/features/backup/domain/backup_repository.dart';
import 'package:offline_bill/features/backup/presentation/backup_restore_screen.dart';

class FakeBackupFileService implements BackupFileService {
  Uint8List? fileToPick;
  String? filenameToPick;
  Uint8List? exportedBytes;
  String? exportedFilename;

  @override
  Future<({Uint8List bytes, String filename})?> pickBackupFile() async {
    if (fileToPick == null) return null;
    return (bytes: fileToPick!, filename: filenameToPick ?? 'test_backup.obak');
  }

  @override
  Future<bool> exportBackupFile(Uint8List bytes, String filename) async {
    exportedBytes = bytes;
    exportedFilename = filename;
    return true;
  }
}

class FakeBackupRepository implements BackupRepository {
  Uint8List createdBackupBytes = Uint8List.fromList([1, 2, 3, 4]);
  String lastPassphraseUsed = '';
  BackupInspection? mockInspection;
  bool restoreWasCalled = false;

  @override
  Future<Uint8List> createEncryptedBackup({required String passphrase}) async {
    lastPassphraseUsed = passphrase;
    return createdBackupBytes;
  }

  @override
  Future<BackupInspection> inspectEncryptedBackup({
    required Uint8List archiveBytes,
    required String passphrase,
  }) async {
    lastPassphraseUsed = passphrase;
    return mockInspection ??
        BackupInspection(
          version: 1,
          createdAt: DateTime.utc(2026, 11, 20, 10, 30),
          businessId: 'biz_1',
          businessName: 'Apex Electronics',
          invoiceCount: 12,
          customerCount: 5,
          serviceCount: 8,
          paymentCount: 10,
          fileSizeBytes: 2048,
        );
  }

  @override
  Future<void> restoreFromEncryptedBackup({
    required Uint8List archiveBytes,
    required String passphrase,
  }) async {
    lastPassphraseUsed = passphrase;
    restoreWasCalled = true;
  }

  @override
  Future<String> createSafetySnapshot() async => '/path/to/safety.sqlite';
}

void main() {
  late FakeBackupFileService fakeFileService;
  late FakeBackupRepository fakeRepo;

  setUp(() {
    fakeFileService = FakeBackupFileService();
    fakeRepo = FakeBackupRepository();
  });

  Widget buildTestWidget() {
    return ProviderScope(
      overrides: [
        backupFileServiceProvider.overrideWithValue(fakeFileService),
        backupRepositoryProvider.overrideWithValue(fakeRepo),
      ],
      child: const MaterialApp(
        home: BackupRestoreScreen(),
      ),
    );
  }

  testWidgets('renders screen with Create Backup and Restore from Backup cards', (tester) async {
    await tester.pumpWidget(buildTestWidget());

    expect(find.text('Backup & Restore'), findsOneWidget);
    expect(find.text('Create Encrypted Backup'), findsOneWidget);
    expect(find.text('Restore From Backup'), findsOneWidget);
    expect(find.text('Create & Export Backup'), findsOneWidget);
    expect(find.text('Select File & Inspect Backup'), findsOneWidget);
  });

  testWidgets('validates passphrase inputs when creating a backup', (tester) async {
    await tester.pumpWidget(buildTestWidget());

    // Tap without entering passphrase
    await tester.tap(find.text('Create & Export Backup'));
    await tester.pumpAndSettle();

    expect(find.text('Passphrase is required'), findsOneWidget);

    // Enter short passphrase (< 8 chars)
    final passphraseInputs = find.byType(TextFormField);
    await tester.enterText(passphraseInputs.at(0), 'short');
    await tester.enterText(passphraseInputs.at(1), 'short');
    await tester.tap(find.text('Create & Export Backup'));
    await tester.pumpAndSettle();

    expect(find.text('Passphrase must be at least 8 characters'), findsOneWidget);

    // Mismatched passphrases
    await tester.enterText(passphraseInputs.at(0), 'ValidPass123!');
    await tester.enterText(passphraseInputs.at(1), 'DifferentPass123!');
    await tester.tap(find.text('Create & Export Backup'));
    await tester.pumpAndSettle();

    expect(find.text('Passphrases do not match'), findsOneWidget);
  });

  testWidgets('creates and exports encrypted backup successfully', (tester) async {
    await tester.pumpWidget(buildTestWidget());

    final passphraseInputs = find.byType(TextFormField);
    await tester.enterText(passphraseInputs.at(0), 'ValidPass123!');
    await tester.enterText(passphraseInputs.at(1), 'ValidPass123!');

    await tester.tap(find.text('Create & Export Backup'));
    await tester.pump(); // Start loading
    await tester.pumpAndSettle(); // Finish operation

    expect(fakeRepo.lastPassphraseUsed, equals('ValidPass123!'));
    expect(fakeFileService.exportedBytes, equals(fakeRepo.createdBackupBytes));
    expect(fakeFileService.exportedFilename?.toLowerCase(), contains('offlinebill_backup_'));
    expect(find.textContaining('Encrypted backup exported'), findsOneWidget);
  });

  testWidgets('inspects and restores backup upon user confirmation', (tester) async {
    fakeFileService.fileToPick = Uint8List.fromList([1, 2, 3, 4]);
    fakeFileService.filenameToPick = 'my_backup.obak';

    await tester.pumpWidget(buildTestWidget());

    // Enter restore passphrase (3rd TextFormField on screen)
    final passphraseInputs = find.byType(TextFormField);
    await tester.ensureVisible(passphraseInputs.at(2));
    await tester.enterText(passphraseInputs.at(2), 'RestorePass123!');

    // Tap "Select File & Inspect Backup"
    final selectButton = find.text('Select File & Inspect Backup');
    await tester.ensureVisible(selectButton);
    await tester.tap(selectButton);
    await tester.pump();
    await tester.pumpAndSettle();

    // Inspection dialog should be shown
    expect(find.text('Confirm Database Restore'), findsOneWidget);
    expect(find.text('Apex Electronics'), findsOneWidget);
    expect(find.text('12'), findsOneWidget); // 12 invoices

    // Tap "Replace & Restore"
    await tester.tap(find.text('Replace & Restore'));
    await tester.pump();
    await tester.pumpAndSettle();

    expect(fakeRepo.restoreWasCalled, isTrue);
    expect(find.textContaining('Database successfully restored for "Apex Electronics"!'), findsOneWidget);
  });
}
