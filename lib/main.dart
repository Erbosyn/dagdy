import 'package:flutter/material.dart';
import 'app/app.dart';
import 'core/storage/hive_init.dart';
import 'core/storage/hive_boxes.dart';

import 'features/money/services/tx_store.dart';
import 'features/money/services/category_store.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await HiveInit.init();

  // ✅ Habit box
  await HiveBoxes.openHabitsBox();

  // ✅ Aqsha/Money box-тар
  await CategoryStore.init();
  await TxStore.init();

  runApp(HabitTickApp());
}