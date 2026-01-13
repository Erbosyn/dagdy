import 'package:flutter/material.dart';
import '../../core/lang/strings.dart';
import '../../core/lang/lang_controller.dart';
import '../../core/lang/app_lang.dart';

class LangPickPage extends StatelessWidget {
  final LangController langCtrl;

  LangPickPage({
    super.key,
    required this.langCtrl,
  });

  void choose(BuildContext context, AppLang l) {
    langCtrl.setLang(l);
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(S.chooseLanguage),
      ),
      body: Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          children: [
            Container(
              padding: EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: Colors.black12),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    S.firstTimeLang,
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  SizedBox(height: 8),
                  Text(
                    S.chooseLanguage,
                    style: TextStyle(color: Colors.black54),
                  ),
                ],
              ),
            ),
            SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              height: 52,
              child: ElevatedButton(
                onPressed: () => choose(context, AppLang.kz),
                child: Text(S.kazakh),
              ),
            ),
            SizedBox(height: 10),
            SizedBox(
              width: double.infinity,
              height: 52,
              child: OutlinedButton(
                onPressed: () => choose(context, AppLang.ru),
                child: Text(S.russian),
              ),
            ),
          ],
        ),
      ),
    );
  }
}