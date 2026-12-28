import '../domain/backup.dart';

/// Visible text of the backup.
abstract final class BackupStrings {
  static const exportHint = 'Send all your data as one file';
  static const importHint = 'Replace your data with a file';

  static const confirmTitle = 'Replace your data?';
  static const cancel = 'Cancel';
  static const replace = 'Replace';
  static const imported = 'Your data is back';

  static const exportFailed = 'The backup was not made';
  static const importFailed = 'Your data did not change';
  static const tryAgain = 'Try again. If it fails, restart the app.';
  static const wrongFile =
      'The file is not an IronPrep backup, or another version of the app '
      'made it.';

  static String confirm(Backup backup) {
    final date = backup.createdAt;
    return 'The backup is from ${date.day}/${date.month}/${date.year}. It '
        'replaces all the data in the app. You cannot undo this.';
  }
}
