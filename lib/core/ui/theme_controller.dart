import 'package:flutter/material.dart';
import '../storage/hive_boxes.dart';
import 'theme_presets.dart';

class ThemeController extends ChangeNotifier {
  static const String keyTheme = 'ui_theme_preset';

ThemePreset preset = ThemePresets.cleanWhite;

  Future<void> load() async {
    final box = HiveBoxes.getHabitsBox();
    final raw = box.get(keyTheme);

    if (raw == null) {
      // Бірінші рет кіргенде default сақтап қоямыз
      await box.put(keyTheme, preset.id);
      return;
    }

    preset = ThemePresets.byId(raw.toString());
  }

  Future<void> setPreset(ThemePreset p) async {
    preset = p;
    notifyListeners();
    final box = HiveBoxes.getHabitsBox();
    await box.put(keyTheme, p.id);
  }

  BoxDecoration background() {
    if (preset.kind == BgKind.solid) {
      return BoxDecoration(color: preset.solid);
    }
    return BoxDecoration(
      gradient: LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: preset.gradient,
      ),
    );
  }

  ThemeData materialTheme() {
    final scheme = ColorScheme.fromSeed(
      seedColor: preset.accent,
      brightness: preset.brightness,
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: Colors.transparent,
      appBarTheme: const AppBarTheme(centerTitle: true, elevation: 0),
      cardTheme: CardThemeData(
  elevation: 0,
  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
),
    );
  }
}