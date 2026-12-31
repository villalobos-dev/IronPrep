import 'dart:convert';

import 'package:drift/drift.dart';

import '../domain/exercise.dart';

/// Keeps a list of texts in one column, as JSON.
class TextListConverter extends TypeConverter<List<String>, String> {
  const TextListConverter();

  List<String> fromJson(Object? json) => [
    for (final item in json! as List<Object?>) item! as String,
  ];

  @override
  List<String> fromSql(String fromDb) => fromJson(jsonDecode(fromDb));

  @override
  String toSql(List<String> value) => jsonEncode(value);
}

/// Keeps a list of muscles in one column, as JSON with their names.
class MuscleListConverter extends TypeConverter<List<Muscle>, String> {
  const MuscleListConverter();

  List<Muscle> fromJson(Object? json) => [
    for (final item in json! as List<Object?>)
      Muscle.values.byName(item! as String),
  ];

  @override
  List<Muscle> fromSql(String fromDb) => fromJson(jsonDecode(fromDb));

  @override
  String toSql(List<Muscle> value) =>
      jsonEncode([for (final muscle in value) muscle.name]);
}

@DataClassName('ExerciseRow')
class Exercises extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get name => text().unique()();
  TextColumn get aliases => text().map(const TextListConverter())();
  TextColumn get primaryMuscles => text().map(const MuscleListConverter())();
  TextColumn get secondaryMuscles => text().map(const MuscleListConverter())();
  TextColumn get equipment => text().map(const TextListConverter())();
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

  /// A copy of the name on that day. It stays the same when the user renames
  /// or deletes the routine.
  TextColumn get routineName => text().nullable()();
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
