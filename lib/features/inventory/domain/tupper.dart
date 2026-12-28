/// One tupper in the fridge or the freezer.
class Tupper {
  const Tupper({
    required this.id,
    required this.batchId,
    required this.recipeName,
    required this.cookedAt,
    required this.eatBy,
  });

  final int id;
  final int batchId;
  final String recipeName;
  final DateTime cookedAt;

  /// The last day to eat it, or null when it is frozen.
  final DateTime? eatBy;
}

/// Tuppers of one batch with the same date. The list shows them as one card.
class TupperGroup {
  const TupperGroup(this.tuppers)
    : assert(tuppers.length > 0, 'A group has at least one tupper');

  final List<Tupper> tuppers;

  /// The tupper that an action changes. All of them are equal.
  Tupper get first => tuppers.first;
  int get count => tuppers.length;
}

/// Groups equal tuppers and keeps the order of [tuppers].
List<TupperGroup> groupTuppers(Iterable<Tupper> tuppers) {
  final groups = <(int, DateTime?), List<Tupper>>{};
  for (final tupper in tuppers) {
    groups.putIfAbsent((tupper.batchId, tupper.eatBy), () => []).add(tupper);
  }
  return [for (final group in groups.values) TupperGroup(group)];
}
