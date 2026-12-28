import 'dart:convert';

import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:flutter_test/flutter_test.dart';
import 'package:ironprep/core/database/app_database.dart';
import 'package:ironprep/features/backup/data/backup_repository.dart';
import 'package:ironprep/features/backup/domain/backup.dart';
import 'package:ironprep/features/inventory/data/inventory_repository.dart';
import 'package:ironprep/features/profile/data/profile_repository.dart';

import '../../test_helpers.dart';

void main() {
  // Two databases in memory play the two phones.
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  Future<AppDatabase> phone(String recipe) async {
    final db = await testDatabase(profile: sampleProfile);
    final inventory = InventoryRepository(db);
    await inventory.saveBatch(
      recipeName: recipe,
      tuppers: 2,
      cookedAt: DateTime(2027, 1, 10, 20),
    );
    await inventory.setEatBy((await inventory.loadTuppers()).first, null);
    return db;
  }

  Future<String> dataOf(AppDatabase db) async =>
      jsonEncode((await BackupRepository(db).create()).tables);

  test('an export and an import give the same data', () async {
    final old = await phone('Stew “à la” ñ');
    final file = (await BackupRepository(old).create()).toJson();

    final other = await phone('Other data');
    await BackupRepository(other).restore(Backup.fromJson(file));

    expect(await dataOf(other), await dataOf(old));
    final tuppers = await InventoryRepository(other).loadTuppers();
    expect(tuppers.map((t) => t.recipeName).toSet(), {'Stew “à la” ñ'});
    expect(tuppers.map((t) => t.eatBy), [null, DateTime(2027, 1, 13)]);
    expect((await ProfileRepository(other).load())!.dailyKcal, 2800);
  });

  test('the backup has every table', () async {
    final db = await testDatabase();
    final backup = await BackupRepository(db).create();

    expect(backup.tables.keys, db.allTables.map((t) => t.actualTableName));
  });

  test('a table that the backup does not know becomes empty', () async {
    final db = await phone('Stew');
    final backup = await BackupRepository(db).create();
    backup.tables
      ..remove('tuppers')
      ..remove('batches');
    await BackupRepository(db).restore(backup);

    expect(await InventoryRepository(db).loadTuppers(), isEmpty);
    expect(await ProfileRepository(db).load(), isNotNull);
  });

  test('a wrong backup changes nothing', () async {
    final db = await phone('Stew');
    final before = await dataOf(db);

    for (final change
        in <void Function(Map<String, List<Map<String, Object?>>>)>[
          (tables) => tables['other'] = [],
          (tables) => tables['tuppers']!.first['x" --'] = 1,
          (tables) => tables['tuppers']!.first.remove('batch_id'),
          (tables) => tables['tuppers']!.first['eat_by'] = 'tomorrow',
          (tables) => tables['batches'] = [],
        ]) {
      final file = (await BackupRepository(db).create()).toJson();
      final backup = Backup.fromJson(file);
      change(backup.tables);
      await expectLater(
        BackupRepository(db).restore(backup),
        throwsFormatException,
      );
      expect(await dataOf(db), before);
    }
  });

  test('a backup of another database version changes nothing', () async {
    final db = await phone('Stew');
    final before = await dataOf(db);
    final backup = Backup(
      version: db.schemaVersion + 1,
      createdAt: DateTime(2027),
      tables: {},
    );

    await expectLater(
      BackupRepository(db).restore(backup),
      throwsFormatException,
    );
    expect(await dataOf(db), before);
  });

  test('other files are not a backup', () {
    for (final text in [
      '',
      'hello',
      '[]',
      '{"app": "other"}',
      '{"app":"ironprep","version":1,"createdAt":"x","tables":{}}',
      '{"app":"ironprep","version":1,"createdAt":"2027-01-10","tables":{"a":1}}',
    ]) {
      expect(() => Backup.fromJson(text), throwsFormatException);
    }
  });
}
