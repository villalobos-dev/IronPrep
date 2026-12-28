import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'core/database/app_database.dart';
import 'core/navigation/main_shell.dart';
import 'core/notifications/notification_service.dart';
import 'core/theme/app_theme.dart';
import 'features/backup/data/backup_files.dart';
import 'features/backup/data/backup_repository.dart';
import 'features/backup/state/data_reloader.dart';
import 'features/inventory/data/inventory_repository.dart';
import 'features/inventory/state/inventory_notifier.dart';
import 'features/inventory/state/tupper_reminders.dart';
import 'features/profile/data/profile_repository.dart';
import 'features/profile/state/profile_notifier.dart';
import 'features/profile/ui/profile_gate.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(
    const AppProviders(openDatabase: AppDatabase.new, child: IronPrepApp()),
  );
}

/// The database, the repositories and the notifiers of the whole app.
class AppProviders extends StatelessWidget {
  const AppProviders({
    required this.openDatabase,
    required this.child,
    this.createNotifications = NotificationService.new,
    this.backupFiles = const BackupFiles(),
    super.key,
  });

  /// The demos pass a database with sample data.
  final AppDatabase Function() openDatabase;
  final Widget child;

  /// The tests pass fakes, because they have no phone.
  final NotificationService Function() createNotifications;
  final BackupFiles backupFiles;

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        // One database for the whole app, closed when the app is disposed.
        Provider<AppDatabase>(
          create: (_) => openDatabase(),
          dispose: (_, db) => db.close(),
        ),
        Provider<NotificationService>(create: (_) => createNotifications()),
        ChangeNotifierProvider<ProfileNotifier>(
          create: (context) =>
              ProfileNotifier(ProfileRepository(context.read<AppDatabase>()))
                ..load(),
        ),
        ChangeNotifierProvider<InventoryNotifier>(
          create: (context) => InventoryNotifier(
            InventoryRepository(context.read<AppDatabase>()),
            TupperReminders(context.read<NotificationService>()),
          )..load(),
        ),
        // Each module adds its repositories and ChangeNotifiers here.
        Provider<BackupFiles>.value(value: backupFiles),
        Provider<BackupRepository>(
          create: (context) => BackupRepository(context.read<AppDatabase>()),
        ),
        Provider<DataReloader>(
          create: (context) => DataReloader([
            context.read<ProfileNotifier>().load,
            context.read<InventoryNotifier>().load,
            // Each module adds the `load` of its notifier here.
          ]),
        ),
      ],
      child: child,
    );
  }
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
