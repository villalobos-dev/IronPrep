import 'package:drift/drift.dart';

/// One cooking session. It stays after the user eats all its tuppers.
@DataClassName('BatchRow')
class Batches extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get recipeName => text()();
  DateTimeColumn get cookedAt => dateTime()();
}

/// One row for each tupper that the user still has.
@DataClassName('TupperRow')
class Tuppers extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get batchId =>
      integer().references(Batches, #id, onDelete: KeyAction.cascade)();

  /// The last day to eat it. Null means that the tupper is frozen.
  DateTimeColumn get eatBy => dateTime().nullable()();
}
