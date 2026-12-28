import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ironprep/core/database/app_database.dart';
import 'package:ironprep/features/inventory/data/inventory_repository.dart';
import 'package:ironprep/features/inventory/state/inventory_notifier.dart';
import 'package:ironprep/features/inventory/state/tupper_reminders.dart';

import '../../../test_helpers.dart';

void main() {
  final cookedAt = DateTime(2027, 1, 10, 20);

  late AppDatabase db;
  late InventoryNotifier notifier;
  late FakeNotifications notifications;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    notifications = FakeNotifications();
    notifier = InventoryNotifier(
      InventoryRepository(db),
      TupperReminders(notifications),
    );
  });
  tearDown(() => db.close());

  Future<void> cook(String name, int tuppers, [DateTime? date]) =>
      notifier.saveBatch(
        recipeName: name,
        tuppers: tuppers,
        cookedAt: date ?? cookedAt,
      );

  test('a new inventory is empty', () async {
    expect(notifier.isLoaded, isFalse);
    await notifier.load();

    expect(notifier.isLoaded, isTrue);
    expect(notifier.fridge, isEmpty);
    expect(notifier.freezer, isEmpty);
  });

  test('a new batch is one group in the fridge for 3 days', () async {
    await cook('Chickpea stew', 4);

    final group = notifier.fridge.single;
    expect(group.count, 4);
    expect(group.first.recipeName, 'Chickpea stew');
    expect(group.first.cookedAt, cookedAt);
    expect(group.first.eatBy, DateTime(2027, 1, 13));
    expect(notifier.freezer, isEmpty);
  });

  test('a batch without tuppers is an error and saves nothing', () async {
    await expectLater(cook('Nothing', 0), throwsArgumentError);
    expect(await db.select(db.batches).get(), isEmpty);
  });

  test('the fridge shows the tuppers to eat first at the top', () async {
    await cook('New', 1, DateTime(2027, 1, 12));
    await cook('Old', 1);

    expect(notifier.fridge.map((g) => g.first.recipeName), ['Old', 'New']);
  });

  test('two batches of the same recipe stay apart', () async {
    await cook('Stew', 1);
    await cook('Stew', 1);

    expect(notifier.fridge, hasLength(2));
  });

  test('freeze moves one tupper, and the fridge gives it one day', () async {
    await cook('Stew', 3);

    await notifier.freeze(notifier.fridge.single.first);
    expect(notifier.fridge.single.count, 2);
    expect(notifier.freezer.single.count, 1);

    await notifier.moveToFridge(
      notifier.freezer.single.first,
      today: DateTime(2027, 2, 1, 9),
    );
    expect(notifier.freezer, isEmpty);
    expect(notifier.fridge.last.first.eatBy, DateTime(2027, 2, 2));
  });

  test('each change of the tuppers updates the reminders', () async {
    await cook('Stew', 1, DateTime.now());
    await pumpEventQueue();
    expect(notifications.reminders.values.single.body, 'Stew');

    await notifier.freeze(notifier.fridge.single.first);
    await pumpEventQueue();
    expect(notifications.reminders, isEmpty);
  });

  test('remove deletes one tupper and restore puts it back', () async {
    await cook('Stew', 1);
    final tupper = notifier.fridge.single.first;

    await notifier.remove(tupper);
    expect(notifier.fridge, isEmpty);

    await notifier.restore(tupper);
    expect(notifier.fridge.single.first.id, tupper.id);
    expect(notifier.fridge.single.first.eatBy, tupper.eatBy);
  });
}
