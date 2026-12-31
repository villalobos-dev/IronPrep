/// The database and `assets/data/exercises.json` store these names, so do not
/// rename a value.
enum Muscle {
  chest,
  back,
  lowerBack,
  trapezius,
  shoulders,
  biceps,
  triceps,
  forearms,
  core,
  glutes,
  quadriceps,
  hamstrings,
  adductors,
  calves,
  tibialis,
  neck,
}

/// One exercise of the catalogue, for example the bench press.
class Exercise {
  const Exercise({
    required this.id,
    required this.name,
    required this.primaryMuscles,
    this.secondaryMuscles = const [],
    this.aliases = const [],
    this.equipment = const [],
  });

  final int id;
  final String name;

  /// The muscles that do most of the work.
  final List<Muscle> primaryMuscles;

  /// The muscles that help.
  final List<Muscle> secondaryMuscles;

  /// Other names, only for the search.
  final List<String> aliases;
  final List<String> equipment;

  /// True when the name or one alias has every word of [search]. Capital
  /// letters and hyphens do not matter, so "pull up" finds "Pull-Up".
  bool matches(String search) {
    final words = _simple(search).split(' ');
    return [name, ...aliases].map(_simple).any((n) => words.every(n.contains));
  }

  static final _notLetters = RegExp(r'[^\p{L}\p{N}]+', unicode: true);

  static String _simple(String text) =>
      text.toLowerCase().replaceAll(_notLetters, ' ').trim();
}
