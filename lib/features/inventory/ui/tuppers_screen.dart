import 'package:flutter/material.dart';

import '../../../core/navigation/navigation_strings.dart';
import '../../../core/navigation/settings_button.dart';

/// Second tab. The inventory module replaces the body with the tupper list.
class TuppersScreen extends StatelessWidget {
  const TuppersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(NavigationStrings.tuppers),
        actions: const [SettingsButton()],
      ),
      body: const Center(child: Text(NavigationStrings.comingSoon)),
    );
  }
}
