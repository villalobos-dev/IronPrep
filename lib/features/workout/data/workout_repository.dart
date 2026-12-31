import 'package:drift/drift.dart';

import '../../../core/database/app_database.dart';
import '../domain/exercise.dart';
import '../domain/routine.dart';
import '../domain/workout_session.dart';

/// Reads and writes the exercises, the routines and the workouts.
class WorkoutRepository {
  const WorkoutRepository(this._db);

  final AppDatabase _db;

  /// Every exercise, from A to Z.
  Future<List<Exercise>> loadExercises() async {
    final query = _db.select(_db.exercises)
      ..orderBy([(t) => OrderingTerm.asc(t.name)]);
    return [for (final row in await query.get()) _toExercise(row)];
  }

  /// Returns the new exercise. Fails when the name already exists.
  Future<Exercise> addExercise(
    String name, {
    required List<Muscle> primaryMuscles,
    List<Muscle> secondaryMuscles = const [],
    List<String> equipment = const [],
  }) async {
    final row = await _db
        .into(_db.exercises)
        .insertReturning(
          ExercisesCompanion.insert(
            name: name,
            aliases: const [],
            primaryMuscles: primaryMuscles,
            secondaryMuscles: secondaryMuscles,
            equipment: equipment,
          ),
        );
    return _toExercise(row);
  }

  /// Every routine with its exercises, the oldest routine first.
  Future<List<Routine>> loadRoutines() => _db.transaction(() async {
    final routines = await (_db.select(
      _db.routines,
    )..orderBy([(t) => OrderingTerm.asc(t.id)])).get();
    final links = await (_db.select(_db.routineExercises).join([
      innerJoin(
        _db.exercises,
        _db.exercises.id.equalsExp(_db.routineExercises.exerciseId),
      ),
    ])..orderBy([OrderingTerm.asc(_db.routineExercises.position)])).get();

    final exercises = <int, List<RoutineExercise>>{};
    for (final row in links) {
      final link = row.readTable(_db.routineExercises);
      exercises
          .putIfAbsent(link.routineId, () => [])
          .add(
            RoutineExercise(
              exercise: _toExercise(row.readTable(_db.exercises)),
              restSeconds: link.defaultRestSeconds,
            ),
          );
    }
    return [
      for (final row in routines)
        Routine(
          id: row.id,
          name: row.name,
          exercises: exercises[row.id] ?? const [],
        ),
    ];
  });

  /// Creates a routine and returns its id.
  Future<int> addRoutine(String name, List<RoutineExercise> exercises) =>
      _db.transaction(() async {
        final id = await _db
            .into(_db.routines)
            .insert(RoutinesCompanion.insert(name: name));
        await _insertRoutineExercises(id, exercises);
        return id;
      });

  /// Replaces the name and the exercises of the routine with the same id.
  Future<void> updateRoutine(Routine routine) => _db.transaction(() async {
    await (_db.update(_db.routines)..where((t) => t.id.equals(routine.id)))
        .write(RoutinesCompanion(name: Value(routine.name)));
    await (_db.delete(
      _db.routineExercises,
    )..where((t) => t.routineId.equals(routine.id))).go();
    await _insertRoutineExercises(routine.id, routine.exercises);
  });

  /// The workouts of the routine stay in the history.
  Future<void> deleteRoutine(int id) async {
    await (_db.delete(_db.routines)..where((t) => t.id.equals(id))).go();
  }

  /// Starts a workout and returns its id. Without a routine it is a free one.
  Future<int> startSession({required DateTime startedAt, Routine? routine}) =>
      _db
          .into(_db.workoutSessions)
          .insert(
            WorkoutSessionsCompanion.insert(
              startedAt: startedAt,
              routineId: Value(routine?.id),
              routineName: Value(routine?.name),
            ),
          );

