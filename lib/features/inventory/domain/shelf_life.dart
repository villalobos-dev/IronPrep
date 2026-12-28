/// Days that cooked food stays good in the fridge.
const fridgeDays = 3;

/// Days to eat a tupper after it leaves the freezer. Only one, because the
/// food can already be some days old when the user freezes it.
const thawedDays = 1;

/// The last day to eat food that goes in the fridge on [start].
DateTime eatByDate(DateTime start, int days) =>
    DateTime(start.year, start.month, start.day + days);

/// Calendar days from [from] to [to]. The time of day does not count.
int daysBetween(DateTime from, DateTime to) {
  // UTC days always have 24 hours. Local days do not, when the clocks change.
  DateTime day(DateTime date) => DateTime.utc(date.year, date.month, date.day);
  return day(to).difference(day(from)).inDays;
}
