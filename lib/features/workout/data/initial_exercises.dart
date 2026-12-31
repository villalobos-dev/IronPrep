import 'dart:convert';

import 'package:flutter/services.dart';

import '../../../core/database/app_database.dart';
import 'workout_tables.dart';

/// The exercises of a new database. The user can add more.
Future<List<ExercisesCompanion>> loadInitialExercises() async {
  // `loadString` starts an isolate for a big file, and widget tests cannot
  // wait for it.
  final bytes = await rootBundle.load('assets/data/exercises.json');
  final file =
      jsonDecode(utf8.decode(Uint8List.sublistView(bytes)))
          as Map<String, Object?>;
  const texts = TextListConverter();
  const muscles = MuscleListConverter();
  return [
    for (final item
        in (file['exercises']! as List<Object?>).cast<Map<String, Object?>>())
      ExercisesCompanion.insert(
        name: item['name']! as String,
        aliases: texts.fromJson(item['aliases']),
        primaryMuscles: muscles.fromJson(item['primaryMuscles']),
        secondaryMuscles: muscles.fromJson(item['secondaryMuscles']),
        equipment: texts.fromJson(item['equipment']),
      ),
  ];
}
