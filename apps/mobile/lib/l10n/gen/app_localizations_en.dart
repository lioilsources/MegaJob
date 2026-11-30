// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appName => 'MegaJob';

  @override
  String get loginIntro =>
      'Sign in with the phone number your invitation came to.';

  @override
  String get phone => 'Phone';

  @override
  String get sendCode => 'Send code';

  @override
  String codeSent(String phone) {
    return 'We sent a code to $phone.';
  }

  @override
  String get code => 'Code from the SMS';

  @override
  String get signIn => 'Sign in';

  @override
  String get otherNumber => 'Another number';

  @override
  String get tabToday => 'Today';

  @override
  String get tabCalendar => 'Calendar';

  @override
  String get tabMe => 'Me';

  @override
  String get noShifts =>
      'No shifts yet. When a coordinator offers one, it shows here.';

  @override
  String offers(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count offers',
      one: '1 offer',
    );
    return '$_temp0';
  }

  @override
  String get statusOffered => 'Offer';

  @override
  String get statusHeld => 'Tentative';

  @override
  String get statusFirm => 'Confirmed';

  @override
  String get statusEnRoute => 'On the way';

  @override
  String get statusCheckedIn => 'On site';

  @override
  String get statusCheckedOut => 'Done';

  @override
  String get statusDeclined => 'Declined';

  @override
  String get statusReleased => 'Released';

  @override
  String get statusNoShow => 'No show';

  @override
  String get statusCancelled => 'Cancelled';

  @override
  String get addressAfterAccept => 'You see the exact address once you accept.';

  @override
  String access(String note) {
    return 'Access: $note';
  }

  @override
  String locksAt(String when) {
    return 'Binding from $when. Until then you can release it with one tap.';
  }

  @override
  String get firmNote =>
      'The shift is binding. You can release it only with a reason.';

  @override
  String get accept => 'I\'ll take it';

  @override
  String get decline => 'I can\'t';

  @override
  String get declineNote => 'Declining has no consequences.';

  @override
  String get release => 'Release';

  @override
  String get releaseFirmTitle => 'Release a confirmed shift';

  @override
  String get releaseFirmBody =>
      'The coordinator will look for a replacement. Say why.';

  @override
  String get back => 'Back';

  @override
  String get previousWeek => 'Previous week';

  @override
  String get nextWeek => 'Next week';

  @override
  String weekOf(String day) {
    return 'Week of $day';
  }

  @override
  String get free => 'free';

  @override
  String get privacy => 'Privacy';

  @override
  String get privacyLocation =>
      'The app checks your location only during a shift; coordinates are dropped after the check.';

  @override
  String get busyVisible => 'Show coordinators when I\'m busy';

  @override
  String get busyVisibleNote =>
      'They see only the time, not where or for whom you work.';

  @override
  String get signOut => 'Sign out';

  @override
  String get errOffline => 'No connection. Try again.';

  @override
  String get errInvalidPhone => 'Invalid phone number.';

  @override
  String get errInvalidCode => 'The code does not match.';

  @override
  String get errCodeExpired => 'The code expired. Request a new one.';

  @override
  String get errTooMany => 'Too many attempts. Try again shortly.';

  @override
  String get errSms => 'SMS cannot be sent right now. Try again shortly.';

  @override
  String get errReasonRequired => 'Give a reason.';

  @override
  String get errShiftChanged =>
      'The shift changed meanwhile. Refresh the list.';

  @override
  String get errShiftPast => 'The shift is over.';

  @override
  String get errGeneric => 'Something went wrong. Please try again.';
}
