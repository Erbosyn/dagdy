import 'package:flutter/material.dart';
import 'habit.dart';

class HabitTile extends StatelessWidget {
  final Habit habit;
  final VoidCallback onToggle;

  HabitTile({
    super.key,
    required this.habit,
    required this.onToggle,
  });

  @override
  Widget build(BuildContext context) {
    final done = habit.isDoneToday();

    return Card(
      margin: EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      child: ListTile(
        dense: true, // ✅ биіктігін азайтады
        visualDensity: VisualDensity(vertical: -2), // ✅ одан да ықшам
        contentPadding: EdgeInsets.symmetric(horizontal: 14, vertical: 2),
        title: Text(
          habit.title,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            fontSize: 14, // ✅ кішірейді
            fontWeight: FontWeight.w700,
          ),
        ),
        trailing: InkWell(
          onTap: onToggle,
          borderRadius: BorderRadius.circular(999),
          child: Container(
            width: 34, // ✅ кішірейді
            height: 34,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: done ? Colors.green : Colors.transparent,
              border: Border.all(
                color: done ? Colors.green : Colors.black26,
                width: 2,
              ),
            ),
            child: Icon(
              Icons.check,
              size: 18, // ✅ кішірейді
              color: done ? Colors.white : Colors.black26,
            ),
          ),
        ),
      ),
    );
  }
}