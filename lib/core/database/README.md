# Database (Drift / SQLite)

Owner: **Javier**. `app_database.dart` is a shared file: keep changes small and
tell the group before opening the PR.

## How to add a table to your module

1. Create the table in your module's `data/` folder, for example
   `lib/features/workout/data/workout_tables.dart`:

   ```dart
   import 'package:drift/drift.dart';

   class Exercises extends Table {
     IntColumn get id => integer().autoIncrement()();
     TextColumn get name => text()();
     TextColumn get muscleGroup => text()();
   }
   ```

2. In `app_database.dart`, import the file and add the class to the list:

   ```dart
   @DriftDatabase(tables: [Exercises])
   ```

3. Regenerate the code:

   ```bash
   dart run build_runner build --delete-conflicting-outputs
   ```

4. Access the table only through a repository in your `data/` folder
   (for example `WorkoutRepository`). Widgets never use Drift directly.

## Rules

- `*.g.dart` files are generated and are **not** committed. After pulling,
  run `build_runner` again.
- Each table has one owner (see section 10.1 of the project document).
- Until the closed test on Google Play we keep `schemaVersion = 1` and wipe the
  app data when a table changes. After that, every change bumps
  `schemaVersion` and adds a migration step.
- In tests, open the database in memory:

  ```dart
  import 'package:drift/native.dart';

  final db = AppDatabase(NativeDatabase.memory());
  ```
