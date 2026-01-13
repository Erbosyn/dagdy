import 'package:flutter/material.dart';
import 'package:hive/hive.dart';
import '../models/aqsha_category.dart';

class CategoryStore {
  static const String boxName = 'aqsha_categories';

  static Future<void> init() async {
    if (!Hive.isAdapterRegistered(4)) {
      Hive.registerAdapter(CategoryTypeAdapter());
    }
    if (!Hive.isAdapterRegistered(3)) {
      Hive.registerAdapter(AqshaCategoryAdapter());
    }

    if (!Hive.isBoxOpen(boxName)) {
      await Hive.openBox<AqshaCategory>(boxName);
    }

    final b = box();
    if (b.isEmpty) {
      await seedDefaults();
    }
  }

  static Box<AqshaCategory> box() => Hive.box<AqshaCategory>(boxName);

  static Future<void> seedDefaults() async {
    final b = box();

    bool exists(String id) => b.values.any((c) => c.id == id);

    Future<void> addIfMissing(AqshaCategory c) async {
      if (!exists(c.id)) await b.add(c);
    }

    // EXPENSE
    await addIfMissing(
      AqshaCategory(
        id: 'e_food',
        type: CategoryType.expense,
        name: 'Тамақ',
        iconCodePoint: Icons.fastfood.codePoint,
        iconFontFamily: Icons.fastfood.fontFamily ?? 'MaterialIcons',
        iconFontPackage: Icons.fastfood.fontPackage,
      ),
    );

    await addIfMissing(
      AqshaCategory(
        id: 'e_sadaqa',
        type: CategoryType.expense,
        name: 'Садақа',
        iconCodePoint: Icons.volunteer_activism.codePoint,
        iconFontFamily: Icons.volunteer_activism.fontFamily ?? 'MaterialIcons',
        iconFontPackage: Icons.volunteer_activism.fontPackage,
      ),
    );

    await addIfMissing(
      AqshaCategory(
        id: 'e_other',
        type: CategoryType.expense,
        name: 'Басқа',
        iconCodePoint: Icons.category_outlined.codePoint,
        iconFontFamily: Icons.category_outlined.fontFamily ?? 'MaterialIcons',
        iconFontPackage: Icons.category_outlined.fontPackage,
      ),
    );

    // INCOME
    await addIfMissing(
      AqshaCategory(
        id: 'i_salary',
        type: CategoryType.income,
        name: 'Жалақы',
        iconCodePoint: Icons.work.codePoint,
        iconFontFamily: Icons.work.fontFamily ?? 'MaterialIcons',
        iconFontPackage: Icons.work.fontPackage,
      ),
    );

    await addIfMissing(
      AqshaCategory(
        id: 'i_freelance',
        type: CategoryType.income,
        name: 'Фриланс',
        iconCodePoint: Icons.laptop_mac.codePoint,
        iconFontFamily: Icons.laptop_mac.fontFamily ?? 'MaterialIcons',
        iconFontPackage: Icons.laptop_mac.fontPackage,
      ),
    );

    await addIfMissing(
      AqshaCategory(
        id: 'i_other',
        type: CategoryType.income,
        name: 'Басқа',
        iconCodePoint: Icons.category_outlined.codePoint,
        iconFontFamily: Icons.category_outlined.fontFamily ?? 'MaterialIcons',
        iconFontPackage: Icons.category_outlined.fontPackage,
      ),
    );
  }

  static List<AqshaCategory> list(CategoryType type) {
    return box().values.where((c) => c.type == type).toList();
  }

  static AqshaCategory? byId(String id) {
    try {
      return box().values.firstWhere((c) => c.id == id);
    } catch (_) {
      return null;
    }
  }
}