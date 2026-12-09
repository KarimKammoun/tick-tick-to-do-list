/// Which weekdays a habit is due on, stored as a bit set in
/// `habits.weekdays`.
///
/// Bit 0 is Monday and bit 6 is Sunday, the order the week strip of Annexe B.4
/// uses. A habit due every day is [all].
abstract final class HabitSchedule {
  /// Every day: `0b1111111`.
  static const int all = 0x7F;

  /// Weekdays only, Monday to Friday.
  static const int weekdays = 0x1F;

  /// Saturday and Sunday.
  static const int weekend = 0x60;

  /// True when the habit is due on [weekday] (1 = Monday … 7 = Sunday, the
  /// `DateTime.weekday` convention).
  static bool isDue(int mask, int weekday) {
    return mask & (1 << (weekday - 1)) != 0;
  }

  /// Adds or removes a weekday, keeping the other bits.
  static int toggle(int mask, int weekday) {
    return mask ^ (1 << (weekday - 1));
  }
}
