import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:megajob_api/api.dart' as api;
import 'package:path_provider/path_provider.dart';
import 'package:uuid/uuid.dart';

import 'repository.dart';

/// One capture waiting to be sent (R09 Fronta odeslání): a presence event,
/// a photo, a voice note or a diary entry. Its key is made when the capture happens, so every retry is
/// the same write for the server (hard rule 4) and nothing is stored twice (A3).
class OutboxItem {
  OutboxItem({
    required this.key,
    required this.shiftId,
    this.kind,
    this.mediaKind,
    this.voice = false,
    this.file,
    this.durationMs,
    this.diary,
    required this.capturedAt,
    this.lat,
    this.lon,
    this.accuracyM,
    this.mock = false,
    this.error,
  });

  final String key;
  final String shiftId;
  /// Set for a presence event.
  final api.PresenceKind? kind;

  /// Set for a photo; [file] names its bytes in the [OutboxStore].
  final api.MediaKind? mediaKind;

  /// A voice note; [file] names the recording.
  final bool voice;
  final String? file;
  final int? durationMs;

  /// A diary write (DiaryWrite as JSON, without captured_at).
  final Map<String, dynamic>? diary;
  final DateTime capturedAt;

  bool get isPhoto => mediaKind != null;

  /// The position lives on the device only until the server has checked it.
  final double? lat, lon;
  final int? accuracyM;
  final bool mock;

  /// The server's refusal (a problem code); set for items that will not be sent.
  final String? error;

  api.PresenceCapture toCapture() => api.PresenceCapture(
      kind: kind!, lat: lat, lon: lon, accuracyM: accuracyM, capturedAt: capturedAt.toUtc(), mockLocation: mock);

  /// A refused item keeps what and when, never where nor the recording.
  OutboxItem refused(String code) => OutboxItem(
      key: key,
      shiftId: shiftId,
      kind: kind,
      mediaKind: mediaKind,
      voice: voice,
      diary: diary == null ? null : const {},
      capturedAt: capturedAt,
      error: code);

  Map<String, dynamic> toJson() => {
        'key': key,
        'shift_id': shiftId,
        if (kind != null) 'kind': kind!.value,
        if (mediaKind != null) 'media_kind': mediaKind!.value,
        if (voice) 'voice': true,
        if (file != null) 'file': file,
        if (durationMs != null) 'duration_ms': durationMs,
        if (diary != null) 'diary': diary,
        'captured_at': capturedAt.toUtc().toIso8601String(),
        if (lat != null) 'lat': lat,
        if (lon != null) 'lon': lon,
        if (accuracyM != null) 'accuracy_m': accuracyM,
        'mock': mock,
        if (error != null) 'error': error,
      };

  static OutboxItem fromJson(Map<String, dynamic> j) => OutboxItem(
        key: j['key'] as String,
        shiftId: j['shift_id'] as String,
        kind: api.PresenceKind.fromJson(j['kind']),
        mediaKind: api.MediaKind.fromJson(j['media_kind']),
        voice: j['voice'] as bool? ?? false,
        file: j['file'] as String?,
        durationMs: j['duration_ms'] as int?,
        diary: (j['diary'] as Map?)?.cast<String, dynamic>(),
        capturedAt: DateTime.parse(j['captured_at'] as String),
        lat: (j['lat'] as num?)?.toDouble(),
        lon: (j['lon'] as num?)?.toDouble(),
        accuracyM: j['accuracy_m'] as int?,
        mock: j['mock'] as bool? ?? false,
        error: j['error'] as String?,
      );
}

/// Where the queue survives a restart of the app, photos included.
abstract class OutboxStore {
  Future<List<OutboxItem>> load();
  Future<void> save(List<OutboxItem> items);

  /// Keeps a photo's or a recording's bytes until it is sent.
  Future<void> keepFile(String name, Uint8List bytes);
  Future<Uint8List?> file(String name);
  Future<void> dropFile(String name);
}

/// The queue as files in the app's private support directory; photos never
/// go to the phone's gallery and recordings stay private.
class FileOutboxStore implements OutboxStore {
  Future<File> _file() async => File('${(await getApplicationSupportDirectory()).path}/outbox.json');

  Future<File> _blob(String name) async {
    final dir = Directory('${(await getApplicationSupportDirectory()).path}/outbox-files');
    await dir.create(recursive: true);
    return File('${dir.path}/$name');
  }

  @override
  Future<void> keepFile(String name, Uint8List bytes) async =>
      (await _blob(name)).writeAsBytes(bytes, flush: true);

  @override
  Future<Uint8List?> file(String name) async {
    final f = await _blob(name);
    return await f.exists() ? f.readAsBytes() : null;
  }

  @override
  Future<void> dropFile(String name) async {
    final f = await _blob(name);
    if (await f.exists()) await f.delete();
  }

