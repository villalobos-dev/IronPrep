import 'user_profile.dart';

/// What one tupper must contain.
class TupperTargets {
  const TupperTargets({required this.kcal, required this.protein});

  /// Splits the share of the day that the tuppers cover equally between them.
  factory TupperTargets.fromProfile(UserProfile profile) {
    double perTupper(double daily) =>
        daily * profile.tupperSharePct / 100 / profile.tuppersPerDay;

    return TupperTargets(
      kcal: perTupper(profile.dailyKcal),
      protein: perTupper(profile.dailyProtein),
    );
  }

  final double kcal;

  /// Grams.
  final double protein;
}
