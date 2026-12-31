import 'package:drift/drift.dart';

import '../domain/exercise.dart';

@DataClassName('ExerciseRow')
class Exercises extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get name => text().unique()();
  TextColumn get muscleGroup => textEnum<MuscleGroup>()();
}

@DataClassName('RoutineRow')
class Routines extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get name => text()();
}

/// The exercises of each routine. An exercise appears one time per routine.
@DataClassName('RoutineExerciseRow')
class RoutineExercises extends Table {
  IntColumn get routineId =>
      integer().references(Routines, #id, onDelete: KeyAction.cascade)();
  IntColumn get exerciseId => integer().references(Exercises, #id)();

  /// Place in the routine. The first exercise has 0.
  IntColumn get position => integer()();
  IntColumn get defaultRestSeconds => integer()();

  @override
  Set<Column> get primaryKey => {routineId, exerciseId};
}

@DataClassName('WorkoutSessionRow')
class WorkoutSessions extends Table {
  IntColumn get id => integer().autoIncrement()();

  /// The history stays when the user deletes the routine.
  IntColumn get routineId => integer().nullable().references(
    Routines,
    #id,
    onDelete: KeyAction.setNull,
  )();
  DateTimeColumn get startedAt => dateTime()();

  /// Null while the workout is active.
  DateTimeColumn get finishedAt => dateTime().nullable()();
}

@DataClassName('SetEntryRow')
class SetEntries extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get sessionId =>
      integer().references(WorkoutSessions, #id, onDelete: KeyAction.cascade)();
  IntColumn get exerciseId => integer().references(Exercises, #id)();

  /// The first set of each exercise has 1.
  IntColumn get setNumber => integer()();
  RealColumn get weightKg => real()();
  IntColumn get reps => integer()();
  BoolColumn get done => boolean()();

  @override
  List<Set<Column>> get uniqueKeys => [
    {sessionId, exerciseId, setNumber},
  ];
}
