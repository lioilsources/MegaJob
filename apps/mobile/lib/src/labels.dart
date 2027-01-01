import 'package:material_ui/material_ui.dart';
import 'package:megajob_api/api.dart' as api;

import '../l10n/gen/app_localizations.dart';
import 'app.dart';
import 'camera.dart';
import 'locator.dart';
import 'outbox.dart';
import 'recorder.dart';
import 'repository.dart';

String statusLabel(AppLocalizations t, api.ShiftStatus s) => switch (s.value) {
      'offered' => t.statusOffered,
      'held' => t.statusHeld,
      'firm' => t.statusFirm,
      'en_route' => t.statusEnRoute,
      'checked_in' => t.statusCheckedIn,
      'checked_out' => t.statusCheckedOut,
      'declined' => t.statusDeclined,
      'released' => t.statusReleased,
      'no_show' => t.statusNoShow,
      _ => t.statusCancelled,
    };

Color statusColor(api.ShiftStatus s) => switch (s.value) {
      'firm' || 'checked_in' || 'checked_out' => Palette.ok,
      'offered' => Palette.primary,
      'declined' || 'released' || 'no_show' => Palette.warn,
      _ => Palette.muted,
    };

String errorText(AppLocalizations t, Object e) => codeText(
    t,
    switch (e) {
      LocationError(:final code) || CameraError(:final code) || RecorderError(:final code) => code,
      _ => AppError.from(e).code,
    });

String codeText(AppLocalizations t, String code) => switch (code) {
      'offline' => t.errOffline,
      // The app asks for an e-mail address only; whatever was typed without
      // an @ reaches the api as a phone number.
      'invalid_phone' || 'invalid_email' => t.errInvalidEmail,
      'phone_or_email' => t.errPhoneOrEmail,
      'email_unavailable' => t.errEmail,
      'invalid_name' => t.errInvalidName,
      'invalid_code' => t.errInvalidCode,
      'code_expired' => t.errCodeExpired,
      'too_many_attempts' || 'too_many_codes' || 'resend_too_soon' => t.errTooMany,
      'reason_required' => t.errReasonRequired,
      'shift_not_offered' || 'shift_not_taken' => t.errShiftChanged,
      'shift_past' => t.errShiftPast,
      'not_found' => t.errShiftChanged,
      'shift_not_today' => t.errShiftNotToday,
      'not_your_shift' => t.errNotYourShift,
      'location_off' => t.errLocationOff,
      'location_denied' => t.errLocationDenied,
      'location_timeout' => t.errLocationTimeout,
      'camera_denied' => t.errCameraDenied,
      'camera_unavailable' => t.errCameraUnavailable,
      'photo_lost' => t.errPhotoLost,
      'unsupported_media' => t.errUnsupportedMedia,
      'file_too_large' => t.errFileTooLarge,
      'microphone_denied' => t.errMicrophoneDenied,
      'diary_incomplete' => t.errDiaryIncomplete,
      'diary_closed' => t.errDiaryClosed,
      _ => t.errGeneric,
    };

/// "Fri, Dec 4" in the app's language (MaterialLocalizations, no strings here).
String dayLabel(BuildContext context, DateTime d) => MaterialLocalizations.of(context).formatMediumDate(d);

String presenceLabel(AppLocalizations t, api.PresenceKind k) => switch (k.value) {
      'en_route' => t.enRoute,
      'check_in' => t.checkIn,
      _ => t.checkOut,
    };

String photoLabel(AppLocalizations t, api.MediaKind k) => switch (k.value) {
      'before' => t.photoBefore,
      'after' => t.photoAfter,
      'problem' => t.photoProblem,
      _ => t.photoOther,
    };

/// What a queued item is, for the queue banner.
String itemLabel(AppLocalizations t, OutboxItem e) => switch (e) {
      OutboxItem(:final mediaKind?) => photoLabel(t, mediaKind),
      OutboxItem(:final kind?) => presenceLabel(t, kind),
      OutboxItem(voice: true) => t.voiceLabel,
      _ => t.diaryTitle,
    };

String nodeStatusLabel(AppLocalizations t, api.NodeStatus s) => switch (s.value) {
      'ready' => t.nodeReady,
      'in_progress' => t.nodeInProgress,
      'done' => t.nodeDone,
      'cancelled' => t.nodeCancelled,
      _ => t.nodePlanned,
    };
