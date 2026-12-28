import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/widgets/error_dialog.dart';
import '../data/backup_files.dart';
import '../data/backup_repository.dart';
import '../domain/backup.dart';
import '../state/data_reloader.dart';
import 'backup_strings.dart';

/// Makes a backup and opens the share window of the phone.
Future<void> exportBackup(BuildContext context) async {
  final files = context.read<BackupFiles>();
  try {
    final backup = await context.read<BackupRepository>().create();
    await files.share(backup.fileName, backup.toJson());
  } on Exception {
    if (!context.mounted) return;
    await showErrorDialog(
      context,
      title: BackupStrings.exportFailed,
      message: BackupStrings.tryAgain,
    );
  }
}

/// Lets the user choose a backup, asks for a confirmation and restores it.
Future<void> importBackup(BuildContext context) async {
  final repository = context.read<BackupRepository>();
  final reloader = context.read<DataReloader>();
  try {
    final text = await context.read<BackupFiles>().pick();
    if (text == null) return;
    final backup = Backup.fromJson(text);
    if (!context.mounted || !await _confirm(context, backup)) return;

    await repository.restore(backup);
    await reloader.reload();
    if (!context.mounted) return;
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text(BackupStrings.imported)));
  } on Exception catch (error) {
    if (!context.mounted) return;
    await showErrorDialog(
      context,
      title: BackupStrings.importFailed,
      message: error is FormatException
          ? BackupStrings.wrongFile
          : BackupStrings.tryAgain,
    );
  }
}

Future<bool> _confirm(BuildContext context, Backup backup) async {
  final answer = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      title: const Text(BackupStrings.confirmTitle),
      content: Text(BackupStrings.confirm(backup)),
      scrollable: true,
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, false),
          child: const Text(BackupStrings.cancel),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(context, true),
          child: const Text(BackupStrings.replace),
        ),
      ],
    ),
  );
  return answer ?? false;
}