  @override
  Future<List<OutboxItem>> load() async {
    final f = await _file();
    if (!await f.exists()) return [];
    try {
      final list = jsonDecode(await f.readAsString()) as List;
      return list.map((e) => OutboxItem.fromJson((e as Map).cast<String, dynamic>())).toList();
    } on FormatException {
      return [];
    }
  }

  @override
  Future<void> save(List<OutboxItem> items) async {
    final f = await _file();
    final tmp = File('${f.path}.tmp');
    await tmp.writeAsString(jsonEncode(items.map((e) => e.toJson()).toList()), flush: true);
    await tmp.rename(f.path);
  }
}

class MemoryOutboxStore implements OutboxStore {
  List<OutboxItem> items = [];
  final files = <String, Uint8List>{};

  @override
  Future<void> keepFile(String name, Uint8List bytes) async => files[name] = bytes;

  @override
  Future<Uint8List?> file(String name) async => files[name];

  @override
  Future<void> dropFile(String name) async => files.remove(name);

  @override
  Future<List<OutboxItem>> load() async => List.of(items);

  @override
  Future<void> save(List<OutboxItem> items) async => this.items = List.of(items);
}

final outboxStoreProvider = Provider<OutboxStore>((ref) => FileOutboxStore());

/// How often to try again while something waits; null turns retries off (tests).
final outboxRetryProvider = Provider<Duration?>((ref) => const Duration(seconds: 30));

class OutboxState {
  const OutboxState(
      {this.pending = const [],
      this.refused = const [],
      this.results = const {},
      this.sent = const [],
      this.diaries = const {},
      this.voices = const [],
      this.sending = false});

  /// In capture order; sent strictly in this order.
  final List<OutboxItem> pending;
  final List<OutboxItem> refused;

  /// The latest verified event per shift.
  final Map<String, api.PresenceEvent> results;

  /// Photos the server has, sent from this device.
  final List<api.Media> sent;

  /// The latest entry the server answered, per shift.
  final Map<String, api.DiaryEntry> diaries;

  /// Voice notes the server has, sent from this device.
  final List<api.VoiceNote> voices;
  final bool sending;

  bool waitingFor(String shiftId) => pending.any((e) => e.shiftId == shiftId);

  /// Photos of a shift of one kind, sent or waiting.
  int photos(String shiftId, api.MediaKind kind) =>
      sent.where((m) => m.shiftId == shiftId && m.kind == kind).length +
      pending.where((e) => e.shiftId == shiftId && e.mediaKind == kind).length;

  /// Voice notes of a shift, sent or waiting.
  int voiceNotes(String shiftId) =>
      voices.where((v) => v.shiftId == shiftId).length + pending.where((e) => e.shiftId == shiftId && e.voice).length;

  /// The diary as this device last wrote it: the newest waiting write over
  /// what the server answered.
  Map<String, dynamic> draft(String shiftId) {
    final d = diaries[shiftId];
    final out = <String, dynamic>{
      if (d?.percentDone != null) 'percent_done': d!.percentDone,
      if (d != null) 'note': d.note,
      if (d != null) 'material': d.material,
      if (d != null) 'tasks_done': d.tasksDone,
      if (d?.closedAt != null) 'closed': true,
    };
    for (final e in pending.where((e) => e.shiftId == shiftId && e.diary != null)) {
      out.addAll(e.diary!);
      if (e.diary!['close'] == true) out['closed'] = true;
    }
    return out;
  }

  OutboxState copyWith(
          {List<OutboxItem>? pending,
          List<OutboxItem>? refused,
          Map<String, api.PresenceEvent>? results,
          List<api.Media>? sent,
          Map<String, api.DiaryEntry>? diaries,
          List<api.VoiceNote>? voices,
          bool? sending}) =>
      OutboxState(
          pending: pending ?? this.pending,
          refused: refused ?? this.refused,
          results: results ?? this.results,
          sent: sent ?? this.sent,
          diaries: diaries ?? this.diaries,
          voices: voices ?? this.voices,
          sending: sending ?? this.sending);
}

/// The capture queue: capture now, send when there is signal (A3).
class Outbox extends Notifier<OutboxState> {
  static const _uuid = Uuid();
  late final Future<void> _loaded;
  Timer? _retry;

  @override
  OutboxState build() {
    ref.onDispose(() => _retry?.cancel());
    _loaded = _load();
    return const OutboxState();
  }

  Future<void> _load() async {
    final all = await ref.read(outboxStoreProvider).load();
    state = state.copyWith(
        pending: all.where((e) => e.error == null).toList(), refused: all.where((e) => e.error != null).toList());
    if (state.pending.isNotEmpty) unawaited(flush());
  }

  Future<void> _save() => ref.read(outboxStoreProvider).save([...state.pending, ...state.refused]);

