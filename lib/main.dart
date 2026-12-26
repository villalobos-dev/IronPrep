import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'core/database/app_database.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(
    MultiProvider(
      providers: [
        // One database for the whole app, closed when the app is disposed.
        Provider<AppDatabase>(
          create: (_) => AppDatabase(),
          dispose: (_, db) => db.close(),
        ),
        // Each module adds its repositories and ChangeNotifiers here.
      ],
      child: const IronPrepApp(),
    ),
  );
}

class IronPrepApp extends StatelessWidget {
  const IronPrepApp({super.key});

  @override
  Widget build(BuildContext context) {
    // Gabriel replaces the theme and the home screen with core/theme and
    // core/navigation (task G4).
    return MaterialApp(
      title: 'IronPrep',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.deepOrange,
          brightness: Brightness.dark,
        ),
      ),
      home: const PlaceholderHome(),
    );
  }
}

/// Temporary screen until the bottom navigation exists.
class PlaceholderHome extends StatelessWidget {
  const PlaceholderHome({super.key});

  @override
  Widget build(BuildContext context) {
    return const Scaffold(body: Center(child: Text('IronPrep')));
  }
}
