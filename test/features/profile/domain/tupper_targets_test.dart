import 'package:flutter_test/flutter_test.dart';
import 'package:ironprep/features/profile/domain/tupper_targets.dart';
import 'package:ironprep/features/profile/domain/user_profile.dart';

void main() {
  TupperTargets targets({required int tuppers, required double share}) =>
      TupperTargets.fromProfile(
        UserProfile(
          dailyKcal: 2800,
          dailyProtein: 150,
          tuppersPerDay: tuppers,
          tupperSharePct: share,
        ),
      );

  test('the tuppers divide their share of the day equally', () {
    final result = targets(tuppers: 2, share: 70);

    expect(result.kcal, closeTo(980, 0.001));
    expect(result.protein, closeTo(52.5, 0.001));
  });

  test('one tupper that covers 100% gets the whole day', () {
    final result = targets(tuppers: 1, share: 100);

    expect(result.kcal, closeTo(2800, 0.001));
    expect(result.protein, closeTo(150, 0.001));
  });
}
