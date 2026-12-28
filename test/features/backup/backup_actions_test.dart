import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:flutter_test/flutter_test.dart';
import 'package:ironprep/core/database/app_database.dart';
import 'package:ironprep/features/backup/data/backup_files.dart';
import 'package:ironprep/features/backup/data/backup_repository.dart';
import 'package:ironprep/features/backup/domain/backup.dart';
import 'package:ironprep/features/inventory/data/inventory_repository.dart';

import '../../test_helpers.dart';

class _FakeFiles implements BackupFiles {
  String? file;

  @override
  Future<void> share(String fileName, String text) async => file = text;

  @override
  Future<String?> pick() async => file;
}

void main() {
  // Two databases in memory play the two phones.
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  late AppDatabase db;
  late _FakeFiles files;

  Future<void> openSettings(WidgetTester tester) async {
    files = _FakeFiles();
    db = await testDatabase(profile: sampleProfile);
    await pumpWithDatabase(tester, db, backupFiles: files);
    await tester.tap(find.byTooltip('Settings'));
    await tester.pumpAndSettle();
  }

  Future<void> tap(WidgetTester tester, String text) async {
    await tester.tap(find.text(text));
    await tester.pumpAndSettle();
  }

  testWidgets('export shares a backup of the data', (tester) async {
    await openSettings(tester);
    await tap(tester, 'Export a backup');

    expect(Backup.fromJson(files.file!).tables['user_profiles'], hasLength(1));
  });

  testWidgets('import asks first, then every screen shows the new data', (
    tester,
  ) async {
    await openSettings(tester);
    final other = await testDatabase(profile: sampleProfile);
    await InventoryRepository(
      other,
    ).saveBatch(recipeName: 'Stew', tuppers: 1, cookedAt: DateTime.now());
    files.file = (await BackupRepository(other).create()).toJson();

    await tap(tester, 'Import a backup');
    await tap(tester, 'Cancel');
    expect(await InventoryRepository(db).loadTuppers(), isEmpty);

    await tap(tester, 'Import a backup');
    await tap(tester, 'Replace');
    expect(find.text('Your data is back'), findsOneWidget);

    await tester.pageBack();
    await tester.pumpAndSettle();
    await tap(tester, 'Tuppers');
    expect(find.text('Stew'), findsOneWidget);
  });

  testWidgets('a wrong file shows an error', (tester) async {
    await openSettings(tester);
    files.file = 'hello';
    await tap(tester, 'Import a backup');

    expect(find.text('Your data did not change'), findsOneWidget);
  });

  testWidgets('import does nothing when the user cancels', (tester) async {
    await openSettings(tester);
    await tap(tester, 'Import a backup');

    expect(find.text('Import a backup'), findsOneWidget);
    expect(find.text('Replace your data?'), findsNothing);
  });
}
