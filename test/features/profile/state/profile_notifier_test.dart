import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ironprep/core/database/app_database.dart';
import 'package:ironprep/features/profile/data/profile_repository.dart';
import 'package:ironprep/features/profile/domain/user_profile.dart';
import 'package:ironprep/features/profile/state/profile_notifier.dart';

void main() {
  const profile = UserProfile(
    dailyKcal: 2800,
    dailyProtein: 150,
    tuppersPerDay: 2,
    tupperSharePct: 70,
  );

  late AppDatabase db;
  late ProfileRepository repository;
  late ProfileNotifier notifier;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    repository = ProfileRepository(db);
    notifier = ProfileNotifier(repository);
  });
  tearDown(() => db.close());

  test('without a saved profile there are no targets', () async {
    expect(notifier.isLoaded, isFalse);

    await notifier.load();

    expect(notifier.isLoaded, isTrue);
    expect(notifier.profile, isNull);
    expect(notifier.tupperTargets, isNull);
  });

  test('load gives the saved profile and its targets', () async {
    await repository.save(profile);

    await notifier.load();

    expect(notifier.profile!.dailyKcal, 2800);
    expect(notifier.tupperTargets!.kcal, closeTo(980, 0.001));
    expect(notifier.tupperTargets!.protein, closeTo(52.5, 0.001));
  });

  test('save stores the profile and tells the listeners', () async {
    var calls = 0;
    notifier.addListener(() => calls++);

    await notifier.save(profile);

    expect(calls, 1);
    expect(notifier.tupperTargets!.kcal, closeTo(980, 0.001));
    expect((await repository.load())!.dailyKcal, 2800);
  });
}
