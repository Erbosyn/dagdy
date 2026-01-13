import 'package:flutter/material.dart';
import '../storage/hive_boxes.dart';
import 'app_lang.dart';

class LangController extends ChangeNotifier {
  static const _key = 'app_lang';

  AppLang lang = AppLang.kz;
  bool isFirstLaunch = false;

  LangController() {
    load();
  }

  void load() {
    final box = HiveBoxes.getHabitsBox();
    final raw = box.get(_key);

    if (raw == null) {
      // Бірінші кіргенде таңдатамыз
      isFirstLaunch = true;
      lang = AppLang.kz; // дефолт
      return;
    }

    isFirstLaunch = false;
    if (raw == 'ru') lang = AppLang.ru;
    if (raw == 'kz') lang = AppLang.kz;
  }

  void setLang(AppLang l) {
    lang = l;
    isFirstLaunch = false;

    final box = HiveBoxes.getHabitsBox();
    box.put(_key, l == AppLang.ru ? 'ru' : 'kz');

    notifyListeners();
  }
}