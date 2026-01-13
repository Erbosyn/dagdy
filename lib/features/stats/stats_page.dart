import 'package:flutter/material.dart';
import '../../core/storage/hive_boxes.dart';
import '../../core/lang/strings.dart';
import '../../core/lang/app_lang.dart';
import '../home/habit.dart';

class StatsPage extends StatefulWidget {
  StatsPage({super.key});

  @override
  State<StatsPage> createState() => _StatsPageState();
}

class _StatsPageState extends State<StatsPage> {
  List<Habit> habits = [];
  bool loading = true;

  static const int goalDays = 100;

  @override
  void initState() {
    super.initState();
    loadHabits();
  }

  Future<void> loadHabits() async {
    final box = HiveBoxes.getHabitsBox();
    final raw = box.get('habits_list');

    List<Habit> loaded = [];
    if (raw != null) {
      final list = (raw as List).cast<Map>();
      loaded = list.map((m) {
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

    setState(() {
      habits = loaded;
      loading = false;
    });
  }

  // ✅ Барлық habit бойынша жалпы 100 күн прогресі
  double overallChallengeProgress() {
    if (habits.isEmpty) return 0;

    final totalDone = habits.fold<int>(0, (sum, h) => sum + h.totalDoneDays());
    final totalPossible = habits.length * goalDays;

    if (totalPossible == 0) return 0;
    return (totalDone / totalPossible).clamp(0.0, 1.0);
  }

  @override
  Widget build(BuildContext context) {
    if (loading) {
      return Center(child: CircularProgressIndicator());
    }

    final overall = overallChallengeProgress();
    final overallPercent = (overall * 100).round();

    return RefreshIndicator(
      onRefresh: loadHabits,
      child: ListView(
        padding: EdgeInsets.all(16),
        children: [
          Text(
            S.stats,
            style: TextStyle(fontSize: 22, fontWeight: FontWeight.w900),
          ),
          SizedBox(height: 12),

          // ✅ 100 күндік челлендж (жалпы)
          _ChallengeCard(
            percent: overallPercent,
            text: S.lang == AppLang.kz
                ? '100 күндік челлендж (жалпы)'
                : 'Челлендж 100 дней (общий)',
            sub: S.lang == AppLang.kz
                ? 'Барлық әдеттер бойынша прогресс'
                : 'Прогресс по всем привычкам',
          ),

          SizedBox(height: 18),

          Text(
            S.lang == AppLang.kz
                ? 'Әдеттер (қатарынан күн + 100 күн)'
                : 'Привычки (серия + 100 дней)',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
          ),
          SizedBox(height: 10),

          if (habits.isEmpty)
            Padding(
              padding: EdgeInsets.only(top: 30),
              child: Center(
                child: Text(
                  S.lang == AppLang.kz ? 'Әзірше әдет жоқ' : 'Пока нет привычек',
                  style: TextStyle(color: Colors.black54),
                ),
              ),
            )
          else
            ...habits.map((h) {
              final streak = h.currentStreak();

              final total = h.totalDoneDays();
              final progress = (total / goalDays).clamp(0.0, 1.0);
              final completed = total >= goalDays;


              return Container(
                margin: EdgeInsets.only(bottom: 12),
                padding: EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: Colors.black12),
                ),
                child: Column(
crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // TITLE + STREAK
                    Row(
  children: [
    Expanded(
      child: Text(
        h.title,
        style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
      ),
    ),

    if (completed)
      Container(
        padding: EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        margin: EdgeInsets.only(right: 8),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(999),
          border: Border.all(color: Colors.black12),
        ),
        child: Text(
          S.lang == AppLang.kz ? '✅ Аяқталды' : '✅ Выполнено',
          style: TextStyle(fontSize: 12, fontWeight: FontWeight.w800),
        ),
      ),

    Text(
      S.lang == AppLang.kz ? '$streak күн' : '$streak дн',
      style: TextStyle(fontSize: 13, fontWeight: FontWeight.w800),
    ),
  ],
),
                    SizedBox(height: 10),

                    // ✅ 100 күн прогресс
                    Text(
  completed
      ? (S.lang == AppLang.kz ? 'Мақсат орындалды 🎉' : 'Цель выполнена 🎉')
      : (S.lang == AppLang.kz
          ? '100 күн: $total / $goalDays'
          : '100 дней: $total / $goalDays'),
  style: TextStyle(fontSize: 12, color: Colors.black54),
),
                    SizedBox(height: 6),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(999),
                      child: LinearProgressIndicator(
                        value: progress,
                        minHeight: 7,
                        backgroundColor: Colors.black12,
                      ),
                    ),
                  ],
                ),
              );
            }).toList(),

          SizedBox(height: 30),
          Text(
            S.lang == AppLang.kz
                ? 'Жаңарту үшін төмен тартыңыз'
                : 'Потяните вниз для обновления',
            style: TextStyle(color: Colors.black54),
          ),
        ],
      ),
    );
  }
}

class _ChallengeCard extends StatelessWidget {
  final int percent;
  final String text;
  final String sub;

  _ChallengeCard({
    required this.percent,
    required this.text,
    required this.sub,
  });

  @override
  Widget build(BuildContext context) {
    final p = (percent / 100).clamp(0.0, 1.0);

    return Container(
      padding: EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.black12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            text,
            style: TextStyle(fontSize: 14, fontWeight: FontWeight.w800),
          ),
          SizedBox(height: 4),
          Text(sub, style: TextStyle(fontSize: 12, color: Colors.black54)),
          SizedBox(height: 10),
          Text(
            '$percent%',
            style: TextStyle(fontSize: 24, fontWeight: FontWeight.w900),
          ),
          SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(999),
            child: LinearProgressIndicator(
              value: p,
              minHeight: 8,
              backgroundColor: Colors.black12,
            ),
          ),
        ],
      ),
    );
  }
}
