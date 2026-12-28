import 'dart:convert';

import 'package:file_picker/file_picker.dart';
import 'package:share_plus/share_plus.dart';

/// Sends and opens files with the windows of the phone.
class BackupFiles {
  const BackupFiles();

  Future<void> share(String fileName, String text) => SharePlus.instance.share(
    ShareParams(
      files: [XFile.fromData(utf8.encode(text), mimeType: 'application/json')],
      fileNameOverrides: [fileName],
    ),
  );

  /// Returns the text of the file, or null when the user cancels.
  Future<String?> pick() async {
    // Any type, because some phones do not know JSON and would hide the file.
    final file = await FilePicker.pickFile();
    return file == null ? null : utf8.decode(await file.readAsBytes());
  }
}
