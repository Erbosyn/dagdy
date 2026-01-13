import 'package:hive_flutter/hive_flutter.dart';

class LangStore {
  static const String _keyLang = 'app_lang';

  static String getLang() {
    final box = Hive.box('habits_box');
    return box.get(_keyLang, defaultValue: 'kz'); // default: қазақша
  }

  static Future<void> setLang(String code) async {
    final box = Hive.box('habits_box');
    await box.put(_keyLang, code);
  }
}