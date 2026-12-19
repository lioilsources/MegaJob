import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' show GlobalMaterialLocalizations;
import 'package:intl/intl.dart' as intl;

import 'app_localizations_cs.dart';
import 'app_localizations_en.dart';
import 'app_localizations_uk.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'gen/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegates.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        ...GlobalMaterialLocalizations.delegates,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('cs'),
    Locale('en'),
    Locale('uk'),
  ];

  /// No description provided for @appName.
  ///
  /// In cs, this message translates to:
  /// **'MegaJob'**
  String get appName;

  /// No description provided for @loginIntro.
  ///
  /// In cs, this message translates to:
  /// **'Přihlaste se e-mailem nebo telefonem, na který vám přišla pozvánka.'**
  String get loginIntro;

  /// No description provided for @phone.
  ///
  /// In cs, this message translates to:
  /// **'Telefon'**
  String get phone;

  /// No description provided for @sendCode.
  ///
  /// In cs, this message translates to:
  /// **'Poslat kód'**
  String get sendCode;

  /// No description provided for @codeSent.
  ///
  /// In cs, this message translates to:
  /// **'Kód jsme poslali na {phone}.'**
  String codeSent(String phone);

  /// No description provided for @code.
  ///
  /// In cs, this message translates to:
  /// **'Kód ze zprávy'**
  String get code;

  /// No description provided for @signIn.
  ///
  /// In cs, this message translates to:
  /// **'Přihlásit'**
  String get signIn;

  /// No description provided for @otherNumber.
  ///
  /// In cs, this message translates to:
  /// **'Jiný e-mail nebo číslo'**
  String get otherNumber;

  /// No description provided for @tabToday.
  ///
  /// In cs, this message translates to:
  /// **'Dnes'**
  String get tabToday;

  /// No description provided for @tabCalendar.
  ///
  /// In cs, this message translates to:
  /// **'Kalendář'**
  String get tabCalendar;

  /// No description provided for @tabMe.
  ///
  /// In cs, this message translates to:
  /// **'Já'**
  String get tabMe;

  /// No description provided for @noShifts.
  ///
  /// In cs, this message translates to:
  /// **'Zatím žádné šichty. Až vám koordinátor nějakou nabídne, uvidíte ji tady.'**
  String get noShifts;

  /// No description provided for @offers.
  ///
  /// In cs, this message translates to:
  /// **'{count, plural, =1{1 nabídka} few{{count} nabídky} other{{count} nabídek}}'**
  String offers(int count);

  /// No description provided for @statusOffered.
  ///
  /// In cs, this message translates to:
  /// **'Nabídka'**
  String get statusOffered;

  /// No description provided for @statusHeld.
  ///
  /// In cs, this message translates to:
  /// **'Předběžně'**
  String get statusHeld;

  /// No description provided for @statusFirm.
  ///
  /// In cs, this message translates to:
  /// **'Potvrzeno'**
  String get statusFirm;

  /// No description provided for @statusEnRoute.
  ///
  /// In cs, this message translates to:
  /// **'Na cestě'**
  String get statusEnRoute;

  /// No description provided for @statusCheckedIn.
  ///
  /// In cs, this message translates to:
  /// **'Na místě'**
  String get statusCheckedIn;

  /// No description provided for @statusCheckedOut.
  ///
  /// In cs, this message translates to:
  /// **'Hotovo'**
  String get statusCheckedOut;

  /// No description provided for @statusDeclined.
  ///
  /// In cs, this message translates to:
  /// **'Odmítnuto'**
  String get statusDeclined;

  /// No description provided for @statusReleased.
  ///
  /// In cs, this message translates to:
  /// **'Uvolněno'**
  String get statusReleased;

  /// No description provided for @statusNoShow.
  ///
  /// In cs, this message translates to:
  /// **'Nedorazil'**
  String get statusNoShow;

  /// No description provided for @statusCancelled.
  ///
  /// In cs, this message translates to:
  /// **'Zrušeno'**
  String get statusCancelled;

  /// No description provided for @addressAfterAccept.
  ///
  /// In cs, this message translates to:
  /// **'Přesnou adresu uvidíte po přijetí.'**
  String get addressAfterAccept;

  /// No description provided for @access.
  ///
  /// In cs, this message translates to:
  /// **'Přístup: {note}'**
  String access(String note);

  /// No description provided for @locksAt.
  ///
  /// In cs, this message translates to:
  /// **'Závazné od {when}. Do té doby můžete uvolnit jedním klepnutím.'**
  String locksAt(String when);

  /// No description provided for @firmNote.
  ///
  /// In cs, this message translates to:
  /// **'Šichta je závazná. Uvolnit ji jde jen s důvodem.'**
  String get firmNote;

  /// No description provided for @accept.
  ///
  /// In cs, this message translates to:
  /// **'Beru'**
  String get accept;

  /// No description provided for @decline.
  ///
  /// In cs, this message translates to:
  /// **'Nemůžu'**
  String get decline;

  /// No description provided for @declineNote.
  ///
  /// In cs, this message translates to:
  /// **'Odmítnutí nemá žádný dopad.'**
  String get declineNote;

  /// No description provided for @release.
  ///
  /// In cs, this message translates to:
  /// **'Uvolnit'**
  String get release;

  /// No description provided for @releaseFirmTitle.
  ///
  /// In cs, this message translates to:
  /// **'Uvolnit potvrzenou šichtu'**
  String get releaseFirmTitle;

  /// No description provided for @releaseFirmBody.
  ///
  /// In cs, this message translates to:
  /// **'Koordinátor bude hledat náhradu. Napište proč.'**
  String get releaseFirmBody;

  /// No description provided for @back.
  ///
  /// In cs, this message translates to:
  /// **'Zpět'**
  String get back;

  /// No description provided for @previousWeek.
  ///
  /// In cs, this message translates to:
  /// **'Předchozí týden'**
  String get previousWeek;

  /// No description provided for @nextWeek.
  ///
  /// In cs, this message translates to:
  /// **'Další týden'**
  String get nextWeek;

  /// No description provided for @weekOf.
  ///
  /// In cs, this message translates to:
  /// **'Týden od {day}'**
  String weekOf(String day);

  /// No description provided for @free.
  ///
  /// In cs, this message translates to:
  /// **'volno'**
  String get free;

  /// No description provided for @privacy.
  ///
  /// In cs, this message translates to:
  /// **'Soukromí'**
  String get privacy;

  /// No description provided for @privacyLocation.
  ///
  /// In cs, this message translates to:
  /// **'Polohu appka zjišťuje jen během šichty a souřadnice se po ověření zahazují.'**
  String get privacyLocation;

  /// No description provided for @busyVisible.
  ///
  /// In cs, this message translates to:
  /// **'Ukázat koordinátorům, kdy jsem obsazený'**
  String get busyVisible;

  /// No description provided for @busyVisibleNote.
  ///
  /// In cs, this message translates to:
  /// **'Uvidí jen čas, ne kde ani pro koho pracujete.'**
  String get busyVisibleNote;

  /// No description provided for @signOut.
  ///
  /// In cs, this message translates to:
  /// **'Odhlásit'**
  String get signOut;

  /// No description provided for @rateApp.
  ///
  /// In cs, this message translates to:
  /// **'Ohodnotit appku'**
  String get rateApp;

  /// No description provided for @errOffline.
  ///
  /// In cs, this message translates to:
  /// **'Bez připojení. Zkuste to znovu.'**
  String get errOffline;

  /// No description provided for @errInvalidPhone.
  ///
  /// In cs, this message translates to:
  /// **'Neplatné telefonní číslo.'**
  String get errInvalidPhone;

  /// No description provided for @errInvalidCode.
  ///
  /// In cs, this message translates to:
  /// **'Kód nesouhlasí.'**
  String get errInvalidCode;

  /// No description provided for @errCodeExpired.
  ///
  /// In cs, this message translates to:
  /// **'Kód vypršel. Pošlete si nový.'**
  String get errCodeExpired;

  /// No description provided for @errTooMany.
  ///
  /// In cs, this message translates to:
  /// **'Příliš mnoho pokusů. Zkuste to za chvíli.'**
  String get errTooMany;

  /// No description provided for @errSms.
  ///
  /// In cs, this message translates to:
  /// **'SMS teď nejde odeslat. Zkuste to za chvíli.'**
  String get errSms;

  /// No description provided for @errReasonRequired.
  ///
  /// In cs, this message translates to:
  /// **'Uveďte důvod.'**
  String get errReasonRequired;

  /// No description provided for @errShiftChanged.
  ///
  /// In cs, this message translates to:
  /// **'Šichta se mezitím změnila. Obnovte seznam.'**
  String get errShiftChanged;

  /// No description provided for @errShiftPast.
  ///
  /// In cs, this message translates to:
  /// **'Šichta už proběhla.'**
  String get errShiftPast;

  /// No description provided for @errGeneric.
  ///
  /// In cs, this message translates to:
  /// **'Něco se nepovedlo. Zkuste to znovu.'**
  String get errGeneric;

  /// No description provided for @enRoute.
  ///
  /// In cs, this message translates to:
  /// **'Vyrážím'**
  String get enRoute;

  /// No description provided for @checkIn.
  ///
  /// In cs, this message translates to:
  /// **'Jsem na místě'**
  String get checkIn;

  /// No description provided for @checkOut.
  ///
  /// In cs, this message translates to:
  /// **'Odcházím'**
  String get checkOut;

  /// No description provided for @locationNote.
  ///
  /// In cs, this message translates to:
  /// **'Poloha se zjistí jen teď. Server ověří, že jste na místě, a polohu zahodí.'**
  String get locationNote;

  /// No description provided for @presenceVerified.
  ///
  /// In cs, this message translates to:
  /// **'Příchod ověřen'**
  String get presenceVerified;

  /// No description provided for @presenceUnverified.
  ///
  /// In cs, this message translates to:
  /// **'Jste mimo místo stavby. Koordinátor uvidí, že příchod není ověřený.'**
  String get presenceUnverified;

  /// No description provided for @departureSaved.
  ///
  /// In cs, this message translates to:
  /// **'Odchod zaznamenán'**
  String get departureSaved;

  /// No description provided for @waiting.
  ///
  /// In cs, this message translates to:
  /// **'Čeká na odeslání'**
  String get waiting;

  /// No description provided for @outboxPending.
  ///
  /// In cs, this message translates to:
  /// **'{count, plural, =1{1 záznam čeká na signál} few{{count} záznamy čekají na signál} other{{count} záznamů čeká na signál}}'**
  String outboxPending(int count);

  /// No description provided for @sendNow.
  ///
  /// In cs, this message translates to:
  /// **'Odeslat teď'**
  String get sendNow;

  /// No description provided for @outboxRefused.
  ///
  /// In cs, this message translates to:
  /// **'Nepodařilo se odeslat ({what}): {why}'**
  String outboxRefused(String what, String why);

  /// No description provided for @dismiss.
  ///
  /// In cs, this message translates to:
  /// **'Zahodit'**
  String get dismiss;

  /// No description provided for @errLocationOff.
  ///
  /// In cs, this message translates to:
  /// **'Zapněte polohové služby.'**
  String get errLocationOff;

  /// No description provided for @errLocationDenied.
  ///
  /// In cs, this message translates to:
  /// **'Appka nemá přístup k poloze. Povolte ho v Nastavení.'**
  String get errLocationDenied;

  /// No description provided for @errLocationTimeout.
  ///
  /// In cs, this message translates to:
  /// **'Polohu se nepodařilo zjistit. Zkuste to venku nebo u okna.'**
  String get errLocationTimeout;

  /// No description provided for @errShiftNotToday.
  ///
  /// In cs, this message translates to:
  /// **'Šichta není dnes.'**
  String get errShiftNotToday;

  /// No description provided for @errNotYourShift.
  ///
  /// In cs, this message translates to:
  /// **'Tuhle šichtu má někdo jiný.'**
  String get errNotYourShift;

  /// No description provided for @photoBefore.
  ///
  /// In cs, this message translates to:
  /// **'Fotka před'**
  String get photoBefore;

  /// No description provided for @photoAfter.
  ///
  /// In cs, this message translates to:
  /// **'Fotka po'**
  String get photoAfter;

  /// No description provided for @photoProblem.
  ///
  /// In cs, this message translates to:
  /// **'Fotka problému'**
  String get photoProblem;

  /// No description provided for @photoOther.
  ///
  /// In cs, this message translates to:
  /// **'Fotka'**
  String get photoOther;

  /// No description provided for @photoCount.
  ///
  /// In cs, this message translates to:
  /// **'Fotky před: {before} · po: {after}'**
  String photoCount(int before, int after);

  /// No description provided for @photoNote.
  ///
  /// In cs, this message translates to:
  /// **'Fotí se jen fotoaparátem v appce. Fotky se neukládají do galerie.'**
  String get photoNote;

  /// No description provided for @errCameraDenied.
  ///
  /// In cs, this message translates to:
  /// **'Povolte fotoaparát v nastavení telefonu.'**
  String get errCameraDenied;

  /// No description provided for @errCameraUnavailable.
  ///
  /// In cs, this message translates to:
  /// **'Fotoaparát není k dispozici.'**
  String get errCameraUnavailable;

  /// No description provided for @errPhotoLost.
  ///
  /// In cs, this message translates to:
  /// **'Fotka se v telefonu ztratila. Vyfoťte ji znovu.'**
  String get errPhotoLost;

  /// No description provided for @errUnsupportedMedia.
  ///
  /// In cs, this message translates to:
  /// **'Tohle není fotka z fotoaparátu.'**
  String get errUnsupportedMedia;

  /// No description provided for @errFileTooLarge.
  ///
  /// In cs, this message translates to:
  /// **'Fotka je moc velká.'**
  String get errFileTooLarge;

  /// No description provided for @diaryTitle.
  ///
  /// In cs, this message translates to:
  /// **'Zápis'**
  String get diaryTitle;

  /// No description provided for @diaryOpen.
  ///
  /// In cs, this message translates to:
  /// **'Zápis'**
  String get diaryOpen;

  /// No description provided for @percentAsk.
  ///
  /// In cs, this message translates to:
  /// **'Kolik je hotovo?'**
  String get percentAsk;

  /// No description provided for @percentDone.
  ///
  /// In cs, this message translates to:
  /// **'Hotovo {percent} %'**
  String percentDone(int percent);

  /// No description provided for @recordStart.
  ///
  /// In cs, this message translates to:
  /// **'Nahrát poznámku'**
  String get recordStart;

  /// No description provided for @recordStop.
  ///
  /// In cs, this message translates to:
  /// **'Zastavit nahrávání'**
  String get recordStop;

  /// No description provided for @voiceNotes.
  ///
  /// In cs, this message translates to:
  /// **'{count, plural, =0{Žádná hlasová poznámka} =1{1 hlasová poznámka} few{{count} hlasové poznámky} other{{count} hlasových poznámek}}'**
  String voiceNotes(int count);

  /// No description provided for @diaryNote.
  ///
  /// In cs, this message translates to:
  /// **'Poznámka'**
  String get diaryNote;

  /// No description provided for @diaryMaterial.
  ///
  /// In cs, this message translates to:
  /// **'Materiál'**
  String get diaryMaterial;

  /// No description provided for @closeNeeds.
  ///
  /// In cs, this message translates to:
  /// **'K uzavření jsou potřeba 2 fotky před, 2 po a kolik je hotovo.'**
  String get closeNeeds;

  /// No description provided for @diaryClosed.
  ///
  /// In cs, this message translates to:
  /// **'Zápis je uzavřený.'**
  String get diaryClosed;

  /// No description provided for @diaryClose.
  ///
  /// In cs, this message translates to:
  /// **'Uzavřít zápis'**
  String get diaryClose;

  /// No description provided for @voiceLabel.
  ///
  /// In cs, this message translates to:
  /// **'Hlasová poznámka'**
  String get voiceLabel;

  /// No description provided for @errMicrophoneDenied.
  ///
  /// In cs, this message translates to:
  /// **'Povolte mikrofon v nastavení telefonu.'**
  String get errMicrophoneDenied;

  /// No description provided for @errDiaryIncomplete.
  ///
  /// In cs, this message translates to:
  /// **'K uzavření chybí fotky nebo kolik je hotovo.'**
  String get errDiaryIncomplete;

  /// No description provided for @errDiaryClosed.
  ///
  /// In cs, this message translates to:
  /// **'Zápis už je uzavřený.'**
  String get errDiaryClosed;

  /// No description provided for @save.
  ///
  /// In cs, this message translates to:
  /// **'Uložit'**
  String get save;

  /// No description provided for @tabJobs.
  ///
  /// In cs, this message translates to:
  /// **'Zakázky'**
  String get tabJobs;

  /// No description provided for @noJobs.
  ///
  /// In cs, this message translates to:
  /// **'Zatím nesledujete žádnou zakázku.'**
  String get noJobs;

  /// No description provided for @inbox.
  ///
  /// In cs, this message translates to:
  /// **'Oznámení'**
  String get inbox;

  /// No description provided for @inboxEmpty.
  ///
  /// In cs, this message translates to:
  /// **'Žádná oznámení.'**
  String get inboxEmpty;

  /// No description provided for @jobToday.
  ///
  /// In cs, this message translates to:
  /// **'Dnes'**
  String get jobToday;

  /// No description provided for @jobDiary.
  ///
  /// In cs, this message translates to:
  /// **'Deník'**
  String get jobDiary;

  /// No description provided for @jobOutline.
  ///
  /// In cs, this message translates to:
  /// **'Osnova'**
  String get jobOutline;

  /// No description provided for @nobodyToday.
  ///
  /// In cs, this message translates to:
  /// **'Dnes tu nikdo nepracuje.'**
  String get nobodyToday;

  /// No description provided for @onSiteSince.
  ///
  /// In cs, this message translates to:
  /// **'{name} je na místě od {time}'**
  String onSiteSince(String name, String time);

  /// No description provided for @wasOnSite.
  ///
  /// In cs, this message translates to:
  /// **'{name}: na místě {from}–{to}'**
  String wasOnSite(String name, String from, String to);

  /// No description provided for @onSiteFromTo.
  ///
  /// In cs, this message translates to:
  /// **'Na místě {from}–{to}'**
  String onSiteFromTo(String from, String to);

  /// No description provided for @comesAt.
  ///
  /// In cs, this message translates to:
  /// **'{name} přijde {window}'**
  String comesAt(String name, String window);

  /// No description provided for @leftAt.
  ///
  /// In cs, this message translates to:
  /// **'{name}: odchod v {time}'**
  String leftAt(String name, String time);

  /// No description provided for @arrivalUnverified.
  ///
  /// In cs, this message translates to:
  /// **'příchod neověřený'**
  String get arrivalUnverified;

  /// No description provided for @diaryEmpty.
  ///
  /// In cs, this message translates to:
  /// **'Deník je zatím prázdný.'**
  String get diaryEmpty;

  /// No description provided for @daySummary.
  ///
  /// In cs, this message translates to:
  /// **'Souhrn dne: {name} {from}–{to}'**
  String daySummary(String name, String from, String to);

  /// No description provided for @newNotification.
  ///
  /// In cs, this message translates to:
  /// **'Nové oznámení'**
  String get newNotification;

  /// No description provided for @nodePlanned.
  ///
  /// In cs, this message translates to:
  /// **'Naplánováno'**
  String get nodePlanned;

  /// No description provided for @nodeReady.
  ///
  /// In cs, this message translates to:
  /// **'Připraveno'**
  String get nodeReady;

  /// No description provided for @nodeInProgress.
  ///
  /// In cs, this message translates to:
  /// **'Probíhá'**
  String get nodeInProgress;

  /// No description provided for @nodeDone.
  ///
  /// In cs, this message translates to:
  /// **'Hotovo'**
  String get nodeDone;

  /// No description provided for @nodeCancelled.
  ///
  /// In cs, this message translates to:
  /// **'Zrušeno'**
  String get nodeCancelled;

  /// No description provided for @tabBoard.
  ///
  /// In cs, this message translates to:
  /// **'Nástěnka'**
  String get tabBoard;

  /// No description provided for @boardEmpty.
  ///
  /// In cs, this message translates to:
  /// **'Nástěnku vidí vlastníci a koordinátoři pracovního prostoru.'**
  String get boardEmpty;

  /// No description provided for @boardNoShifts.
  ///
  /// In cs, this message translates to:
  /// **'Dnes nejsou žádné šichty.'**
  String get boardNoShifts;

  /// No description provided for @boardLate.
  ///
  /// In cs, this message translates to:
  /// **'Nepřišel ani 20 minut po začátku'**
  String get boardLate;

  /// No description provided for @boardIn.
  ///
  /// In cs, this message translates to:
  /// **'Na místě od {time}'**
  String boardIn(String time);

  /// No description provided for @alertShiftLate.
  ///
  /// In cs, this message translates to:
  /// **'{member}: bez příchodu 20 minut po {time}'**
  String alertShiftLate(String member, String time);

  /// No description provided for @alertPresenceUnverified.
  ///
  /// In cs, this message translates to:
  /// **'{member}: příchod mimo místo stavby'**
  String alertPresenceUnverified(String member);

  /// No description provided for @alertMediaMatch.
  ///
  /// In cs, this message translates to:
  /// **'{member}: fotka se shoduje s fotkou jiné šichty'**
  String alertMediaMatch(String member);

  /// No description provided for @alertShiftReleased.
  ///
  /// In cs, this message translates to:
  /// **'{member} uvolnil šichtu'**
  String alertShiftReleased(String member);

  /// No description provided for @alertShiftDeclined.
  ///
  /// In cs, this message translates to:
  /// **'{member} odmítl šichtu'**
  String alertShiftDeclined(String member);

  /// No description provided for @markRead.
  ///
  /// In cs, this message translates to:
  /// **'Označit jako přečtené'**
  String get markRead;

  /// No description provided for @myName.
  ///
  /// In cs, this message translates to:
  /// **'Vaše jméno'**
  String get myName;

  /// No description provided for @myNameNote.
  ///
  /// In cs, this message translates to:
  /// **'Uvidí ho koordinátor a zákazník místo vašeho čísla.'**
  String get myNameNote;

  /// No description provided for @nameSaved.
  ///
  /// In cs, this message translates to:
  /// **'Jméno je uložené.'**
  String get nameSaved;

  /// No description provided for @errInvalidName.
  ///
  /// In cs, this message translates to:
  /// **'Jméno je prázdné nebo moc dlouhé.'**
  String get errInvalidName;

  /// No description provided for @phoneOrEmail.
  ///
  /// In cs, this message translates to:
  /// **'E-mail nebo telefon'**
  String get phoneOrEmail;

  /// No description provided for @errInvalidEmail.
  ///
  /// In cs, this message translates to:
  /// **'Neplatná e-mailová adresa.'**
  String get errInvalidEmail;

  /// No description provided for @errEmail.
  ///
  /// In cs, this message translates to:
  /// **'E-mail teď nejde odeslat. Zkuste to za chvíli.'**
  String get errEmail;

  /// No description provided for @errPhoneOrEmail.
  ///
  /// In cs, this message translates to:
  /// **'Zadejte e-mail nebo telefon.'**
  String get errPhoneOrEmail;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['cs', 'en', 'uk'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'cs':
      return AppLocalizationsCs();
    case 'en':
      return AppLocalizationsEn();
    case 'uk':
      return AppLocalizationsUk();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
