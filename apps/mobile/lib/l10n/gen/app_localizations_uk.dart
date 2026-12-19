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
      'Увійдіть за e-mail або номером телефону, на який прийшло запрошення.';

  @override
  String get phone => 'Телефон';

  @override
  String get sendCode => 'Надіслати код';

  @override
  String codeSent(String phone) {
    return 'Код надіслано на $phone.';
  }

  @override
  String get code => 'Код із повідомлення';

  @override
  String get signIn => 'Увійти';

  @override
  String get otherNumber => 'Інший e-mail або номер';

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
  String get rateApp => 'Оцінити застосунок';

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

  @override
  String get enRoute => 'Виїжджаю';

  @override
  String get checkIn => 'Я на місці';

  @override
  String get checkOut => 'Йду з об\'єкта';

  @override
  String get locationNote =>
      'Місцезнаходження визначається лише зараз. Сервер перевірить, що ви на місці, і видалить його.';

  @override
  String get presenceVerified => 'Прихід підтверджено';

  @override
  String get presenceUnverified =>
      'Ви поза об\'єктом. Координатор побачить, що прихід не підтверджено.';

  @override
  String get departureSaved => 'Відхід записано';

  @override
  String get waiting => 'Очікує надсилання';

  @override
  String outboxPending(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count записів чекають на сигнал',
      few: '$count записи чекають на сигнал',
      one: '1 запис чекає на сигнал',
    );
    return '$_temp0';
  }

  @override
  String get sendNow => 'Надіслати зараз';

  @override
  String outboxRefused(String what, String why) {
    return 'Не вдалося надіслати ($what): $why';
  }

  @override
  String get dismiss => 'Відкинути';

  @override
  String get errLocationOff => 'Увімкніть служби геолокації.';

  @override
  String get errLocationDenied =>
      'Застосунок не має доступу до геолокації. Дозвольте його в Налаштуваннях.';

  @override
  String get errLocationTimeout =>
      'Не вдалося визначити місцезнаходження. Спробуйте надворі або біля вікна.';

  @override
  String get errShiftNotToday => 'Зміна не сьогодні.';

  @override
  String get errNotYourShift => 'Цю зміну має хтось інший.';

  @override
  String get photoBefore => 'Фото до';

  @override
  String get photoAfter => 'Фото після';

  @override
  String get photoProblem => 'Фото проблеми';

  @override
  String get photoOther => 'Фото';

  @override
  String photoCount(int before, int after) {
    return 'Фото до: $before · після: $after';
  }

  @override
  String get photoNote =>
      'Фотографувати можна лише камерою в застосунку. Фото не зберігаються в галереї.';

  @override
  String get errCameraDenied => 'Дозвольте камеру в налаштуваннях телефону.';

  @override
  String get errCameraUnavailable => 'Камера недоступна.';

  @override
  String get errPhotoLost =>
      'Фото в телефоні загубилося. Сфотографуйте ще раз.';

  @override
  String get errUnsupportedMedia => 'Це не фото з камери.';

  @override
  String get errFileTooLarge => 'Фото завелике.';

  @override
  String get diaryTitle => 'Запис';

  @override
  String get diaryOpen => 'Запис';

  @override
  String get percentAsk => 'Скільки готово?';

  @override
  String percentDone(int percent) {
    return 'Готово $percent %';
  }

  @override
  String get recordStart => 'Записати нотатку';

  @override
  String get recordStop => 'Зупинити запис';

  @override
  String voiceNotes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count голосових нотаток',
      few: '$count голосові нотатки',
      one: '1 голосова нотатка',
      zero: 'Немає голосових нотаток',
    );
    return '$_temp0';
  }

  @override
  String get diaryNote => 'Нотатка';

  @override
  String get diaryMaterial => 'Матеріал';

  @override
  String get closeNeeds =>
      'Щоб закрити, потрібні 2 фото до, 2 після і скільки готово.';

  @override
  String get diaryClosed => 'Запис закрито.';

  @override
  String get diaryClose => 'Закрити запис';

  @override
  String get voiceLabel => 'Голосова нотатка';

  @override
  String get errMicrophoneDenied =>
      'Дозвольте мікрофон у налаштуваннях телефону.';

  @override
  String get errDiaryIncomplete =>
      'Щоб закрити, бракує фото або скільки готово.';

  @override
  String get errDiaryClosed => 'Запис уже закрито.';

  @override
  String get save => 'Зберегти';

  @override
  String get tabJobs => 'Замовлення';

  @override
  String get noJobs => 'Ви поки не стежите за жодним замовленням.';

  @override
  String get inbox => 'Сповіщення';

  @override
  String get inboxEmpty => 'Немає сповіщень.';

  @override
  String get jobToday => 'Сьогодні';

  @override
  String get jobDiary => 'Щоденник';

  @override
  String get jobOutline => 'План';

  @override
  String get nobodyToday => 'Сьогодні тут ніхто не працює.';

  @override
  String onSiteSince(String name, String time) {
    return '$name на місці з $time';
  }

  @override
  String wasOnSite(String name, String from, String to) {
    return '$name: на місці $from–$to';
  }

  @override
  String onSiteFromTo(String from, String to) {
    return 'На місці $from–$to';
  }

  @override
  String comesAt(String name, String window) {
    return '$name прийде $window';
  }

  @override
  String leftAt(String name, String time) {
    return '$name: відхід о $time';
  }

  @override
  String get arrivalUnverified => 'прихід не підтверджено';

  @override
  String get diaryEmpty => 'Щоденник поки порожній.';

  @override
  String daySummary(String name, String from, String to) {
    return 'Підсумок дня: $name $from–$to';
  }

  @override
  String get newNotification => 'Нове сповіщення';

  @override
  String get nodePlanned => 'Заплановано';

  @override
  String get nodeReady => 'Готово до роботи';

  @override
  String get nodeInProgress => 'Триває';

  @override
  String get nodeDone => 'Виконано';

  @override
  String get nodeCancelled => 'Скасовано';

  @override
  String get tabBoard => 'Дошка';

  @override
  String get boardEmpty =>
      'Дошку бачать власники та координатори робочого простору.';

  @override
  String get boardNoShifts => 'Сьогодні змін немає.';

  @override
  String get boardLate => 'Не прийшов і через 20 хвилин після початку';

  @override
  String boardIn(String time) {
    return 'На місці з $time';
  }

  @override
  String alertShiftLate(String member, String time) {
    return '$member: немає приходу 20 хвилин після $time';
  }

  @override
  String alertPresenceUnverified(String member) {
    return '$member: прихід поза будмайданчиком';
  }

  @override
  String alertMediaMatch(String member) {
    return '$member: фото збігається з фото іншої зміни';
  }

  @override
  String alertShiftReleased(String member) {
    return '$member звільнив зміну';
  }

  @override
  String alertShiftDeclined(String member) {
    return '$member відмовився від зміни';
  }

  @override
  String get markRead => 'Позначити як прочитане';

  @override
  String get myName => 'Ваше ім\'я';

  @override
  String get myNameNote =>
      'Його бачать координатор і замовник замість вашого номера.';

  @override
  String get nameSaved => 'Ім\'я збережено.';

  @override
  String get errInvalidName => 'Ім\'я порожнє або задовге.';

  @override
  String get phoneOrEmail => 'E-mail або телефон';

  @override
  String get errInvalidEmail => 'Недійсна адреса e-mail.';

  @override
  String get errEmail =>
      'E-mail зараз не вдається надіслати. Спробуйте пізніше.';

  @override
  String get errPhoneOrEmail => 'Введіть e-mail або номер телефону.';
}
