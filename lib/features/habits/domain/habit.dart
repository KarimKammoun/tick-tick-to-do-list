import '../../../core/database/app_database.dart';
import 'habit_schedule.dart';

/// Domain model of a habit (spec 5.10).
class Habit {
  const Habit({
    required this.id,
    required this.name,
    required this.color,
    this.icon = 'check',
    this.dailyGoal = 1,
    this.weekdays = HabitSchedule.all,
    this.isArchived = false,
    this.sortOrder = 0,
    this.updatedAt,
    this.deletedAt,
  });

  factory Habit.fromRow(HabitRow row) {
    return Habit(
      id: row.id,
      name: row.name,
      icon: row.icon,
      color: row.color,
      dailyGoal: row.dailyGoal,
      weekdays: row.weekdays,
      isArchived: row.isArchived,
      sortOrder: row.sortOrder,
      updatedAt: row.updatedAt,
      deletedAt: row.deletedAt,
    );
  }

  final String id;
  final String name;
  final String icon;
  final int color;
  final int dailyGoal;
  final int weekdays;
  final bool isArchived;
  final int sortOrder;
  final DateTime? updatedAt;
  final DateTime? deletedAt;

  bool get isDeleted => deletedAt != null;

  /// True when the habit is due on [day] (a local calendar day).
  bool isDueOn(DateTime day) => HabitSchedule.isDue(weekdays, day.weekday);

  Habit copyWith({
    String? name,
    String? icon,
    int? color,
    int? dailyGoal,
    int? weekdays,
    bool? isArchived,
    int? sortOrder,
  }) {
    return Habit(
      id: id,
      name: name ?? this.name,
      icon: icon ?? this.icon,
      color: color ?? this.color,
      dailyGoal: dailyGoal ?? this.dailyGoal,
      weekdays: weekdays ?? this.weekdays,
      isArchived: isArchived ?? this.isArchived,
      sortOrder: sortOrder ?? this.sortOrder,
      updatedAt: updatedAt,
      deletedAt: deletedAt,
    );
  }
}

/// `yyyy-MM-dd` of a local calendar day, the format `habit_logs.day` uses.
String habitDayKey(DateTime day) {
  final String month = day.month.toString().padLeft(2, '0');
  final String value = day.day.toString().padLeft(2, '0');
  return '${day.year}-$month-$value';
}
