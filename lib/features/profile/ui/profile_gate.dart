import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../state/profile_notifier.dart';
import 'profile_screen.dart';

/// Shows the welcome until the user saves a profile, and then [child].
class ProfileGate extends StatelessWidget {
  const ProfileGate({required this.child, super.key});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final notifier = context.watch<ProfileNotifier>();

    // The database answers in a moment, so a spinner would only flash.
    if (!notifier.isLoaded) return const Scaffold();
    return notifier.profile == null ? const ProfileScreen() : child;
  }
}
