import 'package:drift/drift.dart';

/// Holds one row, because the app has one user.
///
/// The row class has its own name so that `UserProfile` stays the domain class.
@DataClassName('UserProfileRow')
class UserProfiles extends Table {
  IntColumn get id => integer().autoIncrement()();
  RealColumn get dailyKcal => real()();
  RealColumn get dailyProtein => real()();
  IntColumn get tuppersPerDay => integer()();

  /// From 0 to 100.
  RealColumn get tupperSharePct => real()();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
}
