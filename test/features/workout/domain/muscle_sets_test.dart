import 'package:flutter_test/flutter_test.dart';
import 'package:ironprep/features/workout/domain/exercise.dart';
import 'package:ironprep/features/workout/domain/muscle_sets.dart';
import 'package:ironprep/features/workout/domain/workout_session.dart';

void main() {
  const bench = Exercise(
    id: 1,
    name: 'Bench press',
    primaryMuscles: [Muscle.chest],
    secondaryMuscles: [Muscle.triceps, Muscle.shoulders],
  );
  const pushdown = Exercise(
    id: 2,
    name: 'Pushdown',
    primaryMuscles: [Muscle.triceps],
  );

  ExerciseLog log(Exercise exercise, {required int done, int open = 0}) =>
      ExerciseLog(
        exercise: exercise,
        sets: [
          for (var i = 0; i < done + open; i++)
            WorkoutSet(weightKg: 50, reps: 8, done: i < done),
        ],
      );

  test('a secondary muscle gets half a set', () {
    expect(muscleSets([log(bench, done: 3)]), {
      Muscle.chest: 3.0,
      Muscle.shoulders: 1.5,
      Muscle.triceps: 1.5,
    });
  });

  test('the exercises of a workout add up, the most worked first', () {
    final sets = muscleSets([log(bench, done: 3), log(pushdown, done: 4)]);

    expect(sets.entries.map((e) => (e.key, e.value)), [
      (Muscle.triceps, 5.5),
      (Muscle.chest, 3.0),
      (Muscle.shoulders, 1.5),
    ]);
  });

  test('only the done sets count', () {
    expect(muscleSets([log(pushdown, done: 1, open: 2)]), {
      Muscle.triceps: 1.0,
    });
    expect(muscleSets([log(bench, done: 0, open: 3)]), isEmpty);
  });
}
