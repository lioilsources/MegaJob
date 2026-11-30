// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Ukrainian (`uk`).
class AppLocalizationsUk extends AppLocalizations {
  AppLocalizationsUk([String locale = 'uk']) : super(locale);

  @override
  String get appName => 'MegaJob';

  @override
  String get loginIntro =>
      'Увійдіть за номером телефону, на який прийшло запрошення.';

  @override
  String get phone => 'Телефон';

  @override
  String get sendCode => 'Надіслати код';

  @override
  String codeSent(String phone) {
    return 'Код надіслано на $phone.';
  }

  @override
  String get code => 'Код з SMS';

  @override
  String get signIn => 'Увійти';

  @override
  String get otherNumber => 'Інший номер';

  @override
  String get tabToday => 'Сьогодні';

  @override
  String get tabCalendar => 'Календар';

  @override
  String get tabMe => 'Я';

  @override
  String get noShifts =>
      'Поки немає змін. Коли координатор щось запропонує, побачите тут.';

  @override
  String offers(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count пропозицій',
      few: '$count пропозиції',
      one: '1 пропозиція',
    );
    return '$_temp0';
  }

  @override
  String get statusOffered => 'Пропозиція';

  @override
  String get statusHeld => 'Попередньо';

  @override
  String get statusFirm => 'Підтверджено';

  @override
  String get statusEnRoute => 'У дорозі';

  @override
  String get statusCheckedIn => 'На місці';

  @override
  String get statusCheckedOut => 'Завершено';

  @override
  String get statusDeclined => 'Відхилено';

  @override
  String get statusReleased => 'Звільнено';

  @override
  String get statusNoShow => 'Не прийшов';

  @override
  String get statusCancelled => 'Скасовано';

  @override
  String get addressAfterAccept => 'Точну адресу побачите після прийняття.';

  @override
  String access(String note) {
    return 'Доступ: $note';
  }

  @override
  String locksAt(String when) {
    return 'Обов\'язково з $when. До того можна звільнити одним дотиком.';
  }

  @override
  String get firmNote =>
      'Зміна обов\'язкова. Звільнити її можна лише з причиною.';

  @override
  String get accept => 'Беру';

  @override
  String get decline => 'Не можу';

  @override
  String get declineNote => 'Відмова не має жодних наслідків.';

  @override
  String get release => 'Звільнити';

  @override
  String get releaseFirmTitle => 'Звільнити підтверджену зміну';

  @override
  String get releaseFirmBody => 'Координатор шукатиме заміну. Напишіть чому.';

  @override
  String get back => 'Назад';

  @override
  String get previousWeek => 'Попередній тиждень';

  @override
  String get nextWeek => 'Наступний тиждень';

  @override
  String weekOf(String day) {
    return 'Тиждень від $day';
  }

  @override
  String get free => 'вільно';

  @override
  String get privacy => 'Приватність';

  @override
  String get privacyLocation =>
      'Місцезнаходження застосунок визначає лише під час зміни, координати після перевірки видаляються.';

  @override
  String get busyVisible => 'Показувати координаторам, коли я зайнятий';

  @override
  String get busyVisibleNote =>
      'Бачитимуть лише час, а не де чи для кого ви працюєте.';

  @override
  String get signOut => 'Вийти';

  @override
  String get errOffline => 'Немає з\'єднання. Спробуйте ще раз.';

  @override
  String get errInvalidPhone => 'Недійсний номер телефону.';

  @override
  String get errInvalidCode => 'Код не збігається.';

  @override
  String get errCodeExpired => 'Код прострочений. Надішліть новий.';

  @override
  String get errTooMany => 'Забагато спроб. Спробуйте трохи пізніше.';

  @override
  String get errSms => 'SMS зараз не вдається надіслати. Спробуйте пізніше.';

  @override
  String get errReasonRequired => 'Вкажіть причину.';

  @override
  String get errShiftChanged => 'Зміна тим часом змінилася. Оновіть список.';

  @override
  String get errShiftPast => 'Зміна вже минула.';

  @override
  String get errGeneric => 'Щось пішло не так. Спробуйте ще раз.';
}
