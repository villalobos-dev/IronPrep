import 'package:drift/native.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ironprep/core/database/app_database.dart';
import 'package:ironprep/features/profile/data/profile_repository.dart';
import 'package:ironprep/features/profile/domain/user_profile.dart';
import 'package:ironprep/main.dart';

const sampleProfile = UserProfile(
  dailyKcal: 2800,
  dailyProtein: 150,
  tuppersPerDay: 2,
  tupperSharePct: 70,
);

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
}) async {
  await tester.pumpWidget(AppProviders(openDatabase: () => db, child: app));
  await tester.pumpAndSettle();
}
