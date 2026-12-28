import 'package:flutter/material.dart';

import '../../../core/navigation/navigation_strings.dart';
import '../../../core/navigation/settings_button.dart';

/// First tab. The workout module replaces the body with the routines.
class WorkoutScreen extends StatelessWidget {
  const WorkoutScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(NavigationStrings.workout),
        actions: const [SettingsButton()],
      ),
      body: const Center(child: Text(NavigationStrings.comingSoon)),
    );
  }
}
