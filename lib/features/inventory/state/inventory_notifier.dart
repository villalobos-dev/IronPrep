import 'package:flutter/foundation.dart';

import '../data/inventory_repository.dart';
import '../domain/shelf_life.dart';
import '../domain/tupper.dart';

/// Gives the tuppers of the user to every module.
class InventoryNotifier extends ChangeNotifier {
  InventoryNotifier(this._repository);

  final InventoryRepository _repository;

  List<TupperGroup> _fridge = const [];
  List<TupperGroup> _freezer = const [];
  bool _isLoaded = false;

  /// False until [load] ends. Until then the empty lists mean nothing.
  bool get isLoaded => _isLoaded;

  /// The tuppers to eat first come first.
  List<TupperGroup> get fridge => _fridge;

  /// The oldest tuppers come first.
  List<TupperGroup> get freezer => _freezer;

  Future<void> load() async {
    final groups = groupTuppers(await _repository.loadTuppers());
    _fridge = [
      for (final group in groups)
        if (group.first.eatBy != null) group,
    ];
    _freezer = [
      for (final group in groups)
        if (group.first.eatBy == null) group,
    ];
    _isLoaded = true;
    notifyListeners();
  }

  /// The cooking flow calls this to put a new batch in the fridge.
  Future<void> saveBatch({
    required String recipeName,
    required int tuppers,
    required DateTime cookedAt,
  }) => _change(
    _repository.saveBatch(
      recipeName: recipeName,
      tuppers: tuppers,
      cookedAt: cookedAt,
    ),
  );

  Future<void> freeze(Tupper tupper) =>
      _change(_repository.setEatBy(tupper, null));

  Future<void> moveToFridge(Tupper tupper, {required DateTime today}) =>
      _change(_repository.setEatBy(tupper, eatByDate(today, thawedDays)));

  /// Deletes an eaten or old tupper. [restore] puts it back.
  Future<void> remove(Tupper tupper) => _change(_repository.delete(tupper));

  Future<void> restore(Tupper tupper) => _change(_repository.restore(tupper));

  Future<void> _change(Future<void> write) async {
    await write;
    await load();
  }
}
