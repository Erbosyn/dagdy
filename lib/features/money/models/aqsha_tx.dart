import 'package:hive/hive.dart';

enum TxType { income, expense }

class AqshaTxFields {
  static const int type = 0;
  static const int amount = 1;
  static const int currency = 2;
  static const int categoryId = 3;
  static const int note = 4;
  static const int createdAt = 5;
}

class AqshaTx extends HiveObject {
  final TxType type;
  final int amount;
  final String currency;
  final String categoryId;
  final String? note;
  final DateTime createdAt;

  AqshaTx({
    required this.type,
    required this.amount,
    required this.currency,
    required this.categoryId,
    required this.createdAt,
    this.note,
  });
}

// ============================
// HAND-WRITTEN HIVE ADAPTERS
// ============================

class TxTypeAdapter extends TypeAdapter<TxType> {
  @override
  final int typeId = 2;

  @override
  TxType read(BinaryReader reader) {
    final v = reader.readByte();
    return TxType.values[v];
  }

  @override
  void write(BinaryWriter writer, TxType obj) {
    writer.writeByte(obj.index);
  }
}

class AqshaTxAdapter extends TypeAdapter<AqshaTx> {
  @override
  final int typeId = 1;

  @override
  AqshaTx read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{};

    for (int i = 0; i < numOfFields; i++) {
      final key = reader.readByte();
      fields[key] = reader.read();
    }

    return AqshaTx(
      type: fields[AqshaTxFields.type] as TxType,
      amount: fields[AqshaTxFields.amount] as int,
      currency: fields[AqshaTxFields.currency] as String,
      categoryId: fields[AqshaTxFields.categoryId] as String,
      note: fields[AqshaTxFields.note] as String?,
      createdAt: fields[AqshaTxFields.createdAt] as DateTime,
    );
  }

  @override
  void write(BinaryWriter writer, AqshaTx obj) {
    writer
      ..writeByte(6)
      ..writeByte(AqshaTxFields.type)
      ..write(obj.type)
      ..writeByte(AqshaTxFields.amount)
      ..write(obj.amount)
      ..writeByte(AqshaTxFields.currency)
      ..write(obj.currency)
      ..writeByte(AqshaTxFields.categoryId)
      ..write(obj.categoryId)
      ..writeByte(AqshaTxFields.note)
      ..write(obj.note)
      ..writeByte(AqshaTxFields.createdAt)
      ..write(obj.createdAt);
  }
}