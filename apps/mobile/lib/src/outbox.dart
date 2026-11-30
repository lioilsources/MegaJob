import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:megajob_api/api.dart' as api;
import 'package:path_provider/path_provider.dart';
import 'package:uuid/uuid.dart';

import 'repository.dart';

/// One capture waiting to be sent (R09 Fronta odeslání). Its key is made
/// when the capture happens, so every retry is the same write for the
/// server (hard rule 4) and nothing is stored twice (A3).
class OutboxItem {
  OutboxItem({
    required this.key,
    required this.shiftId,
    required this.kind,
    required this.capturedAt,
    this.lat,
    this.lon,
    this.accuracyM,
    this.mock = false,
    this.error,
  });

  final String key;
  final String shiftId;
  final api.PresenceKind kind;
  final DateTime capturedAt;

  /// The position lives on the device only until the server has checked it.
  final double? lat, lon;
  final int? accuracyM;
  final bool mock;

  /// The server's refusal (a problem code); set for items that will not be sent.
  final String? error;

  api.PresenceCapture toCapture() => api.PresenceCapture(
      kind: kind, lat: lat, lon: lon, accuracyM: accuracyM, capturedAt: capturedAt.toUtc(), mockLocation: mock);

  /// A refused item keeps what and when, never where.
  OutboxItem refused(String code) =>
      OutboxItem(key: key, shiftId: shiftId, kind: kind, capturedAt: capturedAt, error: code);

  Map<String, dynamic> toJson() => {
        'key': key,
        'shift_id': shiftId,
        'kind': kind.value,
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
        kind: api.PresenceKind.fromJson(j['kind'])!,
        capturedAt: DateTime.parse(j['captured_at'] as String),
        lat: (j['lat'] as num?)?.toDouble(),
        lon: (j['lon'] as num?)?.toDouble(),
        accuracyM: j['accuracy_m'] as int?,
        mock: j['mock'] as bool? ?? false,
        error: j['error'] as String?,
      );
}

/// Where the queue survives a restart of the app.
abstract class OutboxStore {
  Future<List<OutboxItem>> load();
  Future<void> save(List<OutboxItem> items);
}

/// The queue as a file in the app's private support directory.
class FileOutboxStore implements OutboxStore {
  Future<File> _file() async => File('${(await getApplicationSupportDirectory()).path}/outbox.json');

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

  @override
  Future<List<OutboxItem>> load() async => List.of(items);

  @override
  Future<void> save(List<OutboxItem> items) async => this.items = List.of(items);
}

final outboxStoreProvider = Provider<OutboxStore>((ref) => FileOutboxStore());

/// How often to try again while something waits; null turns retries off (tests).
final outboxRetryProvider = Provider<Duration?>((ref) => const Duration(seconds: 30));

class OutboxState {
  const OutboxState({this.pending = const [], this.refused = const [], this.results = const {}, this.sending = false});

  /// In capture order; sent strictly in this order.
  final List<OutboxItem> pending;
  final List<OutboxItem> refused;

  /// The latest verified event per shift.
  final Map<String, api.PresenceEvent> results;
  final bool sending;

  bool waitingFor(String shiftId) => pending.any((e) => e.shiftId == shiftId);

  OutboxState copyWith({List<OutboxItem>? pending, List<OutboxItem>? refused, Map<String, api.PresenceEvent>? results,
          bool? sending}) =>
      OutboxState(
          pending: pending ?? this.pending,
          refused: refused ?? this.refused,
          results: results ?? this.results,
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
          final ev = await ref.read(repositoryProvider).presence(item.shiftId, item.key, item.toCapture());
          state = state.copyWith(pending: state.pending.skip(1).toList(), results: {...state.results, item.shiftId: ev});
        } catch (e) {
          final err = AppError.from(e);
          if (err.code == 'offline' || err.status >= 500 || err.status == 429 || err.status == 401) break;
          state = state.copyWith(pending: state.pending.skip(1).toList(), refused: [...state.refused, item.refused(err.code)]);
        }
        await _save();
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
