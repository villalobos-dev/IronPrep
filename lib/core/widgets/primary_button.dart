import 'package:flutter/material.dart';

import '../theme/app_sizes.dart';

/// The main action of a screen: full width and tall enough for one hand.
///
/// Use at most one per screen. It is disabled when [onPressed] is null, and
/// while [isLoading] is true, so a double tap cannot save twice.
class PrimaryButton extends StatelessWidget {
  const PrimaryButton({
    required this.label,
    required this.onPressed,
    this.icon,
    this.isLoading = false,
    super.key,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final bool isLoading;

  @override
  Widget build(BuildContext context) {
    return FilledButton.icon(
      onPressed: isLoading ? null : onPressed,
      style: FilledButton.styleFrom(
        minimumSize: const Size.fromHeight(AppSizes.mainButtonHeight),
      ),
      icon: isLoading
          ? const SizedBox.square(
              dimension: 20,
              child: CircularProgressIndicator(strokeWidth: 2.5),
            )
          : icon == null
          ? null
          : Icon(icon),
      label: Text(label, textAlign: TextAlign.center),
    );
  }
}
