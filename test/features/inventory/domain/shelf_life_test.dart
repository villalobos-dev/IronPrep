import 'package:flutter_test/flutter_test.dart';
import 'package:ironprep/features/inventory/domain/shelf_life.dart';

void main() {
  test('the eat-by date ignores the time and crosses the month', () {
    expect(
      eatByDate(DateTime(2027, 1, 30, 21, 15), fridgeDays),
      DateTime(2027, 2, 2),
    );
  });

  test('daysBetween counts calendar days', () {
    final night = DateTime(2027, 1, 10, 23, 50);

    expect(daysBetween(night, DateTime(2027, 1, 10, 0, 5)), 0);
    expect(daysBetween(night, DateTime(2027, 1, 11, 0, 5)), 1);
    expect(daysBetween(night, DateTime(2027, 1, 8)), -2);
  });

  test('daysBetween is right when the clocks change', () {
    // Europe changes the clocks on 28 March 2027.
    expect(daysBetween(DateTime(2027, 3, 27), DateTime(2027, 3, 29)), 2);
  });
}