  /// Queues a capture taken now and tries to send it.
  Future<void> capture(String shiftId, api.PresenceKind kind, {Fix? fix, required DateTime at}) async {
    await _loaded;
    final item = OutboxItem(
        key: _uuid.v4(),
        shiftId: shiftId,
        kind: kind,
        capturedAt: at,
        lat: fix?.lat,
        lon: fix?.lon,
        accuracyM: fix?.accuracyM,
        mock: fix?.mock ?? false);
    state = state.copyWith(pending: [...state.pending, item]);
    await _save();
    await flush();
  }

  /// Queues a photo just taken with the camera and tries to send it.
  Future<void> photo(String shiftId, api.MediaKind kind, Uint8List bytes, {required DateTime at}) async {
    await _loaded;
    final key = _uuid.v4();
    await ref.read(outboxStoreProvider).keepFile('$key.jpg', bytes);
    await _queue(OutboxItem(key: key, shiftId: shiftId, mediaKind: kind, file: '$key.jpg', capturedAt: at));
  }

  /// Queues a voice note just recorded and tries to send it.
  Future<void> voiceNote(String shiftId, Uint8List bytes, {int? durationMs, required DateTime at}) async {
    await _loaded;
    final key = _uuid.v4();
    await ref.read(outboxStoreProvider).keepFile('$key.m4a', bytes);
    await _queue(
        OutboxItem(key: key, shiftId: shiftId, voice: true, file: '$key.m4a', durationMs: durationMs, capturedAt: at));
  }

  /// Queues a diary write (fields of DiaryWrite; `close` closes the entry).
  Future<void> writeDiary(String shiftId, Map<String, dynamic> fields, {required DateTime at}) async {
    await _loaded;
    await _queue(OutboxItem(key: _uuid.v4(), shiftId: shiftId, diary: fields, capturedAt: at));
  }

  Future<void> _queue(OutboxItem item) async {
    state = state.copyWith(pending: [...state.pending, item]);
    await _save();
    await flush();
  }

  Future<void> _send(OutboxItem item) async {
    final repo = ref.read(repositoryProvider);
    if (item.kind != null) {
      final ev = await repo.presence(item.shiftId, item.key, item.toCapture());
      state = state.copyWith(results: {...state.results, item.shiftId: ev});
      return;
    }
    if (item.diary != null) {
      final d = await repo.diary(item.shiftId, item.key, api.DiaryWrite.fromJson({
        ...item.diary!,
        'captured_at': item.capturedAt.toUtc().toIso8601String(),
      })!);
      state = state.copyWith(diaries: {...state.diaries, item.shiftId: d});
      return;
    }
    final store = ref.read(outboxStoreProvider);
    final bytes = item.file == null ? null : await store.file(item.file!);
    if (bytes == null) throw AppError(0, 'photo_lost');
    if (item.voice) {
      final v = await repo.voice(item.shiftId, item.key, item.capturedAt, bytes, durationMs: item.durationMs);
      state = state.copyWith(voices: [...state.voices, v]);
      return;
    }
    final m = await repo.media(item.shiftId, item.key, item.mediaKind!, item.capturedAt, bytes);
    state = state.copyWith(sent: [...state.sent, m]);
  }

  /// Sends what waits, oldest first. Without signal it stops and keeps the
  /// rest for later; a refusal by the server sets that item aside.
  Future<void> flush() async {
    await _loaded;
    if (state.sending) return;
    state = state.copyWith(sending: true);
    try {
      while (state.pending.isNotEmpty) {
        final item = state.pending.first;
        try {
          await _send(item);
          state = state.copyWith(pending: state.pending.skip(1).toList());
        } catch (e) {
          final err = AppError.from(e);
          if (err.code == 'offline' || err.status >= 500 || err.status == 429 || err.status == 401) break;
          state = state.copyWith(pending: state.pending.skip(1).toList(), refused: [...state.refused, item.refused(err.code)]);
        }
        await _save();
        if (item.file != null) await ref.read(outboxStoreProvider).dropFile(item.file!);
      }
    } finally {
      state = state.copyWith(sending: false);
      _schedule();
    }
  }

  void _schedule() {
    _retry?.cancel();
    final every = ref.read(outboxRetryProvider);
    if (state.pending.isNotEmpty && every != null) _retry = Timer(every, () => unawaited(flush()));
  }

  /// Forgets a refused item.
  Future<void> dismiss(String key) async {
    state = state.copyWith(refused: state.refused.where((e) => e.key != key).toList());
    await _save();
  }
}

final outboxProvider = NotifierProvider<Outbox, OutboxState>(Outbox.new);

/// A position fix, used once for the radius check.
class Fix {
  const Fix({required this.lat, required this.lon, this.accuracyM, this.mock = false});

  final double lat, lon;
  final int? accuracyM;
  final bool mock;
}
