import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;

import 'reminder_type.dart';

/// Shows reminders at a later time, also when the app is closed.
///
/// Call [requestPermission] before the first reminder. A reminder is known by
/// its type and by the id of the caller's object:
///
/// ```dart
/// await notifications.schedule(
///   ReminderType.tupper,
///   id: tupper.id,
///   at: morning,
///   title: 'Eat it today',
///   body: tupper.recipeName,
/// );
/// await notifications.cancel(ReminderType.tupper, id: tupper.id);
/// ```
class NotificationService {
  final _plugin = FlutterLocalNotificationsPlugin();

  late final Future<void> _ready = _plugin.initialize(
    settings: const InitializationSettings(
      android: AndroidInitializationSettings('ic_notification'),
      iOS: _darwinSettings,
      macOS: _darwinSettings,
    ),
  );

  /// The app asks with [requestPermission], not when it starts.
  static const _darwinSettings = DarwinInitializationSettings(
    requestAlertPermission: false,
    requestBadgePermission: false,
    requestSoundPermission: false,
  );

  /// Asks the user one time. Later calls only return the saved answer.
  Future<bool> requestPermission() async {
    await _ready;
    final granted =
        await _plugin
            .resolvePlatformSpecificImplementation<
              AndroidFlutterLocalNotificationsPlugin
            >()
            ?.requestNotificationsPermission() ??
        await _plugin
            .resolvePlatformSpecificImplementation<
              MacOSFlutterLocalNotificationsPlugin
            >()
            ?.requestPermissions(alert: true, sound: true);
    return granted ?? false;
  }

  /// Shows a reminder at [at], or some minutes later when Android saves
  /// battery. It replaces the earlier reminder with the same [type] and [id].
  /// A time in the past only removes the earlier reminder.
  Future<void> schedule(
    ReminderType type, {
    required int id,
    required DateTime at,
    required String title,
    required String body,
  }) async {
    await cancel(type, id: id);
    if (!at.isAfter(DateTime.now())) return;

    await _plugin.zonedSchedule(
      id: type.notificationId(id),
      // UTC is the same moment, and needs no time zone data.
      scheduledDate: tz.TZDateTime.from(at, tz.UTC),
      title: title,
      body: body,
      notificationDetails: NotificationDetails(
        android: AndroidNotificationDetails(
          type.channelId,
          type.channelName,
          importance: Importance.high,
          priority: Priority.high,
        ),
      ),
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
    );
  }

  /// Removes the reminder, also when it is already on the screen.
  Future<void> cancel(ReminderType type, {required int id}) async {
    await _ready;
    await _plugin.cancel(id: type.notificationId(id));
  }
}
