import '../home/habit.dart';

class StatsUtils {
  static DateTime _dateOnly(DateTime d) => DateTime(d.year, d.month, d.day);

  // Соңғы 7 күн: бүгін + 6 күн артқа
  static double weeklyProgress(List<Habit> habits) {
    if (habits.isEmpty) return 0;

    final now = DateTime.now();
    final start = _dateOnly(now).subtract(const Duration(days: 6));
    final end = _dateOnly(now); // today inclusive

    int totalPossible = habits.length * 7;
    int done = 0;

    for (final h in habits) {
      final days = h.doneDays.map(_dateOnly).toSet();
      for (int i = 0; i < 7; i++) {
        final d = start.add(Duration(days: i));
        if (d.isBefore(start) || d.isAfter(end)) continue;
        if (days.contains(d)) done++;
      }
    }

    return done / totalPossible;
  }

  // Осы ай: ай басынан бүгінге дейін
  static double monthlyProgress(List<Habit> habits) {
    if (habits.isEmpty) return 0;

    final now = DateTime.now();
    final start = DateTime(now.year, now.month, 1);
    final today = _dateOnly(now);
    final daysInRange = today.difference(_dateOnly(start)).inDays + 1;

    int totalPossible = habits.length * daysInRange;
    int done = 0;

    for (final h in habits) {
      final days = h.doneDays.map(_dateOnly).toSet();
      for (int i = 0; i < daysInRange; i++) {
        final d = _dateOnly(start).add(Duration(days: i));
        if (days.contains(d)) done++;
      }
    }

    return totalPossible == 0 ? 0 : done / totalPossible;
  }

  // Әр habit бойынша соңғы 7 күнде қанша рет орындалды (0..7)
  static int habitWeeklyCount(Habit h) {
    final now = DateTime.now();
    final start = _dateOnly(now).subtract(const Duration(days: 6));
    final days = h.doneDays.map(_dateOnly).toSet();
    int c = 0;
    for (int i = 0; i < 7; i++) {
      final d = start.add(Duration(days: i));
      if (days.contains(d)) c++;
    }
    return c;
  }

  // Әр habit бойынша осы айда қанша рет орындалды
  static int habitMonthlyCount(Habit h) {
    final now = DateTime.now();
    final start = DateTime(now.year, now.month, 1);
    final today = _dateOnly(now);
    final daysInRange = today.difference(_dateOnly(start)).inDays + 1;

    final days = h.doneDays.map(_dateOnly).toSet();
    int c = 0;
    for (int i = 0; i < daysInRange; i++) {
      final d = _dateOnly(start).add(Duration(days: i));
      if (days.contains(d)) c++;
    }
    return c;
  }
}