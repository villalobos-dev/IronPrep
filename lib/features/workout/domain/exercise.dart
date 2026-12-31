/// The main muscle group of an exercise. The database stores these names, so
/// do not rename a value.
enum MuscleGroup { chest, back, legs, shoulders, arms, core }

/// One exercise of the catalogue, for example the bench press.
class Exercise {
  const Exercise({
    required this.id,
    required this.name,
    required this.muscleGroup,
  });

  final int id;
  final String name;
  final MuscleGroup muscleGroup;
}