  Future<void> finishSession(int id, {required DateTime finishedAt}) async {
    await (_db.update(_db.workoutSessions)..where((t) => t.id.equals(id)))
        .write(WorkoutSessionsCompanion(finishedAt: Value(finishedAt)));
  }

  /// Deletes the workout and its sets.
  Future<void> deleteSession(int id) async {
    await (_db.delete(_db.workoutSessions)..where((t) => t.id.equals(id))).go();
  }

  /// Saves all the [sets] of one exercise. Sets that are not in the list are
  /// deleted, so the screen calls this after every add, edit and remove.
  Future<void> saveSets({
    required int sessionId,
    required int exerciseId,
    required List<WorkoutSet> sets,
  }) => _db.transaction(() async {
    await (_db.delete(_db.setEntries)..where(
          (t) =>
              t.sessionId.equals(sessionId) &
              t.exerciseId.equals(exerciseId) &
              t.setNumber.isBiggerThanValue(sets.length),
        ))
        .go();
    for (final (index, set) in sets.indexed) {
      final row = SetEntriesCompanion.insert(
        sessionId: sessionId,
        exerciseId: exerciseId,
        setNumber: index + 1,
        weightKg: set.weightKg,
        reps: set.reps,
        done: set.done,
      );
      // An update keeps the row id, which gives the order of the exercises.
      await _db
          .into(_db.setEntries)
          .insert(
            row,
            onConflict: DoUpdate(
              (_) => row,
              target: [
                _db.setEntries.sessionId,
                _db.setEntries.exerciseId,
                _db.setEntries.setNumber,
              ],
            ),
          );
    }
  });

  /// Every workout with its sets, the newest first. An active workout has no
  /// `finishedAt`.
  Future<List<WorkoutSession>> loadSessions() => _db.transaction(() async {
    final sessions =
        await (_db.select(_db.workoutSessions)..orderBy([
              (t) => OrderingTerm.desc(t.startedAt),
              (t) => OrderingTerm.desc(t.id),
            ]))
            .get();
    final entries = await (_db.select(_db.setEntries).join([
      innerJoin(
        _db.exercises,
        _db.exercises.id.equalsExp(_db.setEntries.exerciseId),
      ),
    ])..orderBy([OrderingTerm.asc(_db.setEntries.id)])).get();

    // Session id, then exercise id. A map keeps the order of its keys.
    final logs = <int, Map<int, ExerciseLog>>{};
    for (final row in entries) {
      final entry = row.readTable(_db.setEntries);
      logs
          .putIfAbsent(entry.sessionId, () => {})
          .putIfAbsent(
            entry.exerciseId,
            () => ExerciseLog(
              exercise: _toExercise(row.readTable(_db.exercises)),
              sets: [],
            ),
          )
          .sets
          .add(
            WorkoutSet(
              weightKg: entry.weightKg,
              reps: entry.reps,
              done: entry.done,
            ),
          );
    }
    return [
      for (final row in sessions)
        WorkoutSession(
          id: row.id,
          routineId: row.routineId,
          routineName: row.routineName,
          startedAt: row.startedAt,
          finishedAt: row.finishedAt,
          exercises: [...?logs[row.id]?.values],
        ),
    ];
  });

  Future<void> _insertRoutineExercises(
    int routineId,
    List<RoutineExercise> exercises,
  ) => _db.batch(
    (batch) => batch.insertAll(_db.routineExercises, [
      for (final (index, item) in exercises.indexed)
        RoutineExercisesCompanion.insert(
          routineId: routineId,
          exerciseId: item.exercise.id,
          position: index,
          defaultRestSeconds: item.restSeconds,
        ),
    ]),
  );

  Exercise _toExercise(ExerciseRow row) => Exercise(
    id: row.id,
    name: row.name,
    primaryMuscles: row.primaryMuscles,
    secondaryMuscles: row.secondaryMuscles,
    aliases: row.aliases,
    equipment: row.equipment,
  );
}
