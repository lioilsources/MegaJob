import 'package:material_ui/material_ui.dart';
import 'package:megajob_api/api.dart' as api;

import '../l10n/gen/app_localizations.dart';
import 'app.dart';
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

String errorText(AppLocalizations t, Object e) => switch (AppError.from(e).code) {
      'offline' => t.errOffline,
      'invalid_phone' => t.errInvalidPhone,
      'invalid_code' => t.errInvalidCode,
      'code_expired' => t.errCodeExpired,
      'too_many_attempts' || 'too_many_codes' || 'resend_too_soon' => t.errTooMany,
      'sms_unavailable' => t.errSms,
      'reason_required' => t.errReasonRequired,
      'shift_not_offered' || 'shift_not_taken' => t.errShiftChanged,
      'shift_past' => t.errShiftPast,
      'not_found' => t.errShiftChanged,
      _ => t.errGeneric,
    };

/// "Fri, Dec 4" in the app's language (MaterialLocalizations, no strings here).
String dayLabel(BuildContext context, DateTime d) => MaterialLocalizations.of(context).formatMediumDate(d);
