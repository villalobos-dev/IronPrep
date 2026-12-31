import 'exercise.dart';
import 'workout_session.dart';

/// A set counts 1 for a primary muscle and this for a secondary muscle.
const secondaryMuscleShare = 0.5;

/// How many sets each muscle did, the most worked muscle first.
///
/// Three sets of bench press give 3 to the chest, and 1.5 to the triceps and
/// the shoulders. Only the sets that the user marked as done count. A muscle
/// without sets is not in the map.
Map<Muscle, double> muscleSets(Iterable<ExerciseLog> logs) {
  final totals = <Muscle, double>{};
  void add(List<Muscle> muscles, double sets) {
    for (final muscle in muscles) {
      totals[muscle] = (totals[muscle] ?? 0) + sets;
    }
  }

  for (final log in logs) {
    final done = log.sets.where((set) => set.done).length;
    if (done == 0) continue;
    add(log.exercise.primaryMuscles, done.toDouble());
    add(log.exercise.secondaryMuscles, done * secondaryMuscleShare);
  }

  final sorted = totals.entries.toList()
    ..sort((a, b) {
      final bySets = b.value.compareTo(a.value);
      return bySets != 0 ? bySets : a.key.index.compareTo(b.key.index);
    });
  return Map.fromEntries(sorted);
}
