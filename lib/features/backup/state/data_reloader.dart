/// Reads the data of every module again, after a backup replaces it.
class DataReloader {
  const DataReloader(this._loads);

  /// The `load` of each notifier.
  final List<Future<void> Function()> _loads;

  Future<void> reload() => Future.wait([for (final load in _loads) load()]);
}
