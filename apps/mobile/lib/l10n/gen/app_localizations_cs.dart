// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Czech (`cs`).
class AppLocalizationsCs extends AppLocalizations {
  AppLocalizationsCs([String locale = 'cs']) : super(locale);

  @override
  String get appName => 'MegaJob';

  @override
  String get loginIntro =>
      'Přihlaste se e-mailem nebo telefonem, na který vám přišla pozvánka.';

  @override
  String get phone => 'Telefon';

  @override
  String get sendCode => 'Poslat kód';

  @override
  String codeSent(String phone) {
    return 'Kód jsme poslali na $phone.';
  }

  @override
  String get code => 'Kód ze zprávy';

  @override
  String get signIn => 'Přihlásit';

  @override
  String get otherNumber => 'Jiný e-mail nebo číslo';

  @override
  String get tabToday => 'Dnes';

  @override
  String get tabCalendar => 'Kalendář';

  @override
  String get tabMe => 'Já';

  @override
  String get noShifts =>
      'Zatím žádné šichty. Až vám koordinátor nějakou nabídne, uvidíte ji tady.';

  @override
  String offers(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count nabídek',
      few: '$count nabídky',
      one: '1 nabídka',
    );
    return '$_temp0';
  }

  @override
  String get statusOffered => 'Nabídka';

  @override
  String get statusHeld => 'Předběžně';

  @override
  String get statusFirm => 'Potvrzeno';

  @override
  String get statusEnRoute => 'Na cestě';

  @override
  String get statusCheckedIn => 'Na místě';

  @override
  String get statusCheckedOut => 'Hotovo';

  @override
  String get statusDeclined => 'Odmítnuto';

  @override
  String get statusReleased => 'Uvolněno';

  @override
  String get statusNoShow => 'Nedorazil';

  @override
  String get statusCancelled => 'Zrušeno';

  @override
  String get addressAfterAccept => 'Přesnou adresu uvidíte po přijetí.';

  @override
  String access(String note) {
    return 'Přístup: $note';
  }

  @override
  String locksAt(String when) {
    return 'Závazné od $when. Do té doby můžete uvolnit jedním klepnutím.';
  }

  @override
  String get firmNote => 'Šichta je závazná. Uvolnit ji jde jen s důvodem.';

  @override
  String get accept => 'Beru';

  @override
  String get decline => 'Nemůžu';

  @override
  String get declineNote => 'Odmítnutí nemá žádný dopad.';

  @override
  String get release => 'Uvolnit';

  @override
  String get releaseFirmTitle => 'Uvolnit potvrzenou šichtu';

  @override
  String get releaseFirmBody =>
      'Koordinátor bude hledat náhradu. Napište proč.';

  @override
  String get back => 'Zpět';

  @override
  String get previousWeek => 'Předchozí týden';

  @override
  String get nextWeek => 'Další týden';

  @override
  String weekOf(String day) {
    return 'Týden od $day';
  }

  @override
  String get free => 'volno';

  @override
  String get privacy => 'Soukromí';

  @override
  String get privacyLocation =>
      'Polohu appka zjišťuje jen během šichty a souřadnice se po ověření zahazují.';

  @override
  String get busyVisible => 'Ukázat koordinátorům, kdy jsem obsazený';

  @override
  String get busyVisibleNote => 'Uvidí jen čas, ne kde ani pro koho pracujete.';

  @override
  String get signOut => 'Odhlásit';

  @override
  String get rateApp => 'Ohodnotit appku';

  @override
  String get errOffline => 'Bez připojení. Zkuste to znovu.';

  @override
  String get errInvalidPhone => 'Neplatné telefonní číslo.';

  @override
  String get errInvalidCode => 'Kód nesouhlasí.';

  @override
  String get errCodeExpired => 'Kód vypršel. Pošlete si nový.';

  @override
  String get errTooMany => 'Příliš mnoho pokusů. Zkuste to za chvíli.';

  @override
  String get errSms => 'SMS teď nejde odeslat. Zkuste to za chvíli.';

  @override
  String get errReasonRequired => 'Uveďte důvod.';

  @override
  String get errShiftChanged => 'Šichta se mezitím změnila. Obnovte seznam.';

  @override
  String get errShiftPast => 'Šichta už proběhla.';

  @override
  String get errGeneric => 'Něco se nepovedlo. Zkuste to znovu.';

  @override
  String get enRoute => 'Vyrážím';

  @override
  String get checkIn => 'Jsem na místě';

  @override
  String get checkOut => 'Odcházím';

  @override
  String get locationNote =>
      'Poloha se zjistí jen teď. Server ověří, že jste na místě, a polohu zahodí.';

  @override
  String get presenceVerified => 'Příchod ověřen';

  @override
  String get presenceUnverified =>
      'Jste mimo místo stavby. Koordinátor uvidí, že příchod není ověřený.';

  @override
  String get departureSaved => 'Odchod zaznamenán';

  @override
  String get waiting => 'Čeká na odeslání';

  @override
  String outboxPending(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count záznamů čeká na signál',
      few: '$count záznamy čekají na signál',
      one: '1 záznam čeká na signál',
    );
    return '$_temp0';
  }

  @override
  String get sendNow => 'Odeslat teď';

  @override
  String outboxRefused(String what, String why) {
    return 'Nepodařilo se odeslat ($what): $why';
  }

  @override
  String get dismiss => 'Zahodit';

  @override
  String get errLocationOff => 'Zapněte polohové služby.';

  @override
  String get errLocationDenied =>
      'Appka nemá přístup k poloze. Povolte ho v Nastavení.';

  @override
  String get errLocationTimeout =>
      'Polohu se nepodařilo zjistit. Zkuste to venku nebo u okna.';

  @override
  String get errShiftNotToday => 'Šichta není dnes.';

  @override
  String get errNotYourShift => 'Tuhle šichtu má někdo jiný.';

  @override
  String get photoBefore => 'Fotka před';

  @override
  String get photoAfter => 'Fotka po';

  @override
  String get photoProblem => 'Fotka problému';

  @override
  String get photoOther => 'Fotka';

  @override
  String photoCount(int before, int after) {
    return 'Fotky před: $before · po: $after';
  }

  @override
  String get photoNote =>
      'Fotí se jen fotoaparátem v appce. Fotky se neukládají do galerie.';

  @override
  String get errCameraDenied => 'Povolte fotoaparát v nastavení telefonu.';

  @override
  String get errCameraUnavailable => 'Fotoaparát není k dispozici.';

  @override
  String get errPhotoLost => 'Fotka se v telefonu ztratila. Vyfoťte ji znovu.';

  @override
  String get errUnsupportedMedia => 'Tohle není fotka z fotoaparátu.';

  @override
  String get errFileTooLarge => 'Fotka je moc velká.';

  @override
  String get diaryTitle => 'Zápis';

  @override
  String get diaryOpen => 'Zápis';

  @override
  String get percentAsk => 'Kolik je hotovo?';

  @override
  String percentDone(int percent) {
    return 'Hotovo $percent %';
  }

  @override
  String get recordStart => 'Nahrát poznámku';

  @override
  String get recordStop => 'Zastavit nahrávání';

  @override
  String voiceNotes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count hlasových poznámek',
      few: '$count hlasové poznámky',
      one: '1 hlasová poznámka',
      zero: 'Žádná hlasová poznámka',
    );
    return '$_temp0';
  }

  @override
  String get diaryNote => 'Poznámka';

  @override
  String get diaryMaterial => 'Materiál';

  @override
  String get closeNeeds =>
      'K uzavření jsou potřeba 2 fotky před, 2 po a kolik je hotovo.';

  @override
  String get diaryClosed => 'Zápis je uzavřený.';

  @override
  String get diaryClose => 'Uzavřít zápis';

  @override
  String get voiceLabel => 'Hlasová poznámka';

  @override
  String get errMicrophoneDenied => 'Povolte mikrofon v nastavení telefonu.';

  @override
  String get errDiaryIncomplete =>
      'K uzavření chybí fotky nebo kolik je hotovo.';

  @override
  String get errDiaryClosed => 'Zápis už je uzavřený.';

  @override
  String get save => 'Uložit';

  @override
  String get tabJobs => 'Zakázky';

  @override
  String get noJobs => 'Zatím nesledujete žádnou zakázku.';

  @override
  String get inbox => 'Oznámení';

  @override
  String get inboxEmpty => 'Žádná oznámení.';

  @override
  String get jobToday => 'Dnes';

  @override
  String get jobDiary => 'Deník';

  @override
  String get jobOutline => 'Osnova';

  @override
  String get nobodyToday => 'Dnes tu nikdo nepracuje.';

  @override
  String onSiteSince(String name, String time) {
    return '$name je na místě od $time';
  }

  @override
  String wasOnSite(String name, String from, String to) {
    return '$name: na místě $from–$to';
  }

  @override
  String onSiteFromTo(String from, String to) {
    return 'Na místě $from–$to';
  }

  @override
  String comesAt(String name, String window) {
    return '$name přijde $window';
  }

  @override
  String leftAt(String name, String time) {
    return '$name: odchod v $time';
  }

  @override
  String get arrivalUnverified => 'příchod neověřený';

  @override
  String get diaryEmpty => 'Deník je zatím prázdný.';

  @override
  String daySummary(String name, String from, String to) {
    return 'Souhrn dne: $name $from–$to';
  }

  @override
  String get newNotification => 'Nové oznámení';

  @override
  String get nodePlanned => 'Naplánováno';

  @override
  String get nodeReady => 'Připraveno';

  @override
  String get nodeInProgress => 'Probíhá';

  @override
  String get nodeDone => 'Hotovo';

  @override
  String get nodeCancelled => 'Zrušeno';

  @override
  String get tabBoard => 'Nástěnka';

  @override
  String get boardEmpty =>
      'Nástěnku vidí vlastníci a koordinátoři pracovního prostoru.';

  @override
  String get boardNoShifts => 'Dnes nejsou žádné šichty.';

  @override
  String get boardLate => 'Nepřišel ani 20 minut po začátku';

  @override
  String boardIn(String time) {
    return 'Na místě od $time';
  }

  @override
  String alertShiftLate(String member, String time) {
    return '$member: bez příchodu 20 minut po $time';
  }

  @override
  String alertPresenceUnverified(String member) {
    return '$member: příchod mimo místo stavby';
  }

  @override
  String alertMediaMatch(String member) {
    return '$member: fotka se shoduje s fotkou jiné šichty';
  }

  @override
  String alertShiftReleased(String member) {
    return '$member uvolnil šichtu';
  }

  @override
  String alertShiftDeclined(String member) {
    return '$member odmítl šichtu';
  }

  @override
  String get markRead => 'Označit jako přečtené';

  @override
  String get myName => 'Vaše jméno';

  @override
  String get myNameNote =>
      'Uvidí ho koordinátor a zákazník místo vašeho čísla.';

  @override
  String get nameSaved => 'Jméno je uložené.';

  @override
  String get errInvalidName => 'Jméno je prázdné nebo moc dlouhé.';

  @override
  String get phoneOrEmail => 'E-mail nebo telefon';

  @override
  String get errInvalidEmail => 'Neplatná e-mailová adresa.';

  @override
  String get errEmail => 'E-mail teď nejde odeslat. Zkuste to za chvíli.';

  @override
  String get errPhoneOrEmail => 'Zadejte e-mail nebo telefon.';
}
