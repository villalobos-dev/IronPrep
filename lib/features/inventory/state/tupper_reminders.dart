import 'package:flutter/foundation.dart';

import '../../../core/notifications/notification_service.dart';
import '../../../core/notifications/reminder_type.dart';
import '../domain/shelf_life.dart';
import '../domain/tupper.dart';
import '../ui/inventory_strings.dart';

/// Reminds the user in the morning of the last day to eat a tupper.
///
/// Each day has one reminder with all its tuppers, so a big batch does not
/// fill the phone with notifications.
class TupperReminders {
  TupperReminders(this._notifications);

  /// The hour of the reminder, early enough to take the tupper to lunch.
  static const hour = 9;

  final NotificationService _notifications;

  /// The latest update. The next one waits for it, so two never mix.
  Future<void> _latest = Future.value();

  /// Makes the reminders match [fridge]. An error does not reach the caller,
  /// because the change of the tuppers is already saved.
  Future<void> update(List<TupperGroup> fridge, {required DateTime now}) {
    return _latest = _latest.then((_) => _update(fridge, now)).catchError((
      Object error,
    ) {
      debugPrint('The tupper reminders did not change: $error');
    });
  }

  Future<void> _update(List<TupperGroup> fridge, DateTime now) async {
    var hasPermission = false;

    // Food stays in the fridge for at most [fridgeDays], so no later day has
    // a reminder. A day without tuppers loses the reminder it had.
    for (var i = 0; i <= fridgeDays; i++) {
      final day = eatByDate(now, i);
      final id = daysBetween(DateTime(2020), day);
      final toEat = fridge.where((g) => daysBetween(day, g.first.eatBy!) == 0);

      if (toEat.isEmpty) {
        await _notifications.cancel(ReminderType.tupper, id: id);
        continue;
      }
      // Asks only when there is a reason that the user understands.
      hasPermission = hasPermission || await _notifications.requestPermission();
      if (!hasPermission) return;
      await _notifications.schedule(
        ReminderType.tupper,
        id: id,
        at: day.copyWith(hour: hour),
        title: InventoryStrings.reminderTitle,
        body: toEat.map(InventoryStrings.title).join(', '),
      );
    }
  }
}
