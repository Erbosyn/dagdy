import 'package:hive_flutter/hive_flutter.dart';

class HiveBoxes {
  static const String habitsBox = 'habits_box';

  static Future<Box> openHabitsBox() async {
    if (!Hive.isBoxOpen(habitsBox)) {
      return await Hive.openBox(habitsBox);
    }
    return Hive.box(habitsBox);
  }

  static Box getHabitsBox() {
    return Hive.box(habitsBox);
  }
}