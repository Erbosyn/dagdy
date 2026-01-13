import 'package:flutter/material.dart';

import '../core/ui/theme_controller.dart';

import '../core/license/license_service.dart';
import '../features/license/license_page.dart' as lic;

import '../features/home/home_page.dart';

class HabitTickApp extends StatefulWidget {
  const HabitTickApp({super.key});

  @override
  State<HabitTickApp> createState() => _HabitTickAppState();
}

class _HabitTickAppState extends State<HabitTickApp> {
  final themeCtrl = ThemeController();
  bool ready = false;

  @override
  void initState() {
    super.initState();
    _initTheme();
  }

  Future<void> _initTheme() async {
    await themeCtrl.load();
    setState(() => ready = true);
  }

  @override
  Widget build(BuildContext context) {
    if (!ready) {
      return const MaterialApp(
        debugShowCheckedModeBanner: false,
        home: Scaffold(body: Center(child: CircularProgressIndicator())),
      );
    }

    return AnimatedBuilder(
      animation: themeCtrl,
      builder: (context, _) {
        return MaterialApp(
          debugShowCheckedModeBanner: false,
          theme: themeCtrl.materialTheme(),
          home: Container(
            decoration: themeCtrl.background(),
            child: FutureBuilder<bool>(
              future: LicenseService.isActivated(),
              builder: (context, snap) {
                if (snap.connectionState != ConnectionState.done) {
                  return const Center(child: CircularProgressIndicator());
                }
                final ok = snap.data == true;
                return ok
                    ? HomePage(themeCtrl: themeCtrl)
: const lic.LicensePage();
              },
            ),
          ),
        );
      },
    );
  }
}