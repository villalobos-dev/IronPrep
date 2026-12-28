import 'dart:convert';

/// A copy of all the data of the app, as one JSON file.
class Backup {
  const Backup({
    required this.version,
    required this.createdAt,
    required this.tables,
  });

  /// Reads the text of a file. Throws a [FormatException] when it is not a
  /// backup of this app.
  factory Backup.fromJson(String text) {
    if (jsonDecode(text) case {
      'app': _app,
      'version': final int version,
      'createdAt': final String createdAt,
      'tables': final Map<String, Object?> tables,
    }) {
      return Backup(
        version: version,
        createdAt: DateTime.parse(createdAt),
        tables: {
          for (final MapEntry(:key, :value) in tables.entries)
            key: switch (value) {
              final List<Object?> rows => [
                for (final row in rows)
                  if (row is Map<String, Object?>)
                    row
                  else
                    throw FormatException('A row of $key is not an object'),
              ],
              _ => throw FormatException('$key is not a list'),
            },
        },
      );
    }
    throw const FormatException('Not an IronPrep backup');
  }

  static const _app = 'ironprep';

  /// The version of the database that made it.
  final int version;
  final DateTime createdAt;

  /// The rows of each table, with the values as SQLite stores them.
  final Map<String, List<Map<String, Object?>>> tables;

  String get _day => createdAt.toIso8601String().substring(0, 10);

  String get fileName => 'ironprep-$_day.json';

  String toJson() => jsonEncode({
    'app': _app,
    'version': version,
    'createdAt': createdAt.toIso8601String(),
    'tables': tables,
  });
}
