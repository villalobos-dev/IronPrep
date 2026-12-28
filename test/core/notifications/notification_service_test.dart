import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ironprep/core/notifications/notification_service.dart';
import 'package:ironprep/core/notifications/reminder_type.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
  const channel = MethodChannel('dexterous.com/flutter/local_notifications');
  late List<MethodCall> calls;
  late bool? permission;

  // Plays the Android side of the plugin.
  setUp(() {
    calls = [];
    permission = true;
    debugDefaultTargetPlatformOverride = TargetPlatform.android;
    AndroidFlutterLocalNotificationsPlugin.registerWith();
    messenger.setMockMethodCallHandler(channel, (call) async {
      calls.add(call);
      return switch (call.method) {
        'initialize' => true,
        'requestNotificationsPermission' => permission,
        _ => null,
      };
    });
  });
  tearDown(() {
    debugDefaultTargetPlatformOverride = null;
    messenger.setMockMethodCallHandler(channel, null);
  });

  Future<void> schedule(DateTime at) => NotificationService().schedule(
    ReminderType.tupper,
    id: 7,
    at: at,
    title: 'Eat it today',
    body: 'Teriyaki chicken',
  );

  test('a reminder replaces the earlier one', () async {
    final at = DateTime.now().add(const Duration(days: 1));
    await schedule(at);

    expect(calls.map((c) => c.method), [
      'initialize',
      'cancel',
      'zonedSchedule',
    ]);
    final sent = calls.last.arguments as Map<Object?, Object?>;
    expect(sent['id'], ReminderType.tupper.notificationId(7));
    expect(sent['timeZoneName'], 'Etc/UTC');
    expect(
      DateTime.parse('${sent['scheduledDateTime']}Z'),
      at.toUtc().copyWith(millisecond: 0, microsecond: 0),
    );
    final android = sent['platformSpecifics']! as Map<Object?, Object?>;
    expect(android['channelId'], 'tuppers');
    expect(android['scheduleMode'], 'inexactAllowWhileIdle');
  });

  test('a time in the past schedules nothing', () async {
    await schedule(DateTime.now().subtract(const Duration(minutes: 1)));

    expect(calls.map((c) => c.method), ['initialize', 'cancel']);
  });

  test('the permission is the answer of the user', () async {
    expect(await NotificationService().requestPermission(), isTrue);
    permission = false;
    expect(await NotificationService().requestPermission(), isFalse);
  });

  test('two types never share a notification id', () {
    final ids = {
      for (final type in ReminderType.values)
        for (var id = 0; id < 100; id++) type.notificationId(id),
    };
    expect(ids, hasLength(ReminderType.values.length * 100));
  });
}
