import 'package:flutter/material.dart';
import '../../core/lang/strings.dart';
import '../../core/lang/lang_controller.dart';
import '../../core/lang/app_lang.dart';

import '../../core/ui/theme_controller.dart';
import '../../core/ui/theme_presets.dart';

class SettingsPage extends StatefulWidget {
  final LangController langCtrl;
  final ThemeController themeCtrl;

  SettingsPage({
    super.key,
    required this.langCtrl,
    required this.themeCtrl,
  });

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  @override
  Widget build(BuildContext context) {
    final preset = widget.themeCtrl.preset;

    // ✅ Енді бәрі preset.onBg бойынша
    final Color titleColor = preset.onBg;
    final Color subColor = preset.onBg.withOpacity(0.75);

    // Card стилі: ақ мәтін болса — glass, қара мәтін болса — clean card
    final bool glassCard = preset.onBg == Colors.white;

    final Color cardBg = glassCard ? Colors.white.withOpacity(0.12) : Colors.white;
    final Color cardBorder = glassCard ? Colors.white.withOpacity(0.22) : Colors.black12;

    final Color selectedBg = glassCard
        ? Colors.white.withOpacity(0.10)
        : Colors.black.withOpacity(0.04);

    final Color selectedBorder = glassCard ? Colors.white : Colors.black26;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text(
          S.settings,
          style: TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.w900,
            color: titleColor,
          ),
        ),
        const SizedBox(height: 12),

        // ===== ТІЛ =====
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: cardBg,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: cardBorder),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                S.language,
                style: TextStyle(color: subColor, fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () {
                        widget.langCtrl.setLang(AppLang.kz);
                        setState(() {});
                      },
                      style: OutlinedButton.styleFrom(
                        foregroundColor: titleColor,
                        side: BorderSide(color: cardBorder),
                      ),
                      child: Text(S.kazakh),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () {
                        widget.langCtrl.setLang(AppLang.ru);
                        setState(() {});
                      },
                      style: OutlinedButton.styleFrom(
                        foregroundColor: titleColor,
                        side: BorderSide(color: cardBorder),
                      ),
                      child: Text(S.russian),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),

        const SizedBox(height: 12),

        // ===== ТЕМА (3 вариант) =====
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: cardBg,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: cardBorder),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
children: [
              Text(
                S.lang == AppLang.kz ? 'Түс / Тақырып' : 'Цвет / Тема',
                style: TextStyle(color: subColor, fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 6),
              Text(
                S.lang == AppLang.kz ? preset.nameKz : preset.nameRu,
                style: TextStyle(
                  fontWeight: FontWeight.w900,
                  color: titleColor,
                ),
              ),
              const SizedBox(height: 10),

              ...ThemePresets.all.map((p) {
                final selected = p.id == preset.id;

                return Container(
                  margin: const EdgeInsets.only(bottom: 8),
                  decoration: BoxDecoration(
                    color: selected ? selectedBg : Colors.transparent,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: selected ? selectedBorder : cardBorder,
                    ),
                  ),
                  child: ListTile(
                    contentPadding: const EdgeInsets.symmetric(horizontal: 12),
                    leading: Container(
                      width: 34,
                      height: 34,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(10),
                        color: p.kind == BgKind.solid ? p.solid : null,
                        gradient: p.kind == BgKind.gradient
                            ? LinearGradient(colors: p.gradient)
                            : null,
                        border: Border.all(
                          color: selected
                              ? selectedBorder
                              : (glassCard ? Colors.white24 : Colors.black12),
                        ),
                      ),
                    ),
                    title: Text(
                      S.lang == AppLang.kz ? p.nameKz : p.nameRu,
                      style: TextStyle(
                        color: titleColor,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    trailing: selected ? Icon(Icons.check, color: titleColor) : null,
                    onTap: () async {
                      await widget.themeCtrl.setPreset(p);
                      setState(() {});
                    },
                  ),
                );
              }).toList(),
            ],
          ),
        ),
      ],
    );
  }
}
