import 'dart:io';

import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ironprep/core/database/app_database.dart';
import 'package:ironprep/features/backup/data/backup_repository.dart';
import 'package:ironprep/features/backup/domain/backup.dart';
import 'package:ironprep/features/workout/data/workout_repository.dart';
import 'package:ironprep/features/workout/domain/exercise.dart';
import 'package:ironprep/features/workout/domain/routine.dart';
import 'package:ironprep/features/workout/domain/workout_session.dart';

import '../../../test_helpers.dart';

void main() {
  // The backup test uses a second phone.
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  late AppDatabase db;
  late WorkoutRepository repository;
  late Exercise squat;
  late Exercise bench;
  final monday = DateTime(2027, 1, 11, 18);

  setUp(() async {
    db = await testDatabase();
    repository = WorkoutRepository(db);
    final exercises = await repository.loadExercises();
    squat = exercises.singleWhere((e) => e.name == 'Barbell Squat');
    bench = exercises.singleWhere((e) => e.name == 'Barbell Bench Press');
  });

  Future<void> save(int session, Exercise exercise, List<WorkoutSet> sets) =>
      repository.saveSets(
        sessionId: session,
        exerciseId: exercise.id,
        sets: sets,
      );

  /// One record per set, in the order of the screen.
  List<(String, double, int, bool)> setsOf(WorkoutSession session) => [
    for (final log in session.exercises)
      for (final set in log.sets)
        (log.exercise.name, set.weightKg, set.reps, set.done),
  ];

  test('a new database has exercises for every muscle', () async {
    final exercises = await repository.loadExercises();

    expect(exercises, hasLength(742));
    expect(exercises.expand((e) => e.primaryMuscles).toSet(), {
      ...Muscle.values,
    });
    expect(bench.primaryMuscles, [Muscle.chest]);
    expect(bench.secondaryMuscles, [Muscle.triceps, Muscle.shoulders]);
    expect(bench.aliases, contains('Flat Bench Press'));
    expect(bench.equipment, ['Barbell', 'Bench']);
  });

  test('a muscle is primary or secondary in an exercise, not both', () async {
    for (final e in await repository.loadExercises()) {
      final muscles = [...e.primaryMuscles, ...e.secondaryMuscles];
      expect(e.primaryMuscles, isNotEmpty, reason: e.name);
      expect(muscles.toSet(), hasLength(muscles.length), reason: e.name);
    }
  });

  test('a new exercise goes in its place from A to Z', () async {
    await repository.addExercise(
      'My press',
      primaryMuscles: [Muscle.shoulders],
      secondaryMuscles: [Muscle.triceps],
    );

    final exercises = await repository.loadExercises();
    final names = [for (final e in exercises) e.name];
    expect(names, [...names]..sort());
    final added = exercises.singleWhere((e) => e.name == 'My press');
    expect(added.primaryMuscles, [Muscle.shoulders]);
    expect(added.secondaryMuscles, [Muscle.triceps]);
  });

  test('two exercises cannot have the same name', () async {
    await expectLater(
      repository.addExercise(
        'Barbell Squat',
        primaryMuscles: [Muscle.quadriceps],
      ),
      throwsA(anything),
    );
  });

  test('the initial exercises come only one time', () async {
    final folder = await Directory.systemTemp.createTemp('ironprep_test');
    addTearDown(() => folder.delete(recursive: true));
    final file = File('${folder.path}/test.sqlite');

    for (var start = 0; start < 2; start++) {
      final saved = AppDatabase(NativeDatabase(file));
      final exercises = await WorkoutRepository(saved).loadExercises();
      await saved.close();
      expect(exercises, hasLength(742));
    }
  });

  test('a routine keeps the order and the rest of its exercises', () async {
    await repository.addRoutine('Full body', [
      RoutineExercise(exercise: squat, restSeconds: 120),
      RoutineExercise(exercise: bench),
    ]);
    await repository.addRoutine('Empty', []);

    final [routine, empty] = await repository.loadRoutines();
    expect(routine.name, 'Full body');
    expect(routine.exercises.map((e) => (e.exercise.name, e.restSeconds)), [
      ('Barbell Squat', 120),
      ('Barbell Bench Press', 90),
    ]);
    expect(empty.exercises, isEmpty);
  });

  test('an update replaces only that routine', () async {
    final id = await repository.addRoutine('Push', [
      RoutineExercise(exercise: squat),
      RoutineExercise(exercise: bench),
    ]);
    await repository.addRoutine('Legs', [RoutineExercise(exercise: squat)]);

    await repository.updateRoutine(
      Routine(
        id: id,
        name: 'Push day',
        exercises: [
          RoutineExercise(exercise: bench),
          RoutineExercise(exercise: squat),
        ],
      ),
    );

    final [push, legs] = await repository.loadRoutines();
    expect(push.name, 'Push day');
    expect(push.exercises.map((e) => e.exercise.name), [
      'Barbell Bench Press',
      'Barbell Squat',
    ]);
    expect(legs.exercises, hasLength(1));
  });

  test('a workout is active until it is finished', () async {
    final id = await repository.startSession(startedAt: monday);
    expect((await repository.loadSessions()).single.finishedAt, isNull);

    final end = monday.add(const Duration(hours: 1));
    await repository.finishSession(id, finishedAt: end);

    final session = (await repository.loadSessions()).single;
    expect(session.startedAt, monday);
    expect(session.finishedAt, end);
    expect(session.routineId, isNull);
    expect(session.routineName, isNull);
    expect(session.exercises, isEmpty);
  });

  test('sets can be added, edited and removed', () async {
    final id = await repository.startSession(startedAt: monday);
    await save(id, squat, const [WorkoutSet(weightKg: 100, reps: 5)]);
    await save(id, bench, const [
      WorkoutSet(weightKg: 75, reps: 8),
      WorkoutSet(weightKg: 72.5, reps: 8),
    ]);
    await save(id, squat, const [
      WorkoutSet(weightKg: 105, reps: 5, done: true),
      WorkoutSet(weightKg: 105, reps: 4),
    ]);
    await save(id, bench, const [WorkoutSet(weightKg: 72.5, reps: 8)]);

    // The squat stays first, because the user did it first.
    expect(setsOf((await repository.loadSessions()).single), [
      ('Barbell Squat', 105.0, 5, true),
      ('Barbell Squat', 105.0, 4, false),
      ('Barbell Bench Press', 72.5, 8, false),
    ]);
  });

  test('the newest workout is first and keeps its own sets', () async {
    final old = await repository.startSession(startedAt: monday);
    final recent = await repository.startSession(
      startedAt: monday.add(const Duration(days: 2)),
    );
    await save(old, squat, const [WorkoutSet(weightKg: 100, reps: 5)]);
    await save(recent, squat, const [WorkoutSet(weightKg: 110, reps: 3)]);

    final sessions = await repository.loadSessions();
    expect(sessions.map((s) => s.id), [recent, old]);
    expect(setsOf(sessions.first), [('Barbell Squat', 110.0, 3, false)]);

    await repository.deleteSession(recent);
    expect((await repository.loadSessions()).single.id, old);
    expect(await db.select(db.setEntries).get(), hasLength(1));
  });

  test('a workout keeps the name that the routine had that day', () async {
    await repository.addRoutine('Legs', []);
    final legs = (await repository.loadRoutines()).single;
    await repository.startSession(startedAt: monday, routine: legs);

    await repository.updateRoutine(
      Routine(id: legs.id, name: 'Leg day', exercises: const []),
    );
    await repository.startSession(
      startedAt: monday.add(const Duration(days: 7)),
      routine: (await repository.loadRoutines()).single,
    );

    final sessions = await repository.loadSessions();
    expect(sessions.map((s) => s.routineName), ['Leg day', 'Legs']);
    expect(sessions.map((s) => s.routineId), [legs.id, legs.id]);
  });

  test('the history stays after the routine is deleted', () async {
    await repository.addRoutine('Legs', [RoutineExercise(exercise: squat)]);
    final routine = (await repository.loadRoutines()).single;
    final id = await repository.startSession(
      startedAt: monday,
      routine: routine,
    );
    await save(id, squat, const [WorkoutSet(weightKg: 100, reps: 5)]);
    expect((await repository.loadSessions()).single.routineId, routine.id);

    await repository.deleteRoutine(routine.id);

    expect(await repository.loadRoutines(), isEmpty);
    final session = (await repository.loadSessions()).single;
    expect(session.routineId, isNull);
    expect(session.routineName, 'Legs');
    expect(session.exercises, hasLength(1));
  });

  test('a backup restores the workouts on a phone with other data', () async {
    Future<void> fill(WorkoutRepository repository, double weight) async {
      final exercise = (await repository.loadExercises()).singleWhere(
        (e) => e.name == 'Barbell Bench Press',
      );
      await repository.addRoutine('Day $weight', [
        RoutineExercise(exercise: exercise),
      ]);
      final id = await repository.startSession(
        startedAt: monday,
        routine: (await repository.loadRoutines()).single,
      );
      await repository.saveSets(
        sessionId: id,
        exerciseId: exercise.id,
        sets: [WorkoutSet(weightKg: weight, reps: 5, done: true)],
      );
    }

    await fill(repository, 100);
    final file = (await BackupRepository(db).create()).toJson();

    final otherDb = await testDatabase();
    final other = WorkoutRepository(otherDb);
    await other.addExercise('My row', primaryMuscles: [Muscle.back]);
    await fill(other, 50);
    await BackupRepository(otherDb).restore(Backup.fromJson(file));

    expect(
      (await BackupRepository(otherDb).create()).tables,
      (await BackupRepository(db).create()).tables,
    );
    final session = (await other.loadSessions()).single;
    expect(session.routineId, isNotNull);
    expect(session.routineName, 'Day 100.0');
    expect(setsOf(session), [('Barbell Bench Press', 100.0, 5, true)]);
    expect((await other.loadRoutines()).single.exercises, hasLength(1));
  });
}
