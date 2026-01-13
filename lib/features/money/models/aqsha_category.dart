import 'package:flutter/material.dart';
import 'package:hive/hive.dart';

enum CategoryType { income, expense }

class CatFields {
  static const int id = 0;
  static const int type = 1;
  static const int name = 2;
  static const int iconCodePoint = 3;
  static const int iconFontFamily = 4;
  static const int iconFontPackage = 5;
}

class AqshaCategory extends HiveObject {
  final String id;
  final CategoryType type;
  final String name;
  final int iconCodePoint;
  final String iconFontFamily;
  final String? iconFontPackage;

  AqshaCategory({
    required this.id,
    required this.type,
    required this.name,
    required this.iconCodePoint,
    required this.iconFontFamily,
    this.iconFontPackage,
  });

  IconData get icon => IconData(
        iconCodePoint,
        fontFamily: iconFontFamily,
        fontPackage: iconFontPackage,
      );
}

// Adapters
class CategoryTypeAdapter extends TypeAdapter<CategoryType> {
  @override
  final int typeId = 4;

  @override
  CategoryType read(BinaryReader reader) {
    return CategoryType.values[reader.readByte()];
  }

  @override
  void write(BinaryWriter writer, CategoryType obj) {
    writer.writeByte(obj.index);
  }
}

class AqshaCategoryAdapter extends TypeAdapter<AqshaCategory> {
  @override
  final int typeId = 3;

  @override
  AqshaCategory read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{};
    for (int i = 0; i < numOfFields; i++) {
      final key = reader.readByte();
      fields[key] = reader.read();
    }

    return AqshaCategory(
      id: fields[CatFields.id] as String,
      type: fields[CatFields.type] as CategoryType,
      name: fields[CatFields.name] as String,
      iconCodePoint: fields[CatFields.iconCodePoint] as int,
      iconFontFamily: fields[CatFields.iconFontFamily] as String,
      iconFontPackage: fields[CatFields.iconFontPackage] as String?,
    );
  }

  @override
  void write(BinaryWriter writer, AqshaCategory obj) {
    writer
      ..writeByte(6)
      ..writeByte(CatFields.id)
      ..write(obj.id)
      ..writeByte(CatFields.type)
      ..write(obj.type)
      ..writeByte(CatFields.name)
      ..write(obj.name)
      ..writeByte(CatFields.iconCodePoint)
      ..write(obj.iconCodePoint)
      ..writeByte(CatFields.iconFontFamily)
      ..write(obj.iconFontFamily)
      ..writeByte(CatFields.iconFontPackage)
      ..write(obj.iconFontPackage);
  }
}