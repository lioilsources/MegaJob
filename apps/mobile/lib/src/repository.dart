import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' show MultipartFile;
import 'package:megajob_api/api.dart' as api;
import 'package:uuid/uuid.dart';

import 'config.dart';
import 'session.dart';

/// An api failure with its problem code (e.g. `reason_required`).
class AppError implements Exception {
  AppError(this.status, this.code);

  final int status;
  final String code;

  static AppError from(Object e) {
    if (e is AppError) return e;
    if (e is api.ApiException) {
      var code = 'internal';
      try {
        final body = jsonDecode(e.message ?? '');
        if (body is Map && body['code'] is String) code = body['code'] as String;
      } catch (_) {}
      if (e.code == 0 || e.innerException != null) code = 'offline';
      return AppError(e.code, code);
    }
    return AppError(0, 'offline');
  }

  @override
  String toString() => 'AppError($status, $code)';
}

String _day(DateTime d) =>
    '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

/// The calls the craftsman app makes. Tests use a fake.
abstract class CraftRepository {
  /// [login] is an e-mail address (it has an @) or a phone number.
  Future<void> requestCode(String login, String locale);
  Future<String> verify(String login, String code, String locale);

  /// Ends this phone's session on the server: the token stops working.
  Future<void> signOut();
  Future<List<api.CraftShift>> shifts({DateTime? from, DateTime? to});
  Future<api.CraftShift> accept(String id);
  Future<api.CraftShift> decline(String id);
  Future<api.CraftShift> release(String id, {String? reason});
  Future<api.Privacy> privacy();
  Future<api.Privacy> setBusyVisible(bool visible);

  /// The signed-in person; their name is what others see.
  Future<api.Me> me();
  Future<api.Me> setName(String name);

  /// Sends one queued capture; [key] was made when it was captured.
  Future<api.PresenceEvent> presence(String shiftId, String key, api.PresenceCapture capture);

  /// Sends one queued photo from the camera.
  Future<api.Media> media(String shiftId, String key, api.MediaKind kind, DateTime capturedAt, List<int> jpeg);

  /// Sends one queued voice note (AAC in MP4).
  Future<api.VoiceNote> voice(String shiftId, String key, DateTime capturedAt, List<int> m4a, {int? durationMs});

  /// Sends one queued diary write.
  Future<api.DiaryEntry> diary(String shiftId, String key, api.DiaryWrite write);
}

/// [CraftRepository] over the generated client. Every write sends a fresh
/// Idempotency-Key; the steps themselves are safe to repeat.
class ApiCraftRepository implements CraftRepository {
  ApiCraftRepository(this.client);

  final api.ApiClient client;
  static const _uuid = Uuid();

  String get _key => _uuid.v4();

  Future<T> _call<T>(Future<T?> Function() fn) async {
    try {
      final v = await fn();
      if (v == null) throw AppError(500, 'internal');
      return v;
    } catch (e) {
      throw AppError.from(e);
    }
  }

  api.Locale? _locale(String l) => api.Locale.fromJson(l);

  @override
  Future<void> requestCode(String login, String locale) {
    final email = login.contains('@');
    return _call(() => api.AuthApi(client).requestOtp(_key,
        api.OtpRequest(phone: email ? null : login, email: email ? login : null, locale: _locale(locale))));
  }

  @override
  Future<String> verify(String login, String code, String locale) async {
    final email = login.contains('@');
    final s = await _call(() => api.AuthApi(client).verifyOtp(
        _key,
        api.OtpVerify(
            phone: email ? null : login,
            email: email ? login : null,
            code: code,
            client: api.OtpVerifyClientEnum.mobile,
            locale: _locale(locale))));
    return s.token;
  }

  @override
  Future<void> signOut() async {
    try {
      await api.AuthApi(client).logout(_key);
    } catch (e) {
      throw AppError.from(e);
    }
  }

