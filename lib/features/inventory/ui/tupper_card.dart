import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_sizes.dart';
import '../../../core/widgets/app_card.dart';
import '../domain/shelf_life.dart';
import '../domain/tupper.dart';
import 'inventory_strings.dart';

/// Shows equal tuppers and the actions for one of them.
class TupperCard extends StatelessWidget {
  const TupperCard({
    required this.group,
    required this.today,
    required this.onRemove,
    required this.onFreeze,
    required this.onMoveToFridge,
    super.key,
  });

  final TupperGroup group;
  final DateTime today;
  final VoidCallback onRemove;
  final VoidCallback onFreeze;
  final VoidCallback onMoveToFridge;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final eatBy = group.first.eatBy;
    final daysLeft = eatBy == null ? null : daysBetween(today, eatBy);

    return AppCard(
      accent: switch (daysLeft) {
        null => AppColors.frozen,
        < 0 => theme.colorScheme.error,
        0 => AppColors.expiring,
        _ => AppColors.fresh,
      },
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            InventoryStrings.title(group),
            style: theme.textTheme.titleLarge,
          ),
          Text(
            InventoryStrings.status(group.first, today),
            style: theme.textTheme.bodyMedium!.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: AppSizes.gapSmall),
          Row(
            spacing: AppSizes.gapSmall,
            children: switch (daysLeft) {
              null => [
                _action(InventoryStrings.eaten, onRemove),
                _action(InventoryStrings.moveToFridge, onMoveToFridge),
              ],
              < 0 => [_action(InventoryStrings.throwAway, onRemove)],
              _ => [
                _action(InventoryStrings.eaten, onRemove),
                _action(InventoryStrings.freeze, onFreeze),
              ],
            },
          ),
        ],
      ),
    );
  }

  Widget _action(String label, VoidCallback onPressed) => Expanded(
    child: OutlinedButton(onPressed: onPressed, child: Text(label)),
  );
}
