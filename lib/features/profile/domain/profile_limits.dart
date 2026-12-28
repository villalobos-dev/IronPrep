/// The values that the profile accepts. Both ends are valid.
enum ProfileLimits {
  dailyKcal(1200, 5000),
  dailyProtein(40, 300),
  tuppersPerDay(1, 6),
  tupperSharePct(10, 100);

  const ProfileLimits(this.min, this.max);

  final int min;
  final int max;

  bool accepts(double? value) => value != null && value >= min && value <= max;
}
