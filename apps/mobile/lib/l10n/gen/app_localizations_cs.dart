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
      'Přihlaste se telefonním číslem, na které vám přišla pozvánka.';

  @override
  String get phone => 'Telefon';

  @override
  String get sendCode => 'Poslat kód';

  @override
  String codeSent(String phone) {
    return 'Kód jsme poslali na $phone.';
  }

  @override
  String get code => 'Kód z SMS';

  @override
  String get signIn => 'Přihlásit';

  @override
  String get otherNumber => 'Jiné číslo';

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
}
