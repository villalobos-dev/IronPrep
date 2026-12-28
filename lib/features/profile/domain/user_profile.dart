/// The daily targets of the user and how much of them the tuppers cover.
class UserProfile {
  const UserProfile({
    required this.dailyKcal,
    required this.dailyProtein,
    required this.tuppersPerDay,
    required this.tupperSharePct,
  }) : assert(tuppersPerDay > 0, 'The targets divide by tuppersPerDay');

  final double dailyKcal;

  /// Grams per day.
  final double dailyProtein;
  final int tuppersPerDay;

  /// Part of the day that all the tuppers cover together, from 0 to 100.
  final double tupperSharePct;
}
