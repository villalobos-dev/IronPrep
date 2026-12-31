import 'exercise.dart';

/// One visit to the gym.
class WorkoutSession {
  const WorkoutSession({
    required this.id,
    required this.routineId,
    required this.routineName,
    required this.startedAt,
    required this.finishedAt,
    required this.exercises,
  });

  final int id;

  /// Null for a free workout, or when the user deleted the routine.
  final int? routineId;

  /// The name of the routine when the workout started. Null for a free workout.
  final String? routineName;
  final DateTime startedAt;

  /// Null while the workout is active.
  final DateTime? finishedAt;

  /// Only the exercises that have sets.
  final List<ExerciseLog> exercises;
}

/// The sets of one exercise in one session, in order.
class ExerciseLog {
  const ExerciseLog({required this.exercise, required this.sets});

  final Exercise exercise;
  final List<WorkoutSet> sets;
}

class WorkoutSet {
  const WorkoutSet({
    required this.weightKg,
    required this.reps,
    this.done = false,
  });

  /// Zero for an exercise without extra weight, such as a pull-up.
  final double weightKg;
  final int reps;

  /// True after the user marks the set.
  final bool done;
}
