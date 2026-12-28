import 'package:flutter/material.dart';

import '../../../core/navigation/navigation_strings.dart';
import '../../../core/navigation/settings_button.dart';

/// Third tab. The progress module replaces the body with the charts.
class ProgressScreen extends StatelessWidget {
  const ProgressScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(NavigationStrings.progress),
        actions: const [SettingsButton()],
      ),
      body: const Center(child: Text(NavigationStrings.comingSoon)),
    );
  }
}
