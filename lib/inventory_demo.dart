// The app with sample tuppers in memory. It does not touch your saved data.
// Run it with: flutter run -t lib/inventory_demo.dart
import 'package:drift/native.dart';
import 'package:flutter/widgets.dart';

import 'core/database/app_database.dart';
import 'features/inventory/data/inventory_repository.dart';
import 'features/profile/data/profile_repository.dart';
import 'features/profile/domain/user_profile.dart';
import 'main.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final db = AppDatabase(NativeDatabase.memory());
  await addSampleData(db);
  runApp(AppProviders(openDatabase: () => db, child: const IronPrepApp()));
}

/// Adds one batch for each state of a tupper.
Future<void> addSampleData(AppDatabase db) async {
  await ProfileRepository(db).save(
    const UserProfile(
      dailyKcal: 2800,
      dailyProtein: 150,
      tuppersPerDay: 2,
      tupperSharePct: 70,
    ),
  );

  final inventory = InventoryRepository(db);
  final now = DateTime.now();
  for (final (name, tuppers, daysAgo) in [
    ('Salmon with rice', 1, 5),
    ('Teriyaki chicken', 3, 3),
    ('Tuna pasta salad', 1, 1),
    ('Chickpea stew', 2, 12),
  ]) {
    await inventory.saveBatch(
      recipeName: name,
      tuppers: tuppers,
      cookedAt: DateTime(now.year, now.month, now.day - daysAgo, 12),
    );
  }
  for (final tupper in await inventory.loadTuppers()) {
    if (tupper.recipeName == 'Chickpea stew') {
      await inventory.setEatBy(tupper, null);
    }
  }
}
