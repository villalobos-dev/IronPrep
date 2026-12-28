import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ironprep/core/database/app_database.dart';
import 'package:ironprep/features/profile/data/profile_repository.dart';
import 'package:ironprep/features/profile/domain/user_profile.dart';

void main() {
  late AppDatabase db;
  late ProfileRepository repository;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    repository = ProfileRepository(db);
  });
  tearDown(() => db.close());

  test('there is no profile before the first save', () async {
    expect(await repository.load(), isNull);
  });

  test('load returns every saved value', () async {
    await repository.save(
      const UserProfile(
        dailyKcal: 2800,
        dailyProtein: 152.5,
        tuppersPerDay: 2,
        tupperSharePct: 70,
      ),
    );

    final profile = await repository.load();
    expect(profile!.dailyKcal, 2800);
    expect(profile.dailyProtein, 152.5);
    expect(profile.tuppersPerDay, 2);
    expect(profile.tupperSharePct, 70);
  });

  test('a second save updates the row and keeps createdAt', () async {
    final createdAt = DateTime(2026, 1, 15);
    await db
        .into(db.userProfiles)
        .insert(
          UserProfileRow(
            id: 1,
            dailyKcal: 2800,
            dailyProtein: 150,
            tuppersPerDay: 2,
            tupperSharePct: 70,
            createdAt: createdAt,
          ),
        );

    await repository.save(
      const UserProfile(
        dailyKcal: 2200,
        dailyProtein: 120,
        tuppersPerDay: 3,
        tupperSharePct: 80,
      ),
    );

    final row = await db.select(db.userProfiles).getSingle();
    expect(row.dailyKcal, 2200);
    expect(row.tuppersPerDay, 3);
    expect(row.createdAt, createdAt);
  });
}
