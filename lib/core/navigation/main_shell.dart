import 'package:flutter/material.dart';

import '../../features/inventory/ui/tuppers_screen.dart';
import '../../features/progress/ui/progress_screen.dart';
import '../../features/workout/ui/workout_screen.dart';
import 'navigation_strings.dart';

/// The three main screens and the bottom bar that changes between them.
///
/// Open other screens with `Navigator.push`. They cover the bottom bar and get
/// a back button.
class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _index = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // Keeps every tab alive, so a tab change does not lose typed data.
      body: IndexedStack(
        index: _index,
        children: const [WorkoutScreen(), TuppersScreen(), ProgressScreen()],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (index) => setState(() => _index = index),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.fitness_center),
            label: NavigationStrings.workout,
          ),
          NavigationDestination(
            icon: Icon(Icons.lunch_dining),
            label: NavigationStrings.tuppers,
          ),
          NavigationDestination(
            icon: Icon(Icons.show_chart),
            label: NavigationStrings.progress,
          ),
        ],
      ),
    );
  }
}
