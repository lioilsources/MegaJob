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
      'Sign in with the e-mail or phone number your invitation came to.';

  @override
  String get phone => 'Phone';

  @override
  String get sendCode => 'Send code';

  @override
  String codeSent(String phone) {
    return 'We sent a code to $phone.';
  }

  @override
  String get code => 'Code from the message';

  @override
  String get signIn => 'Sign in';

  @override
  String get otherNumber => 'Another e-mail or number';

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
  String get rateApp => 'Rate the app';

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

  @override
  String get enRoute => 'On my way';

  @override
  String get checkIn => 'I\'m on site';

  @override
  String get checkOut => 'Leaving';

  @override
  String get locationNote =>
      'Your location is read only now. The server checks that you are on site and discards it.';

  @override
  String get presenceVerified => 'Arrival verified';

  @override
  String get presenceUnverified =>
      'You are away from the site. The coordinator will see the arrival as not verified.';

  @override
  String get departureSaved => 'Departure recorded';

  @override
  String get waiting => 'Waiting to be sent';

  @override
  String outboxPending(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count records wait for signal',
      one: '1 record waits for signal',
    );
    return '$_temp0';
  }

  @override
  String get sendNow => 'Send now';

  @override
  String outboxRefused(String what, String why) {
    return 'Could not send ($what): $why';
  }

  @override
  String get dismiss => 'Dismiss';

  @override
  String get errLocationOff => 'Turn on location services.';

  @override
  String get errLocationDenied =>
      'The app has no access to your location. Allow it in Settings.';

  @override
  String get errLocationTimeout =>
      'Could not get a location. Try outside or near a window.';

  @override
  String get errShiftNotToday => 'This shift is not today.';

  @override
  String get errNotYourShift => 'Someone else has this shift.';

  @override
  String get photoBefore => 'Photo before';

  @override
  String get photoAfter => 'Photo after';

  @override
  String get photoProblem => 'Photo of a problem';

  @override
  String get photoOther => 'Photo';

  @override
  String photoCount(int before, int after) {
    return 'Photos before: $before · after: $after';
  }

  @override
  String get photoNote =>
      'Photos are taken only with the app\'s camera. They are not saved to the gallery.';

  @override
  String get errCameraDenied => 'Allow the camera in the phone\'s settings.';

  @override
  String get errCameraUnavailable => 'The camera is not available.';

  @override
  String get errPhotoLost =>
      'The photo was lost on the phone. Please take it again.';

  @override
  String get errUnsupportedMedia => 'This is not a photo from the camera.';

  @override
  String get errFileTooLarge => 'The photo is too large.';

  @override
  String get diaryTitle => 'Diary entry';

  @override
  String get diaryOpen => 'Diary entry';

  @override
  String get percentAsk => 'How much is done?';

  @override
  String percentDone(int percent) {
    return '$percent % done';
  }

  @override
  String get recordStart => 'Record a note';

  @override
  String get recordStop => 'Stop recording';

  @override
  String voiceNotes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count voice notes',
      one: '1 voice note',
      zero: 'No voice notes',
    );
    return '$_temp0';
  }

  @override
  String get diaryNote => 'Note';

  @override
  String get diaryMaterial => 'Material';

  @override
  String get closeNeeds =>
      'To close it you need 2 photos before, 2 after and how much is done.';

  @override
  String get diaryClosed => 'The entry is closed.';

  @override
  String get diaryClose => 'Close the entry';

  @override
  String get voiceLabel => 'Voice note';

  @override
  String get errMicrophoneDenied =>
      'Allow the microphone in the phone\'s settings.';

  @override
  String get errDiaryIncomplete => 'Photos or the percent done are missing.';

  @override
  String get errDiaryClosed => 'The entry is already closed.';

  @override
  String get save => 'Save';

  @override
  String get tabJobs => 'Jobs';

  @override
  String get noJobs => 'You don\'t follow any job yet.';

  @override
  String get inbox => 'Notifications';

  @override
  String get inboxEmpty => 'No notifications.';

  @override
  String get jobToday => 'Today';

  @override
  String get jobDiary => 'Diary';

  @override
  String get jobOutline => 'Outline';

  @override
  String get nobodyToday => 'Nobody works here today.';

  @override
  String onSiteSince(String name, String time) {
    return '$name on site since $time';
  }

  @override
  String wasOnSite(String name, String from, String to) {
    return '$name: on site $from–$to';
  }

  @override
  String onSiteFromTo(String from, String to) {
    return 'On site $from–$to';
  }

  @override
  String comesAt(String name, String window) {
    return '$name comes $window';
  }

  @override
  String leftAt(String name, String time) {
    return '$name: left at $time';
  }

  @override
  String get arrivalUnverified => 'arrival not verified';

  @override
  String get diaryEmpty => 'The diary is empty so far.';

  @override
  String daySummary(String name, String from, String to) {
    return 'Summary of the day: $name $from–$to';
  }

  @override
  String get newNotification => 'New notification';

  @override
  String get nodePlanned => 'Planned';

  @override
  String get nodeReady => 'Ready';

  @override
  String get nodeInProgress => 'In progress';

  @override
  String get nodeDone => 'Done';

  @override
  String get nodeCancelled => 'Cancelled';

  @override
  String get tabBoard => 'Board';

  @override
  String get boardEmpty =>
      'The board is for owners and coordinators of a workspace.';

  @override
  String get boardNoShifts => 'No shifts today.';

  @override
  String get boardLate => 'Not arrived 20 minutes after the start';

  @override
  String boardIn(String time) {
    return 'On site since $time';
  }

  @override
  String alertShiftLate(String member, String time) {
    return '$member: no arrival 20 minutes after $time';
  }

  @override
  String alertPresenceUnverified(String member) {
    return '$member: arrival away from the site';
  }

  @override
  String alertMediaMatch(String member) {
    return '$member: a photo matches one of another shift';
  }

  @override
  String alertShiftReleased(String member) {
    return '$member released the shift';
  }

  @override
  String alertShiftDeclined(String member) {
    return '$member declined the shift';
  }

  @override
  String get markRead => 'Mark as read';

  @override
  String get myName => 'Your name';

  @override
  String get myNameNote =>
      'Coordinators and customers see it instead of your number.';

  @override
  String get nameSaved => 'Name saved.';

  @override
  String get errInvalidName => 'The name is empty or too long.';

  @override
  String get phoneOrEmail => 'E-mail or phone';

  @override
  String get errInvalidEmail => 'Invalid e-mail address.';

  @override
  String get errEmail => 'E-mail cannot be sent right now. Try again shortly.';

  @override
  String get errPhoneOrEmail => 'Enter your e-mail or phone number.';
}