  @override
  Future<List<api.CraftShift>> shifts({DateTime? from, DateTime? to}) => _call(() async {
        // Dates go as YYYY-MM-DD; the generated client would send a timestamp.
        final q = <api.QueryParam>[
          if (from != null) api.QueryParam('from', _day(from)),
          if (to != null) api.QueryParam('to', _day(to)),
        ];
        final r = await client.invokeAPI('/v1/shifts', 'GET', q, null, {}, {}, null);
        if (r.statusCode >= 400) throw api.ApiException(r.statusCode, r.body);
        final list = await client.deserializeAsync(r.body, 'List<CraftShift>') as List;
        return list.cast<api.CraftShift>();
      });

  @override
  Future<api.CraftShift> accept(String id) => _call(() => api.CraftsmanApi(client).acceptShift(id, _key));

  @override
  Future<api.CraftShift> decline(String id) => _call(() => api.CraftsmanApi(client).declineShift(id, _key));

  @override
  Future<api.CraftShift> release(String id, {String? reason}) =>
      _call(() => api.CraftsmanApi(client).releaseShift(id, _key, shiftRelease: api.ShiftRelease(reason: reason)));

  @override
  Future<api.Privacy> privacy() => _call(() => api.CraftsmanApi(client).getPrivacy());

  @override
  Future<api.Privacy> setBusyVisible(bool visible) => _call(
      () => api.CraftsmanApi(client).updatePrivacy(_key, api.PrivacyPatch(busyVisibleToMyCoordinators: visible)));

  @override
  Future<api.Me> me() => _call(() => api.AuthApi(client).getMe());

  @override
  Future<api.Me> setName(String name) => _call(() => api.AuthApi(client).updateMe(_key, api.MePatch(name: name)));

  @override
  Future<api.PresenceEvent> presence(String shiftId, String key, api.PresenceCapture capture) =>
      _call(() => api.CraftsmanApi(client).recordPresence(shiftId, key, capture));

  @override
  Future<api.Media> media(String shiftId, String key, api.MediaKind kind, DateTime capturedAt, List<int> jpeg) =>
      _call(() => api.CraftsmanApi(client).uploadMedia(
          shiftId, key, MultipartFile.fromBytes('file', jpeg, filename: 'photo.jpg'), kind, capturedAt.toUtc()));

  @override
  Future<api.VoiceNote> voice(String shiftId, String key, DateTime capturedAt, List<int> m4a, {int? durationMs}) =>
      _call(() => api.CraftsmanApi(client).uploadVoiceNote(
          shiftId, key, MultipartFile.fromBytes('file', m4a, filename: 'note.m4a'), capturedAt.toUtc(),
          durationMs: durationMs));

  @override
  Future<api.DiaryEntry> diary(String shiftId, String key, api.DiaryWrite write) =>
      _call(() => api.CraftsmanApi(client).writeDiary(shiftId, key, write));
}

final repositoryProvider = Provider<CraftRepository>((ref) {
  final token = ref.watch(authSessionProvider);
  final auth = api.HttpBearerAuth();
  if (token != null) auth.accessToken = token;
  return ApiCraftRepository(api.ApiClient(basePath: ref.watch(apiBaseUrlProvider), authentication: auth));
});

/// How long signing out waits for the server before it gives up.
const signOutTimeout = Duration(seconds: 8);

/// Signs the phone out at once and tells the server to end the session, so
/// the token stops working also for someone who copied it. Without signal
/// the phone signs out all the same; the session then ends on the server by
/// itself when it expires. [repo] must be read before the call: it holds
/// the token that is being given up.
Future<void> signOutEverywhere(CraftRepository repo, AuthSession session) async {
  await session.signOut();
  try {
    await repo.signOut().timeout(signOutTimeout);
  } catch (_) {
    // No signal or the session was over already: the phone is signed out.
  }
}

/// Shifts from today on (server default: two weeks).
final upcomingShiftsProvider = FutureProvider<List<api.CraftShift>>((ref) => ref.watch(repositoryProvider).shifts());

/// Shifts of the week starting on the given Monday.
final weekShiftsProvider = FutureProvider.family<List<api.CraftShift>, DateTime>(
    (ref, monday) => ref.watch(repositoryProvider).shifts(from: monday, to: monday.add(const Duration(days: 6))));
