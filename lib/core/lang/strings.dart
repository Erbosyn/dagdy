import 'app_lang.dart';

class S {
  static AppLang lang = AppLang.kz;

  static String _t(String kz, String ru) {
    return lang == AppLang.ru ? ru : kz;
  }

  // Bottom tabs / titles
  static String get today => _t('Бүгін', 'Сегодня');
  static String get stats => _t('Статистика', 'Статистика');
  static String get money => _t('Ақша', 'Деньги');
  static String get settings => _t('Баптау', 'Настройки');

  // Common
  static String get yes => _t('Иә', 'Да');
  static String get no => _t('Жоқ', 'Нет');
  static String get delete => _t('Өшіру', 'Удалить');
  static String get add => _t('Қосу', 'Добавить');
  static String get close => _t('Жабу', 'Закрыть');

  // Today / Habits
  static String get todayProgress => _t('Бүгінгі прогресс', 'Прогресс за сегодня');
  static String get addHabit => _t('Жаңа әдет қосу', 'Добавить привычку');
  static String get deleteQuestion => _t('Өшіргіңіз келеді ме?', 'Удалить?');

  // Stats (кейбірі бұрыннан қалуы мүмкін, зиян емес)
  static String get week => _t('Апта', 'Неделя');
  static String get month => _t('Ай', 'Месяц');
  static String get last7Days => _t('Соңғы 7 күн', 'Последние 7 дней');
  static String get fromMonthStart => _t('Ай басынан', 'С начала месяца');
  static String get streak => _t('Қатарынан күн', 'Дни подряд');

  // Money
  static String get balance => _t('Баланс', 'Баланс');
  static String get income => _t('Кіріс', 'Доход');
  static String get expense => _t('Шығыс', 'Расход');
  static String get addRecord => _t('Жазба қосу', 'Добавить запись');
  static String get amount => _t('Сома (₸)', 'Сумма (₸)');
  static String get title => _t('Атауы', 'Название');

  // Language pick / Settings
  static String get chooseLanguage => _t('Тілді таңдаңыз', 'Выберите язык');
  static String get language => _t('Тіл', 'Язык');
  static String get kazakh => _t('Қазақша', 'Казахский');
  static String get russian => _t('Орысша', 'Русский');
  static String get firstTimeLang => _t('Алғашқы рет кірдіңіз', 'Первый вход');
  static String get continueText => _t('Жалғастыру', 'Продолжить');

  // Money filter
  static String get todayOnly => _t('Бүгін', 'Сегодня');
  static String get days7 => _t('7 күн', '7 дней');
  static String get days30 => _t('30 күн', '30 дней');
  static String get allTime => _t('Барлығы', 'Все');

  // Money empty / delete
  static String get noRecords => _t('Әзірше жазба жоқ', 'Пока нет записей');
  static String get deleteRecordQuestion => _t('Жазбаны өшіргіңіз келеді ме?', 'Удалить запись?');
}