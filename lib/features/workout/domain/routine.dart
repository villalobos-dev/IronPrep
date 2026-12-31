import 'exercise.dart';

/// Rest after a set when the user does not choose another time.
const defaultRestSeconds = 90;

/// A plan that the user repeats, for example "Push day".
class Routine {
  const Routine({
    required this.id,
    required this.name,
    required this.exercises,
  });

  final int id;
  final String name;

  /// In the order of the workout. Each exercise appears one time.
  final List<RoutineExercise> exercises;
}

/// An exercise inside a routine, with its own rest time.
class RoutineExercise {
  const RoutineExercise({
    required this.exercise,
    this.restSeconds = defaultRestSeconds,
  });

  final Exercise exercise;
  final int restSeconds;
}
