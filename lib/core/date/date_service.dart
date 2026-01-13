import 'package:hive_flutter/hive_flutter.dart';

class DateService {
  static const String _keyLastOpenDay = 'last_open_day';

  static String _todayKey() {
    final now = DateTime.now();
    return '${now.year}-${now.month}-${now.day}';
  }

  /// Бүгін бірінші рет ашылды ма? (яғни күн ауысты ма)
  static bool isNewDay() {
    final box = Hive.box('habits_box');
    final saved = box.get(_keyLastOpenDay);
    final today = _todayKey();

    if (saved == null) {
      box.put(_keyLastOpenDay, today);
      return true;
    }

    if (saved.toString() != today) {
      box.put(_keyLastOpenDay, today);
      return true;
    }

    return false;
  }
}