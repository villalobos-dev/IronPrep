import 'package:drift/native.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ironprep/core/database/app_database.dart';
import 'package:ironprep/features/profile/data/profile_repository.dart';
import 'package:ironprep/features/profile/domain/user_profile.dart';
import 'package:ironprep/features/profile/state/profile_notifier.dart';
import 'package:provider/provider.dart';

const sampleProfile = UserProfile(
  dailyKcal: 2800,
  dailyProtein: 150,
  tuppersPerDay: 2,
  tupperSharePct: 70,
);

/// A notifier on an empty in-memory database, or with [saved] in it.
Future<ProfileNotifier> loadedNotifier({UserProfile? saved}) async {
  final db = AppDatabase(NativeDatabase.memory());
  addTearDown(db.close);
  final notifier = ProfileNotifier(ProfileRepository(db));
  if (saved != null) await notifier.save(saved);
  await notifier.load();
  return notifier;
}

Widget withProfile(ProfileNotifier notifier, Widget app) =>
    ChangeNotifierProvider.value(value: notifier, child: app);
