import 'package:flutter/material.dart';
import '../../core/lang/strings.dart';
import '../../core/lang/app_lang.dart';


class HabitAddSheet extends StatefulWidget {
  final void Function(String title) onAdd;

  HabitAddSheet({
    super.key,
    required this.onAdd,
  });

  @override
  State<HabitAddSheet> createState() => _HabitAddSheetState();
}

class _HabitAddSheetState extends State<HabitAddSheet> {
  final controller = TextEditingController();

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  void submit() {
    final text = controller.text.trim();
    if (text.isEmpty) return;
    widget.onAdd(text);
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        left: 16,
        right: 16,
        top: 16,
        bottom: 16 + MediaQuery.of(context).viewInsets.bottom,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 44,
            height: 5,
            decoration: BoxDecoration(
              color: Colors.black12,
              borderRadius: BorderRadius.circular(999),
            ),
          ),
          SizedBox(height: 16),
          Text(
            S.addHabit,
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
          ),
          SizedBox(height: 12),
          TextField(
            controller: controller,
            autofocus: true,
            textInputAction: TextInputAction.done,
            onSubmitted: (_) => submit(),
            decoration: InputDecoration(
              hintText: S.lang == AppLang.kz ? 'Мысалы: Құран оқу' : 'Например: Читать Куран',
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
          ),
          SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: SizedBox(
                  height: 48,
                  child: OutlinedButton(
                    onPressed: () => Navigator.pop(context),
                    child: Text(S.close),
                  ),
                ),
              ),
              SizedBox(width: 10),
              Expanded(
                child: SizedBox(
                  height: 48,
                  child: ElevatedButton(
                    onPressed: submit,
                    child: Text(S.add),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}