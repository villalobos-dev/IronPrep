import 'package:flutter/material.dart';

import '../theme/app_sizes.dart';

/// Groups related content on a raised surface.
///
/// Pass [onTap] to make the whole card a button, and [accent] to mark a state
/// with a coloured edge, for example `AppColors.frozen` for a frozen tupper.
/// Colour alone is not enough for every user: also show the state as text.
class AppCard extends StatelessWidget {
  const AppCard({required this.child, this.onTap, this.accent, super.key});

  final Widget child;
  final VoidCallback? onTap;
  final Color? accent;

  @override
  Widget build(BuildContext context) {
    Widget content = Padding(
      padding: const EdgeInsets.all(AppSizes.gap),
      child: child,
    );

    if (accent case final color?) {
      content = DecoratedBox(
        decoration: BoxDecoration(
          border: Border(left: BorderSide(color: color, width: 6)),
        ),
        child: content,
      );
    }

    return Card(
      child: onTap == null ? content : InkWell(onTap: onTap, child: content),
    );
  }
}
