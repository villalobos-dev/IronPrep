// Tries the notifications on a real device.
// Run it with: flutter run -t lib/notifications_demo.dart
import 'package:flutter/material.dart';

import 'core/notifications/notification_service.dart';
import 'core/notifications/reminder_type.dart';
import 'core/theme/app_sizes.dart';
import 'core/theme/app_theme.dart';
import 'core/widgets/primary_button.dart';

void main() =>
    runApp(MaterialApp(theme: AppTheme.dark, home: const NotificationsDemo()));

class NotificationsDemo extends StatefulWidget {
  const NotificationsDemo({super.key});

  @override
  State<NotificationsDemo> createState() => _NotificationsDemoState();
}

class _NotificationsDemoState extends State<NotificationsDemo> {
  final _notifications = NotificationService();
  String _status = 'No reminder yet.';

  Future<void> _run(Future<String> Function() action) async {
    String status;
    try {
      status = await action();
    } on Exception catch (error) {
      status = '$error';
    }
    if (mounted) setState(() => _status = status);
  }

  Future<String> _schedule() async {
    if (!await _notifications.requestPermission()) {
      return 'Notifications are off. Turn them on in the system settings.';
    }
    await _notifications.schedule(
      ReminderType.tupper,
      id: 1,
      at: DateTime.now().add(const Duration(seconds: 10)),
      title: 'Eat it today',
      body: 'Teriyaki chicken',
    );
    return 'It comes in 10 seconds or some minutes. Close the app and wait.';
  }

  Future<String> _cancel() async {
    await _notifications.cancel(ReminderType.tupper, id: 1);
    return 'Cancelled. No reminder comes.';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Notifications')),
      body: Padding(
        padding: const EdgeInsets.all(AppSizes.gap),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: AppSizes.gap,
          children: [
            Text(_status),
            PrimaryButton(
              label: 'Remind me in 10 seconds',
              onPressed: () => _run(_schedule),
            ),
            OutlinedButton(
              onPressed: () => _run(_cancel),
              child: const Text('Cancel the reminder'),
            ),
          ],
        ),
      ),
    );
  }
}
