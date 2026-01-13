import 'package:flutter/material.dart';
import 'habit.dart';
import 'habit_tile.dart';
import 'habit_add_sheet.dart';
import 'habit_repository.dart';
import '../../core/lang/strings.dart';
import '../../core/lang/app_lang.dart';
import 'habit_edit_sheet.dart';
import '../../core/date/date_service.dart';


class BugynTab extends StatefulWidget {
  BugynTab({super.key});

  @override
  State<BugynTab> createState() => _BugynTabState();
}

class _BugynTabState extends State<BugynTab> {
  final repo = HabitRepository();

  List<Habit> habits = [];
  bool loading = true;
  void deleteHabit(Habit h) {
  setState(() {
    habits.removeWhere((x) => x.id == h.id);
  });
  save();
}

  // ✅ Кеше/Бүгін режимі
  bool showYesterday = false;

  @override
  void initState() {
    super.initState();

    // ✅ Күн ауысты ма? (қазір тек белгі ретінде)
    DateService.isNewDay();

    loadFromHive();
  }

  Future<void> loadFromHive() async {
    final loaded = await repo.loadHabits();

    setState(() {
      if (loaded.isNotEmpty) {
        habits = loaded;
      } else {
        habits = [
          Habit(id: '1', title: 'Намаз'),
          Habit(id: '2', title: 'Тренировка'),
          Habit(id: '3', title: 'Кітап оқу'),
          Habit(id: '4', title: 'Ағылшын оқу'),
        ];
      }
      loading = false;
    });

    await repo.saveHabits(habits);
  }

  Future<void> save() async {
    await repo.saveHabits(habits);
  }

  void addHabit(String title) {
    setState(() {
      habits.add(
        Habit(
          id: DateTime.now().millisecondsSinceEpoch.toString(),
          title: title,
        ),
      );
    });
    save();
  }

  // ✅ Кеше/Бүгін бойынша процент
  double progress() {
    if (habits.isEmpty) return 0;

    int doneCount = 0;
    for (final h in habits) {
      final ok = showYesterday ? h.isDoneYesterday() : h.isDoneToday();
      if (ok) doneCount++;
    }

    return doneCount / habits.length;
  }

  // ✅ Тек Бүгінде ғана чек қою
  void toggleHabit(Habit h) {
    if (showYesterday) return;

    setState(() {
      if (h.isDoneToday()) {
        h.unmarkToday();
      } else {
        h.markToday();
      }
    });
    save();
  }

  // ✅ Редакт (final title болғандықтан ауыстырамыз)
  void editHabit(Habit h) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) {
        return HabitEditSheet(
          habit: h,
          onSave: (newTitle) {
            setState(() {
              final idx = habits.indexWhere((x) => x.id == h.id);
              if (idx != -1) {
                habits[idx] = Habit(
                  id: habits[idx].id,
                  title: newTitle,
                  days: habits[idx].doneDays,
                );
              }
            });
            save();
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    if (loading) {
      return Center(child: CircularProgressIndicator());
    }

    final p = progress();
    final percent = (p * 100).round();

    return Column(
      children: [
        // ✅ Бүгін / Кеше переключатель
        Padding(
          padding: EdgeInsets.fromLTRB(16, 12, 16, 0),
          child: Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () => setState(() => showYesterday = false),
                  child: Text(S.lang == AppLang.kz ? 'Бүгін' : 'Сегодня'),
                ),
              ),
              SizedBox(width: 10),
              Expanded(
                child: OutlinedButton(
                  onPressed: () => setState(() => showYesterday = true),
                  child: Text(S.lang == AppLang.kz ? 'Кеше' : 'Вчера'),
                ),
              ),
            ],
          ),
        ),
// ✅ Прогресс карточкасы
        Container(
          margin: EdgeInsets.fromLTRB(16, 12, 16, 8),
          padding: EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: Colors.black12),
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      S.todayProgress,
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.black54,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    SizedBox(height: 6),
                    Text(
                      '$percent%',
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    SizedBox(height: 10),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(999),
                      child: LinearProgressIndicator(
                        value: p,
                        minHeight: 8,
                        backgroundColor: Colors.black12,
                      ),
                    ),
                    if (showYesterday)
                      Padding(
                        padding: EdgeInsets.only(top: 8),
                        child: Text(
                          S.lang == AppLang.kz
                              ? 'Кеше режимі: тек қарау'
                              : 'Режим вчера: только просмотр',
                          style: TextStyle(fontSize: 12, color: Colors.black54),
                        ),
                      ),
                  ],
                ),
              ),
              SizedBox(width: 12),
              Column(
                children: [
                  CircleAvatar(
                    radius: 26,
                    backgroundColor: Colors.black12,
                    child: Text(
                      '$percent',
                      style: TextStyle(fontWeight: FontWeight.w800),
                    ),
                  ),
                  SizedBox(height: 10),
                  SizedBox(
                    width: 52,
                    height: 36,
                    child: ElevatedButton(
                      onPressed: () {
                        showModalBottomSheet(
                          context: context,
                          isScrollControlled: true,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.vertical(
                              top: Radius.circular(20),
                            ),
                          ),
                          builder: (_) {
                            return HabitAddSheet(onAdd: addHabit);
                          },
                        );
                      },
                      child: Text('+'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),

        // ✅ Тізім
        Expanded(
          child: ListView.builder(
            itemCount: habits.length,
            itemBuilder: (context, i) {
              final h = habits[i];

              return Dismissible(
  key: ValueKey(h.id),
  direction: DismissDirection.endToStart, // 👈 солға ғана
  background: Container(
    alignment: Alignment.centerRight,
    padding: const EdgeInsets.only(right: 20),
    color: Colors.red,
    child: const Icon(
      Icons.delete,
      color: Colors.white,
      size: 28,
    ),
  ),
  confirmDismiss: (_) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text(S.delete),
          content: Text(S.deleteQuestion),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: Text(S.no),
            ),
            ElevatedButton(
              onPressed: () => Navigator.pop(context, true),
              child: Text(S.yes),
            ),
          ],
        );
      },
    );
    return ok == true;
  },
  onDismissed: (_) {
    deleteHabit(h);
  },
  child: GestureDetector(
    onLongPress: () {
      showModalBottomSheet(
        context: context,
        isScrollControlled: true,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        builder: (_) {
          return HabitEditSheet(
            habit: h,
            onSave: (newTitle) {
              setState(() {
                final idx = habits.indexWhere((x) => x.id == h.id);
                if (idx != -1) {
                  habits[idx] = Habit(
                    id: habits[idx].id,
                    title: newTitle,
                    days: habits[idx].doneDays,
                  );
                }
              });
              save();
            },
          );
        },
      );
    },
    child: HabitTile(
      habit: h,
      onToggle: () => toggleHabit(h),
    ),
  ),
);
            },
          ),
        ),
      ],
    );
  }
}
