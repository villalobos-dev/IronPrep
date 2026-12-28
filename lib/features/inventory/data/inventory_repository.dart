import 'package:drift/drift.dart';

import '../../../core/database/app_database.dart';
import '../domain/shelf_life.dart';
import '../domain/tupper.dart';

/// Reads and writes the batches and their tuppers.
class InventoryRepository {
  const InventoryRepository(this._db);

  final AppDatabase _db;

  /// Every tupper: first the frozen ones, then the ones to eat first.
  Future<List<Tupper>> loadTuppers() async {
    final query =
        _db.select(_db.tuppers).join([
          innerJoin(_db.batches, _db.batches.id.equalsExp(_db.tuppers.batchId)),
        ])..orderBy([
          OrderingTerm.asc(_db.tuppers.eatBy),
          OrderingTerm.asc(_db.batches.cookedAt),
          OrderingTerm.asc(_db.tuppers.id),
        ]);

    return [
      for (final row in await query.get())
        _toTupper(row.readTable(_db.tuppers), row.readTable(_db.batches)),
    ];
  }

  /// Saves a cooked batch and puts all its tuppers in the fridge.
  Future<void> saveBatch({
    required String recipeName,
    required int tuppers,
    required DateTime cookedAt,
  }) async {
    if (tuppers < 1) {
      throw ArgumentError.value(tuppers, 'tuppers', 'Must be at least 1');
    }

    await _db.transaction(() async {
      final batchId = await _db
          .into(_db.batches)
          .insert(
            BatchesCompanion.insert(recipeName: recipeName, cookedAt: cookedAt),
          );
      final tupper = TuppersCompanion.insert(
        batchId: batchId,
        eatBy: Value(eatByDate(cookedAt, fridgeDays)),
      );
      await _db.batch(
        (batch) => batch.insertAll(_db.tuppers, List.filled(tuppers, tupper)),
      );
    });
  }

  /// Moves a tupper to the freezer with null, or to the fridge with a date.
  Future<void> setEatBy(Tupper tupper, DateTime? eatBy) async {
    await (_db.update(_db.tuppers)..where((t) => t.id.equals(tupper.id))).write(
      TuppersCompanion(eatBy: Value(eatBy)),
    );
  }

  Future<void> delete(Tupper tupper) async {
    await (_db.delete(_db.tuppers)..where((t) => t.id.equals(tupper.id))).go();
  }

  /// Puts back a tupper after [delete].
  Future<void> restore(Tupper tupper) async {
    await _db
        .into(_db.tuppers)
        .insert(
          TuppersCompanion.insert(
            id: Value(tupper.id),
            batchId: tupper.batchId,
            eatBy: Value(tupper.eatBy),
          ),
        );
  }

  Tupper _toTupper(TupperRow tupper, BatchRow batch) => Tupper(
    id: tupper.id,
    batchId: batch.id,
    recipeName: batch.recipeName,
    cookedAt: batch.cookedAt,
    eatBy: tupper.eatBy,
  );
}
