import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';

import '../models/aqsha_category.dart';
import '../services/category_store.dart';

class CategoriesPage extends StatelessWidget {
  final CategoryType type;
  const CategoriesPage({super.key, required this.type});

  @override
  Widget build(BuildContext context) {
    final box = CategoryStore.box();

    return Scaffold(
      appBar: AppBar(
        title: Text(type == CategoryType.expense ? 'Расход категориялары' : 'Доход категориялары'),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () async {
          await _createCategory(context, type);
        },
        icon: const Icon(Icons.add),
        label: const Text('Қосу'),
      ),
      body: ValueListenableBuilder(
        valueListenable: box.listenable(),
        builder: (context, _, __) {
          final items = box.values.where((c) => c.type == type).toList();

          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: items.length,
            separatorBuilder: (_, __) => const SizedBox(height: 10),
            itemBuilder: (context, i) {
              final c = items[i];
              return Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(16),
                  color: Colors.white,
                  border: Border.all(color: Colors.black.withOpacity(0.06)),
                ),
                child: ListTile(
                  leading: CircleAvatar(child: Icon(c.icon)),
                  title: Text(c.name, style: const TextStyle(fontWeight: FontWeight.w700)),
                  subtitle: Text('id: ${c.id}'),
                  onTap: () async {
                    await _renameCategory(context, c);
                  },
                  trailing: IconButton(
                    icon: const Icon(Icons.delete_outline),
                    onPressed: () async {
                      final ok = await _confirm(context, 'Категорияны өшірейік пе?');
                      if (ok == true) {
                        await c.delete();
                      }
                    },
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }

  Future<bool?> _confirm(BuildContext context, String text) {
    return showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Растау'),
        content: Text(text),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Жоқ')),
          FilledButton(onPressed: () => Navigator.pop(context, true), child: const Text('Иә')),
        ],
      ),
    );
  }

  Future<void> _renameCategory(BuildContext context, AqshaCategory c) async {
    final ctrl = TextEditingController(text: c.name);

    final newName = await showDialog<String>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Категория атын өзгерту'),
        content: TextField(
          controller: ctrl,
          decoration: const InputDecoration(hintText: 'Жаңа атау'),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Болдырмау')),
          FilledButton(
            onPressed: () => Navigator.pop(context, ctrl.text.trim()),
            child: const Text('Сақтау'),
          ),
        ],
      ),
    );

    if (newName == null) return;
    if (newName.trim().isEmpty) return;

    // Icon таңдау кейін қосамыз (қазір аты ғана)
    final updated = AqshaCategory(
      id: c.id,
      type: c.type,
      name: newName.trim(),
      iconCodePoint: c.iconCodePoint,
      iconFontFamily: c.iconFontFamily,
      iconFontPackage: c.iconFontPackage,
    );

    await c.save(); // ensure key
    final key = c.key as int;
    await CategoryStore.box().put(key, updated);
  }

  Future<void> _createCategory(BuildContext context, CategoryType type) async {
    final ctrl = TextEditingController();
final name = await showDialog<String>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Жаңа категория'),
        content: TextField(
          controller: ctrl,
          decoration: const InputDecoration(hintText: 'Мысалы: Транспорт'),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Болдырмау')),
          FilledButton(
            onPressed: () => Navigator.pop(context, ctrl.text.trim()),
            child: const Text('Қосу'),
          ),
        ],
      ),
    );

    if (name == null || name.trim().isEmpty) return;

    final id = '${type == CategoryType.expense ? 'e' : 'i'}_${DateTime.now().microsecondsSinceEpoch}';

    // Әзірге иконка default
    final icon = Icons.category_outlined;

    await CategoryStore.box().add(
      AqshaCategory(
        id: id,
        type: type,
        name: name.trim(),
        iconCodePoint: icon.codePoint,
        iconFontFamily: icon.fontFamily ?? 'MaterialIcons',
        iconFontPackage: icon.fontPackage,
      ),
    );
  }
}