import 'package:drift/native.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ironprep/core/database/app_database.dart';
import 'package:ironprep/core/notifications/notification_service.dart';
import 'package:ironprep/core/notifications/reminder_type.dart';
import 'package:ironprep/features/backup/data/backup_files.dart';
import 'package:ironprep/features/profile/data/profile_repository.dart';
import 'package:ironprep/features/profile/domain/user_profile.dart';
import 'package:ironprep/main.dart';

const sampleProfile = UserProfile(
  dailyKcal: 2800,
  dailyProtein: 150,
  tuppersPerDay: 2,
  tupperSharePct: 70,
);

/// Keeps the reminders in memory. The key is the id.
class FakeNotifications implements NotificationService {
  final reminders = <int, ({DateTime at, String body})>{};
  var permission = true;
  var permissionRequests = 0;

  @override
  Future<bool> requestPermission() async {
    permissionRequests++;
    return permission;
  }

  @override
  Future<void> schedule(
    ReminderType type, {
    required int id,
    required DateTime at,
    required String title,
    required String body,
  }) async => reminders[id] = (at: at, body: body);

  @override
  Future<void> cancel(ReminderType type, {required int id}) async =>
      reminders.remove(id);
}

/// An in-memory database. Without a [profile] the app starts on the welcome.
Future<AppDatabase> testDatabase({UserProfile? profile}) async {
  final db = AppDatabase(NativeDatabase.memory());
  addTearDown(db.close);
  if (profile != null) await ProfileRepository(db).save(profile);
  return db;
}

/// Shows [app] with the real notifiers on top of [db].
Future<void> pumpWithDatabase(
  WidgetTester tester,
  AppDatabase db, {
  Widget app = const IronPrepApp(),
  BackupFiles backupFiles = const BackupFiles(),
}) async {
  await tester.pumpWidget(
    AppProviders(
      openDatabase: () => db,
      createNotifications: FakeNotifications.new,
      backupFiles: backupFiles,
      child: app,
    ),
  );
  await tester.pumpAndSettle();
}
