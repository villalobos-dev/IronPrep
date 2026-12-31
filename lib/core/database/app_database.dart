import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

import '../../features/inventory/data/inventory_tables.dart';
import '../../features/profile/data/profile_tables.dart';
import '../../features/workout/data/initial_exercises.dart';
import '../../features/workout/data/workout_tables.dart';
import '../../features/workout/domain/exercise.dart';

part 'app_database.g.dart';

/// Single SQLite database for the whole app.
///
/// Owner: Javier. Each module defines its tables in its own `data/` folder
/// and registers them in the `tables` list below through a PR.
/// See `lib/core/database/README.md` for the step-by-step guide.
@DriftDatabase(
  tables: [
    Exercises, Routines, RoutineExercises, // workout (Javier)
    WorkoutSessions, SetEntries, // workout (Javier)
    UserProfiles, // profile (Gabriel)
    Batches, Tuppers, // inventory (Gabriel)
    // meals (Robert): PantryItems
  ],
)
class AppDatabase extends _$AppDatabase {
  /// Opens the on-device database. Tests pass an in-memory [executor].
  AppDatabase([QueryExecutor? executor])
    : super(executor ?? driftDatabase(name: 'ironprep'));

  /// Bump this when a table changes and add a step in [migration].
  /// Before the closed test on Google Play we can still wipe and recreate.
  @override
  int get schemaVersion => 1;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (m) async {
      await m.createAll();
      // Only a new database gets them, so they come one time.
      final initial = await loadInitialExercises();
      await batch((batch) => batch.insertAll(exercises, initial));
    },
    beforeOpen: (details) async {
      await customStatement('PRAGMA foreign_keys = ON');
    },
  );
}
