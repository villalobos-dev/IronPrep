import 'package:drift/drift.dart';

import '../../../core/database/app_database.dart';
import '../domain/backup.dart';

/// Copies every table of the database, so a new table needs no change here.
class BackupRepository {
  const BackupRepository(this._db);

  final AppDatabase _db;

  Future<Backup> create() => _db.transaction(
    () async => Backup(
      version: _db.schemaVersion,
      createdAt: DateTime.now(),
      tables: {
        for (final table in _db.allTables)
          table.actualTableName: [
            for (final row
                in await _db
                    .customSelect('SELECT * FROM "${table.actualTableName}"')
                    .get())
              row.data,
          ],
      },
    ),
  );

  /// Replaces all the data with [backup]. Throws a [FormatException] and
  /// changes nothing when the backup does not fit this version of the app.
  Future<void> restore(Backup backup) async {
    if (backup.version != _db.schemaVersion) {
      throw FormatException('Version ${backup.version} is not supported');
    }
    final tables = {for (final t in _db.allTables) t.actualTableName: t};
    for (final name in backup.tables.keys) {
      if (!tables.containsKey(name)) throw FormatException('No table $name');
    }

    try {
      await _db.transaction(() async {
        // A row can point to a table that comes later.
        await _db.customStatement('PRAGMA defer_foreign_keys = ON');
        for (final MapEntry(key: name, value: table) in tables.entries) {
          await _db.customStatement('DELETE FROM "$name"');
          for (final row
              in backup.tables[name] ?? const <Map<String, Object?>>[]) {
            await _insert(table, row);
          }
        }
        await _check(tables.values);
      });
    } on FormatException {
      rethrow;
    } catch (error) {
      // SQLite and Drift report a wrong value with many kinds of errors.
      throw FormatException('The data does not fit: $error');
    }
  }

  Future<void> _insert(
    TableInfo<Table, Object?> table,
    Map<String, Object?> row,
  ) async {
    for (final column in row.keys) {
      // The name goes into the SQL text, so it must be a real column.
      if (!table.columnsByName.containsKey(column)) {
        throw FormatException('No column $column');
      }
    }
    final columns = row.keys.map((column) => '"$column"').join(', ');
    final marks = List.filled(row.length, '?').join(', ');
    await _db.customStatement(
      'INSERT INTO "${table.actualTableName}" ($columns) VALUES ($marks)',
      row.values.toList(),
    );
  }

  /// SQLite accepts text in a number column, so read every row once.
  Future<void> _check(Iterable<TableInfo<Table, Object?>> tables) async {
    for (final table in tables) {
      await _db.select(table).get();
    }
    final broken = await _db.customSelect('PRAGMA foreign_key_check').get();
    if (broken.isNotEmpty) throw const FormatException('A row is missing');
  }
}
