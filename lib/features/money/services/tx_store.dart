import 'package:hive/hive.dart';
import '../models/aqsha_tx.dart';

class TxStore {
  static const String boxName = 'aqsha_txs';

  static Future<void> init() async {
    // Adapter id-лары aqsha_tx.dart ішінде дұрыс болу керек
    if (!Hive.isAdapterRegistered(2)) {
      Hive.registerAdapter(TxTypeAdapter());
    }
    if (!Hive.isAdapterRegistered(1)) {
      Hive.registerAdapter(AqshaTxAdapter());
    }

    // ✅ ЕҢ МАҢЫЗДЫСЫ — box ашу
    if (!Hive.isBoxOpen(boxName)) {
      await Hive.openBox<AqshaTx>(boxName);
    }
  }

  static Box<AqshaTx> box() => Hive.box<AqshaTx>(boxName);

  static Future<void> add(AqshaTx tx) async {
    await box().add(tx);
  }

  static Future<void> delete(int key) async {
    await box().delete(key);
  }

  static Future<void> clear() async {
    await box().clear();
  }
}