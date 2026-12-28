import 'package:drift/drift.dart';

import '../../../core/database/app_database.dart';
import '../domain/user_profile.dart';

/// Reads and writes the only profile of the app.
class ProfileRepository {
  const ProfileRepository(this._db);

  final AppDatabase _db;

  static const _id = 1;

  /// Returns null until the user saves a profile for the first time.
  Future<UserProfile?> load() async {
    final query = _db.select(_db.userProfiles)
      ..where((table) => table.id.equals(_id));
    final row = await query.getSingleOrNull();
    if (row == null) return null;

    return UserProfile(
      dailyKcal: row.dailyKcal,
      dailyProtein: row.dailyProtein,
      tuppersPerDay: row.tuppersPerDay,
      tupperSharePct: row.tupperSharePct,
    );
  }

  /// Creates the profile or replaces its values. `createdAt` does not change.
  Future<void> save(UserProfile profile) async {
    await _db
        .into(_db.userProfiles)
        .insertOnConflictUpdate(
          UserProfilesCompanion.insert(
            id: const Value(_id),
            dailyKcal: profile.dailyKcal,
            dailyProtein: profile.dailyProtein,
            tuppersPerDay: profile.tuppersPerDay,
            tupperSharePct: profile.tupperSharePct,
          ),
        );
  }
}
