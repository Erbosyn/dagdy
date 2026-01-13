class Habit {
  final String id;
  final String title;
  final List<DateTime> doneDays;

  Habit({
    required this.id,
    required this.title,
    List<DateTime>? days,
  }) : doneDays = (days ?? []);

  // ===== БҮГІН =====
  bool isDoneToday() {
    final t = DateTime.now();
    return doneDays.any((d) =>
        d.year == t.year && d.month == t.month && d.day == t.day);
  }

  void markToday() {
    if (!isDoneToday()) {
      doneDays.add(DateTime.now());
    }
  }

  void unmarkToday() {
    final t = DateTime.now();
    doneDays.removeWhere((d) =>
        d.year == t.year && d.month == t.month && d.day == t.day);
  }

  // ===== КЕШЕ =====
  bool isDoneYesterday() {
    final now = DateTime.now();
    final y = DateTime(now.year, now.month, now.day)
        .subtract(const Duration(days: 1));

    return doneDays.any((d) =>
        d.year == y.year && d.month == y.month && d.day == y.day);
  }

  // ===== STREAK (қатарынан күн) =====
  int currentStreak() {
    if (doneDays.isEmpty) return 0;

    final days = doneDays
        .map((d) => DateTime(d.year, d.month, d.day))
        .toSet()
        .toList()
      ..sort((a, b) => b.compareTo(a));

    int streak = 0;
    DateTime cursor = DateTime(
      DateTime.now().year,
      DateTime.now().month,
      DateTime.now().day,
    );

    for (final d in days) {
      if (d.year == cursor.year &&
          d.month == cursor.month &&
          d.day == cursor.day) {
        streak++;
        cursor = cursor.subtract(const Duration(days: 1));
      } else {
        break;
      }
    }

    return streak;
  }

  // ===== 100 КҮН ҮШІН (барлығы қанша күн орындалды) =====
  int totalDoneDays() {
    return doneDays
        .map((d) => DateTime(d.year, d.month, d.day))
        .toSet()
        .length;
  }

  // ===== HIVE ҮШІН =====
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'days': doneDays.map((d) => d.toIso8601String()).toList(),
    };
  }

  factory Habit.fromMap(Map<String, dynamic> map) {
    final daysRaw = (map['days'] as List?) ?? [];
    final days = daysRaw
        .map((x) => DateTime.tryParse(x.toString()))
        .where((d) => d != null)
        .cast<DateTime>()
        .toList();

    return Habit(
      id: (map['id'] ?? '').toString(),
      title: (map['title'] ?? '').toString(),
      days: days,
    );
  }
}