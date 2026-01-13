import 'package:hive/hive.dart';
import 'package:device_info_plus/device_info_plus.dart';
import 'dart:io';

class LicenseService {
  static const _boxName = 'license_box';
  static const _keyCode = 'code';
  static const _keyDevice = 'device';

  static Future<Box> _box() async {
    if (!Hive.isBoxOpen(_boxName)) {
      return await Hive.openBox(_boxName);
    }
    return Hive.box(_boxName);
  }

  /// 📱 Device ID алу (авто)
  static Future<String> getDeviceId() async {
    final info = DeviceInfoPlugin();
    if (Platform.isAndroid) {
      final android = await info.androidInfo;
      return android.id;
    }
    return 'unknown';
  }

  /// 🔑 200 лицензия код (тек осылар ғана өтеді)
  static const Set<String> validCodes = {
    '285430','125926','493812','760214','948302','617495','832046','294857',
    '570138','846920','319574','602849','958317','470286','183946','729504',
    '564901','830275','194758','672039','508214','931670','246985','785103',
    '460928','817354','295741','630984','954108','712836','489520','168749',
    '804215','257396','691408','943872','520691','178304','864209','302715',
    '495870','736214','980451','154982','628740','371865','509418','842960',
    '197306','654820','238591','970142','415839','826704','359174','708462',
    '984250','146973','527418','690283','874951','203746','568204','739815',
    '905372','184629','627905','350418','798241','941586','260739','517804',
    '683150','924768','145309','760935','498217','832590','219684','574803',
    '906418','387591','650274','148960','793520','264718','985430','531970',
    '170486','629805','842197','305741','714982','960314','258409','487620',
    '691853','924507','136974','570826','804691','295047','738514','981260',
    '415908','672139','839250','154726','960845','287409','503976','718640',
    '946382','260815','587034','819560','375208','694817','130958','542860',
    '907315','286741','459802','631098','874520','195746','760481','928360',
    '504897','183620','649275','732840','951286','270914','486530','805792',
    '394160','628957','741205','980367','215809','569342','834701','197548',
    '652819','708364','945021','380947','516290','824705','139862','670598',
    '958740','214369','483205','706951','892417','165308','740926','529814',
    '903576','284719','615840','798306','941257','372680','560914','824197',
  };

  /// 🔐 Код тексеру (1 код = 1 телефон)
  static Future<bool> checkCode(String inputCode) async {
    final code = inputCode.trim();

    // ❌ тізімде жоқ код болса — бірден болмайды
    if (!validCodes.contains(code)) {
      return false;
    }

    final box = await _box();
    final savedCode = box.get(_keyCode);
    final savedDevice = box.get(_keyDevice);
    final deviceId = await getDeviceId();

    // ✅ Алғашқы рет: осы телефонға байлап қоямыз
    if (savedCode == null) {
      await box.put(_keyCode, code);
      await box.put(_keyDevice, deviceId);
      return true;
    }

    // 🔒 Кейін: тек осы телефонда ғана ашылады
    return savedCode == code && savedDevice == deviceId;
  }

  /// ✅ Лицензия актив пе (код бар және device сәйкес)
  static Future<bool> isActivated() async {
    final box = await _box();
    if (!box.containsKey(_keyCode)) return false;

    final deviceId = await getDeviceId();
    return box.get(_keyDevice) == deviceId;
  }

  /// 🧹 ТЕСТ үшін (қалауыңша) лицензияны өшіру
  static Future<void> clearLicense() async {
    final box = await _box();
    await box.delete(_keyCode);
    await box.delete(_keyDevice);
  }
}