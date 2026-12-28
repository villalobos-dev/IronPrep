import 'package:flutter/material.dart';

import 'navigation_strings.dart';
import 'settings_screen.dart';

/// Opens the settings. Each main screen puts it in its `AppBar` actions.
class SettingsButton extends StatelessWidget {
  const SettingsButton({super.key});

  @override
  Widget build(BuildContext context) {
    return IconButton(
      icon: const Icon(Icons.settings),
      tooltip: NavigationStrings.settings,
      onPressed: () => Navigator.of(
        context,
      ).push(MaterialPageRoute<void>(builder: (_) => const SettingsScreen())),
    );
  }
}
