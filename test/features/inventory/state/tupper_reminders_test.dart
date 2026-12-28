import 'package:flutter_test/flutter_test.dart';
import 'package:ironprep/core/notifications/reminder_type.dart';
import 'package:ironprep/features/inventory/domain/tupper.dart';
import 'package:ironprep/features/inventory/state/tupper_reminders.dart';

import '../../../test_helpers.dart';

void main() {
  final now = DateTime(2027, 1, 10, 20);

  late FakeNotifications notifications;
  late TupperReminders reminders;

  setUp(() {
    notifications = FakeNotifications();
    reminders = TupperReminders(notifications);
  });

  var nextId = 1;
  TupperGroup group(String name, DateTime eatBy, {int count = 1}) =>
      TupperGroup([
        for (var i = 0; i < count; i++)
          Tupper(
            id: nextId++,
            batchId: 1,
            recipeName: name,
            cookedAt: now,
            eatBy: eatBy,
          ),
      ]);

  test('the reminder comes at 9:00 of the last day', () async {
    await reminders.update([group('Stew', DateTime(2027, 1, 13))], now: now);

    final reminder = notifications.reminders.values.single;
    expect(reminder.at, DateTime(2027, 1, 13, 9));
    expect(reminder.body, 'Stew');
  });

  test('tuppers of the same day share one reminder', () async {
    await reminders.update([
      group('Pasta', DateTime(2027, 1, 12)),
      group('Stew', DateTime(2027, 1, 13), count: 4),
      group('Rice', DateTime(2027, 1, 13)),
    ], now: now);

    expect(notifications.reminders.values.map((r) => r.body), [
      'Pasta',
      'Stew × 4, Rice',
    ]);
  });

  test('a day without tuppers loses its reminder', () async {
    await reminders.update([group('Stew', DateTime(2027, 1, 13))], now: now);
    await reminders.update([], now: now.add(const Duration(days: 1)));

    expect(notifications.reminders, isEmpty);
  });

  test('two quick updates keep the result of the last one', () async {
    final first = reminders.update([
      group('Stew', DateTime(2027, 1, 13)),
    ], now: now);
    final second = reminders.update([], now: now);
    await Future.wait([first, second]);

    expect(notifications.reminders, isEmpty);
  });

  test('an empty or old fridge does not ask for permission', () async {
    await reminders.update([], now: now);
    await reminders.update([group('Old', DateTime(2027, 1, 9))], now: now);

    expect(notifications.permissionRequests, 0);
  });

  test('without permission there is no reminder', () async {
    notifications.permission = false;
    await reminders.update([group('Stew', DateTime(2027, 1, 13))], now: now);

    expect(notifications.reminders, isEmpty);
  });

  test('an error does not stop the next update', () async {
    final broken = _BrokenOnce();
    reminders = TupperReminders(broken);
    await reminders.update([], now: now);
    await reminders.update([group('Stew', DateTime(2027, 1, 13))], now: now);

    expect(broken.reminders, hasLength(1));
  });
}

class _BrokenOnce extends FakeNotifications {
  var _isBroken = true;

  @override
  Future<void> cancel(ReminderType type, {required int id}) async {
    if (_isBroken) {
      _isBroken = false;
      throw StateError('No plugin');
    }
    await super.cancel(type, id: id);
  }
}
