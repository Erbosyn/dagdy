import 'package:flutter/material.dart';

enum BgKind { solid, gradient }

class ThemePreset {
  final String id;
  final BgKind kind;

  final Color solid;
  final List<Color> gradient;

  // Accent (прогресс/батырма)
  final Color accent;

  // Text/base
  final Brightness brightness;

  // ✅ Мәтін түсі (барлық жазуларға)
  final Color onBg;

  // атауы
  final String nameKz;
  final String nameRu;

  const ThemePreset({
    required this.id,
    required this.kind,
    required this.solid,
    required this.gradient,
    required this.accent,
    required this.brightness,
    required this.onBg,
    required this.nameKz,
    required this.nameRu,
  });
}

class ThemePresets {
  // ✅ 1) Dreamy Purple (ақ мәтін)
  static const ThemePreset dreamyPurple = ThemePreset(
    id: 'dreamy_purple',
    kind: BgKind.gradient,
    solid: Color(0xFF2A1B4A),
    gradient: [
      Color(0xFF2A1B4A),
      Color(0xFF6B5BFF),
      Color(0xFFA78BFA),
    ],
    accent: Color(0xFF6B5BFF),
    brightness: Brightness.light,
    onBg: Colors.white,
    nameKz: 'Күлгін (glass)',
    nameRu: 'Фиолетовый (glass)',
  );

  // ✅ 2) Mint Green (қара мәтін!)
  static const ThemePreset mintGreen = ThemePreset(
    id: 'mint_green',
    kind: BgKind.gradient,
    solid: Color(0xFFE9FFF8),
    gradient: [
      Color(0xFFE9FFF8),
      Color(0xFFBFF3E4),
      Color(0xFF7DDAC2),
    ],
    accent: Color(0xFF0FA37F),
    brightness: Brightness.light,
    onBg: Colors.black87,
    nameKz: 'Жасыл mint (қара мәтін)',
    nameRu: 'Mint зелёный (чёрный текст)',
  );

  // ✅ 3) Clean White -> енді градиент (қара мәтін)
  static const ThemePreset cleanWhite = ThemePreset(
    id: 'clean_white',
    kind: BgKind.gradient,
    solid: Color(0xFFF7F8FB),
    gradient: [
      Color(0xFFF7F8FB),
      Color(0xFFEFF1F7),
    ],
    accent: Color(0xFF6B5BFF),
    brightness: Brightness.light,
    onBg: Colors.black87,
    nameKz: 'Ақ (градиент)',
    nameRu: 'Белый (градиент)',
  );

  // ✅ тек 3 вариант қана!
  static const List<ThemePreset> all = [
    dreamyPurple,
    mintGreen,
    cleanWhite,
  ];

  static ThemePreset byId(String? id) {
    return all.firstWhere(
      (p) => p.id == id,
      orElse: () => cleanWhite,
    );
  }
}