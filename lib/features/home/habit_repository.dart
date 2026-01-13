import '../../core/storage/hive_boxes.dart';
import 'habit.dart';

class HabitRepository {
  static const String keyHabits = 'habits_list';

  Future<List<Habit>> loadHabits() async {
    final box = HiveBoxes.getHabitsBox();

    final raw = box.get(keyHabits);
    if (raw == null) return [];

    final list = (raw as List).cast<Map>();

    return list.map((m) {
      final id = (m['id'] ?? '').toString();
      final title = (m['title'] ?? '').toString();

      final daysRaw = (m['days'] as List?) ?? [];
      final days = daysRaw
          .map((x) => DateTime.tryParse(x.toString()))
          .where((d) => d != null)
          .cast<DateTime>()
          .toList();

      return Habit(id: id, title: title, days: days);
    }).toList();
  }

  Future<void> saveHabits(List<Habit> habits) async {
    final box = HiveBoxes.getHabitsBox();

    final list = habits.map((h) {
      return {
        'id': h.id,
        'title': h.title,
        'days': h.doneDays.map((d) => d.toIso8601String()).toList(),
      };
    }).toList();

    await box.put(keyHabits, list);
  }
}