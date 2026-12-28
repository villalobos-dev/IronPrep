import 'package:flutter/material.dart';

import 'widget_strings.dart';

/// Shows a problem the user must read before going on.
///
/// [title] says what went wrong and [message] says how to fix it. The returned
/// future completes when the user closes the dialog.
Future<void> showErrorDialog(
  BuildContext context, {
  required String title,
  required String message,
}) {
  return showDialog<void>(
    context: context,
    builder: (context) => AlertDialog(
      icon: const Icon(Icons.error_outline, size: 32),
      iconColor: Theme.of(context).colorScheme.error,
      title: Text(title),
      content: Text(message),
      scrollable: true,
      actions: [
        FilledButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text(WidgetStrings.close),
        ),
      ],
    ),
  );
}
