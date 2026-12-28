import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../features/profile/state/profile_notifier.dart';
import '../../features/profile/ui/profile_screen.dart';
import '../../features/profile/ui/profile_strings.dart';
import '../theme/app_sizes.dart';
import '../widgets/app_card.dart';
import 'info_screen.dart';
import 'navigation_strings.dart';

/// Entry point to the profile, the backup, the credits and the legal notice.
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final profile = context.watch<ProfileNotifier>().profile;

    void open(Widget screen) => Navigator.of(
      context,
    ).push(MaterialPageRoute<void>(builder: (_) => screen));

    return Scaffold(
      appBar: AppBar(title: const Text(NavigationStrings.settings)),
      body: ListView(
        padding: const EdgeInsets.all(AppSizes.gap),
        children: [
          _SettingsItem(
            title: NavigationStrings.targets,
            hint: profile == null
                ? NavigationStrings.targetsHint
                : ProfileStrings.summary(profile),
            onTap: () =>
                open(ProfileScreen(onSaved: () => Navigator.pop(context))),
          ),
          // The backup module adds its screens with `onTap`.
          const _SettingsItem(title: NavigationStrings.exportBackup),
          const _SettingsItem(title: NavigationStrings.importBackup),
          _SettingsItem(
            title: NavigationStrings.credits,
            hint: NavigationStrings.creditsHint,
            onTap: () => open(
              const InfoScreen(
                title: NavigationStrings.credits,
                text: NavigationStrings.creditsText,
              ),
            ),
          ),
          _SettingsItem(
            title: NavigationStrings.legal,
            hint: NavigationStrings.legalHint,
            onTap: () => open(
              const InfoScreen(
                title: NavigationStrings.legal,
                text: NavigationStrings.legalText,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// One row of the settings. Without [onTap] it is muted and does nothing.
class _SettingsItem extends StatelessWidget {
  const _SettingsItem({
    required this.title,
    this.hint = NavigationStrings.notReady,
    this.onTap,
  });

  final String title;
  final String hint;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final muted = theme.colorScheme.onSurfaceVariant;

    return Padding(
      padding: const EdgeInsets.only(bottom: AppSizes.gap),
      child: AppCard(
        onTap: onTap,
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: theme.textTheme.titleLarge!.copyWith(
                      color: onTap == null ? muted : null,
                    ),
                  ),
                  Text(
                    hint,
                    style: theme.textTheme.bodyMedium!.copyWith(color: muted),
                  ),
                ],
              ),
            ),
            if (onTap != null) Icon(Icons.chevron_right, color: muted),
          ],
        ),
      ),
    );
  }
}
