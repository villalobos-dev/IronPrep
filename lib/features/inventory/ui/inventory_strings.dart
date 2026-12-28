import '../domain/shelf_life.dart';
import '../domain/tupper.dart';

/// Visible text of the tupper inventory.
abstract final class InventoryStrings {
  static const fridge = 'Fridge';
  static const freezer = 'Freezer';
  static const empty = 'No tuppers yet. The ones you cook appear here.';

  static const eaten = 'Eaten';
  static const freeze = 'Freeze';
  static const moveToFridge = 'To fridge';
  static const throwAway = 'Throw away';
  static const undo = 'Undo';

  static const changeFailed = 'The tupper did not change';
  static const changeFailedHelp = 'Try again. If it fails, restart the app.';

  static const reminderTitle = 'Last day to eat';

  static String title(TupperGroup group) => group.count == 1
      ? group.first.recipeName
      : '${group.first.recipeName} × ${group.count}';

  static String removed(Tupper tupper) => '${tupper.recipeName}: 1 removed';

  /// For example "Day 1. 2 days left." Day 0 is the day of the cooking.
  static String status(Tupper tupper, DateTime today) {
    final day = 'Day ${daysBetween(tupper.cookedAt, today)}.';
    final eatBy = tupper.eatBy;
    if (eatBy == null) return '$day Frozen.';

    return switch (daysBetween(today, eatBy)) {
      < 0 => '$day Too old to eat.',
      0 => '$day Eat it today.',
      1 => '$day 1 day left.',
      final left => '$day $left days left.',
    };
  }
}
