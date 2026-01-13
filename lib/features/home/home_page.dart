import 'package:flutter/material.dart';

import '../stats/stats_page.dart';
import 'home_tab.dart';

import '../money/pages/dashboard_page.dart';

import '../../core/lang/strings.dart';
import '../../core/lang/lang_controller.dart';
import '../../core/lang/app_lang.dart';

import '../../core/ui/theme_controller.dart';

import '../settings/settings_page.dart';
import '../settings/lang_pick_page.dart';

class HomePage extends StatefulWidget {
  final ThemeController themeCtrl;
  HomePage({
    super.key,
    required this.themeCtrl,
  });

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int index = 0;

  final langCtrl = LangController();
  late List<Widget> pages;

  @override
  void initState() {
    super.initState();

    pages = [
      BugynTab(),
      StatsPage(),
      DashboardPage(), // ✅ Aqsha dashboard
      SettingsPage(
        langCtrl: langCtrl,
        themeCtrl: widget.themeCtrl,
      ),
    ];

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (langCtrl.isFirstLaunch) {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => LangPickPage(langCtrl: langCtrl),
          ),
        ).then((_) {
          setState(() {});
        });
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    S.lang = langCtrl.lang;

    return Scaffold(
      floatingActionButton: null, // ✅ Aqsha dashboard өзінде + бар
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        title: Text(
          index == 0
              ? S.today
              : (index == 1 ? S.stats : (index == 2 ? S.money : S.settings)),
        ),
        actions: [
          IconButton(
            onPressed: () {
              setState(() {
                langCtrl.setLang(
                  langCtrl.lang == AppLang.kz ? AppLang.ru : AppLang.kz,
                );
              });
            },
            icon: Text(
              langCtrl.lang == AppLang.kz ? 'KZ' : 'RU',
              style: const TextStyle(fontWeight: FontWeight.w900),
            ),
          ),
        ],
      ),
      body: KeyedSubtree(
        key: ValueKey('${langCtrl.lang}_${widget.themeCtrl.preset.id}_$index'),
        child: pages[index],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: index,
        onDestinationSelected: (v) => setState(() => index = v),
        destinations: [
          NavigationDestination(
            icon: Icon(Icons.check_circle_outline),
            label: S.today,
          ),
          NavigationDestination(
            icon: Icon(Icons.insights_outlined),
            label: S.stats,
          ),
          NavigationDestination(
            icon: Icon(Icons.account_balance_wallet_outlined),
            label: S.money,
          ),
          NavigationDestination(
            icon: Icon(Icons.settings_outlined),
            label: S.settings,
          ),
        ],
      ),
    );
  }
}