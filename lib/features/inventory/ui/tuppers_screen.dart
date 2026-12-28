import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/navigation/navigation_strings.dart';
import '../../../core/navigation/settings_button.dart';
import '../../../core/theme/app_sizes.dart';
import '../../../core/widgets/error_dialog.dart';
import '../domain/tupper.dart';
import '../state/inventory_notifier.dart';
import 'inventory_strings.dart';
import 'tupper_card.dart';

/// Second tab: the tuppers in the fridge and in the freezer.
class TuppersScreen extends StatefulWidget {
  const TuppersScreen({super.key});

  @override
  State<TuppersScreen> createState() => _TuppersScreenState();
}

class _TuppersScreenState extends State<TuppersScreen> {
  late final AppLifecycleListener _lifecycle;

  @override
  void initState() {
    super.initState();
    // The app can stay open for days, so count the days again on return.
    _lifecycle = AppLifecycleListener(onResume: () => setState(() {}));
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    super.dispose();
  }

  /// Runs [change] and tells the user when it fails.
  Future<bool> _try(Future<void> change) async {
    try {
      await change;
      return true;
    } on Exception {
      if (mounted) {
        await showErrorDialog(
          context,
          title: InventoryStrings.changeFailed,
          message: InventoryStrings.changeFailedHelp,
        );
      }
      return false;
    }
  }

  Future<void> _remove(Tupper tupper) async {
    final inventory = context.read<InventoryNotifier>();
    if (!await _try(inventory.remove(tupper)) || !mounted) return;

    ScaffoldMessenger.of(context)
      ..clearSnackBars()
      ..showSnackBar(
        SnackBar(
          content: Text(InventoryStrings.removed(tupper)),
          persist: false,
          action: SnackBarAction(
            label: InventoryStrings.undo,
            onPressed: () => _try(inventory.restore(tupper)),
          ),
        ),
      );
  }

  List<Widget> _section(String title, List<TupperGroup> groups) {
    if (groups.isEmpty) return const [];
    final inventory = context.read<InventoryNotifier>();
    final today = DateTime.now();

    return [
      Text(title, style: Theme.of(context).textTheme.bodyLarge),
      for (final group in groups)
        TupperCard(
          group: group,
          today: today,
          onRemove: () => _remove(group.first),
          onFreeze: () => _try(inventory.freeze(group.first)),
          onMoveToFridge: () =>
              _try(inventory.moveToFridge(group.first, today: DateTime.now())),
        ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final inventory = context.watch<InventoryNotifier>();
    final cards = [
      ..._section(InventoryStrings.fridge, inventory.fridge),
      ..._section(InventoryStrings.freezer, inventory.freezer),
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text(NavigationStrings.tuppers),
        actions: const [SettingsButton()],
      ),
      body: cards.isEmpty
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(AppSizes.gap),
                // Empty until the database answers, so the text does not flash.
                child: Text(
                  inventory.isLoaded ? InventoryStrings.empty : '',
                  textAlign: TextAlign.center,
                ),
              ),
            )
          : ListView.separated(
              padding: const EdgeInsets.all(AppSizes.gap),
              itemCount: cards.length,
              itemBuilder: (_, index) => cards[index],
              separatorBuilder: (_, _) => const SizedBox(height: AppSizes.gap),
            ),
    );
  }
}
