/// Local calendar day of "today", at midnight.
///
/// The habit screen, its day strip and its rows all compare days, so they must
/// use the same value: otherwise a tick lands on the wrong day around midnight,
/// or whenever the widget tree happens to be rebuilt.
DateTime todayAtMidnight() {
  final DateTime now = DateTime.now();
  return DateTime(now.year, now.month, now.day);
}
