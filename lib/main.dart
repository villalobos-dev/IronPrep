import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'core/database/app_database.dart';
import 'core/navigation/main_shell.dart';
import 'core/theme/app_theme.dart';
import 'features/inventory/data/inventory_repository.dart';
import 'features/inventory/state/inventory_notifier.dart';
import 'features/profile/data/profile_repository.dart';
import 'features/profile/state/profile_notifier.dart';
import 'features/profile/ui/profile_gate.dart';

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
        ChangeNotifierProvider<ProfileNotifier>(
          create: (context) =>
              ProfileNotifier(ProfileRepository(context.read<AppDatabase>()))
                ..load(),
        ),
        ChangeNotifierProvider<InventoryNotifier>(
          create: (context) => InventoryNotifier(
            InventoryRepository(context.read<AppDatabase>()),
          )..load(),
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
    return MaterialApp(
      title: 'IronPrep',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.dark,
      home: const ProfileGate(child: MainShell()),
    );
  }
}
