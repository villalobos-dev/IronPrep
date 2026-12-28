import '../domain/profile_limits.dart';
import '../domain/tupper_targets.dart';
import '../domain/user_profile.dart';

/// Visible text of the profile.
abstract final class ProfileStrings {
  static const title = 'Set your daily targets';
  static const welcome =
      'Welcome to IronPrep. The app uses your targets to calculate how much '
      'food goes in each tupper.';

  static const kcal = 'Calories per day';
  static const protein = 'Protein per day';
  static const tuppers = 'Tuppers per day';
  static const share = 'Share of the day the tuppers cover';

  static const kcalUnit = 'kcal';
  static const proteinUnit = 'g';
  static const shareUnit = '%';

  static const eachTupper = 'Each tupper gets';
  static const noTargets = 'Fill in the four fields';
  static const notice = 'IronPrep does not give medical or nutrition advice.';

  static const save = 'Save targets';
  static const saveFailed = 'Your targets are not saved';
  static const saveFailedHelp = 'Try again. If it fails, restart the app.';

  static String outOfRange(ProfileLimits limits) =>
      'Enter a number from ${limits.min} to ${limits.max}';

  static String targets(TupperTargets targets) =>
      '${targets.kcal.round()} kcal, ${_oneDecimal(targets.protein)} g protein';

  static String summary(UserProfile profile) {
    final tuppers = profile.tuppersPerDay;
    return '${profile.dailyKcal.round()} kcal, '
        '${_oneDecimal(profile.dailyProtein)} g protein, '
        '$tuppers ${tuppers == 1 ? 'tupper' : 'tuppers'}';
  }

  /// 52.5 stays 52.5, and 50.0 becomes 50.
  static String _oneDecimal(double value) =>
      value.toStringAsFixed(1).replaceFirst(RegExp(r'\.0$'), '');
}
