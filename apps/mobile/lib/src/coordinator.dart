import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:megajob_api/api.dart' as api;
import 'package:uuid/uuid.dart';

import '../l10n/gen/app_localizations.dart';
import 'app.dart';
import 'config.dart';
import 'labels.dart';
import 'repository.dart';
import 'session.dart';

/// What the coordinator side of the app reads (role koordinátor): the
/// workspaces they run and each one's board. Tests use a fake.
abstract class CoordinatorRepository {
  /// Workspaces where the user is an owner or a coordinator.
  Future<List<api.WorkspaceRole>> workspaces();
  Future<api.Board> board(String workspaceId);
  Future<void> markRead(DateTime upTo);
}

class ApiCoordinatorRepository implements CoordinatorRepository {
  ApiCoordinatorRepository(this.client);

  final api.ApiClient client;
  static const _uuid = Uuid();

  Future<T> _call<T>(Future<T?> Function() fn) async {
    try {
      final v = await fn();
      if (v == null) throw AppError(500, 'internal');
      return v;
    } catch (e) {
      throw AppError.from(e);
    }
  }

  @override
  Future<List<api.WorkspaceRole>> workspaces() => _call(() async {
        final me = await api.AuthApi(client).getMe();
        return me?.workspaces.where((w) => w.role != api.WorkspaceRoleRoleEnum.viewer).toList();
      });

  @override
  Future<api.Board> board(String workspaceId) => _call(() => api.ShiftsApi(client).getBoard(workspaceId));

  @override
  Future<void> markRead(DateTime upTo) async {
    try {
      await api.MeApi(client).markNotificationsRead(_uuid.v4(), api.MarkNotificationsReadRequest(upTo: upTo.toUtc()));
    } catch (e) {
      throw AppError.from(e);
    }
  }
}

final coordinatorRepositoryProvider = Provider<CoordinatorRepository>((ref) {
  final token = ref.watch(authSessionProvider);
  final auth = api.HttpBearerAuth();
  if (token != null) auth.accessToken = token;
  return ApiCoordinatorRepository(api.ApiClient(basePath: ref.watch(apiBaseUrlProvider), authentication: auth));
});

final managedWorkspacesProvider =
    FutureProvider<List<api.WorkspaceRole>>((ref) => ref.watch(coordinatorRepositoryProvider).workspaces());

final boardProvider =
    FutureProvider.family<api.Board, String>((ref, ws) => ref.watch(coordinatorRepositoryProvider).board(ws));

/// How often the board reloads itself (A10); null turns it off (tests).
final boardRefreshProvider = Provider<Duration?>((ref) => const Duration(seconds: 15));

String _time(BuildContext context, DateTime? t) =>
    t == null ? '' : MaterialLocalizations.of(context).formatTimeOfDay(TimeOfDay.fromDateTime(t.toLocal()));

String alertText(AppLocalizations t, api.Notification n) {
  final member = '${n.payload['member'] ?? ''}';
  return switch (n.type) {
    'shift_late' => t.alertShiftLate(member, '${n.payload['window_start'] ?? ''}'),
    'presence_unverified' => t.alertPresenceUnverified(member),
    'media_match' => t.alertMediaMatch(member),
    'shift_released' => t.alertShiftReleased(member),
    'shift_declined' => t.alertShiftDeclined(member),
    _ => t.newNotification,
  };
}

/// Nástěnka in the app: today's shifts of a workspace across its jobs, who
/// is late, and the unread alerts. It reloads itself (A10).
class BoardScreen extends ConsumerStatefulWidget {
  const BoardScreen({super.key});

  @override
  ConsumerState<BoardScreen> createState() => _BoardScreenState();
}

class _BoardScreenState extends ConsumerState<BoardScreen> {
  String? _ws;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    final every = ref.read(boardRefreshProvider);
    if (every != null) {
      _timer = Timer.periodic(every, (_) {
        if (_ws != null) ref.invalidate(boardProvider(_ws!));
      });
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final spaces = ref.watch(managedWorkspacesProvider).value ?? const [];
    if (spaces.isEmpty) return Center(child: Text(t.boardEmpty));
    final ws = spaces.any((w) => w.id == _ws) ? _ws! : spaces.first.id;
    _ws = ws;
    final board = ref.watch(boardProvider(ws));
    return RefreshIndicator(
      onRefresh: () => ref.refresh(boardProvider(ws).future),
      child: ListView(padding: const EdgeInsets.all(16), children: [
        Row(children: [
          Expanded(child: Text(t.tabBoard, style: Theme.of(context).textTheme.headlineSmall)),
          if (spaces.length > 1)
            DropdownButton<String>(
              value: ws,
              items: [for (final w in spaces) DropdownMenuItem(value: w.id, child: Text(w.name))],
              onChanged: (v) => setState(() => _ws = v),
            ),
        ]),
        ...board.when(
          loading: () => [const Center(child: CircularProgressIndicator())],
          error: (e, _) => [Text(errorText(t, e))],
          data: (b) => [
            if (b.alerts.isNotEmpty)
              Card(
                key: const Key('alerts'),
                color: Palette.fill,
                child: Column(children: [
                  for (final a in b.alerts)
                    ListTile(
                      dense: true,
                      leading: Icon(Icons.warning_amber,
                          color: a.type == 'shift_late' || a.type == 'presence_unverified' ? Palette.warn : Palette.muted),
                      title: Text(alertText(t, a)),
                      subtitle: Text(_time(context, a.createdAt)),
                    ),
                  TextButton(
                    key: const Key('mark-read'),
                    onPressed: () async {
                      await ref.read(coordinatorRepositoryProvider).markRead(b.alerts.first.createdAt);
                      ref.invalidate(boardProvider(ws));
                    },
                    child: Text(t.markRead),
                  ),
                ]),
              ),
            if (b.shifts.isEmpty) Padding(padding: const EdgeInsets.only(top: 16), child: Text(t.boardNoShifts)),
            for (final s in b.shifts)
              Card(
                key: Key('board-${s.id}'),
                shape: s.late_
                    ? RoundedRectangleBorder(
                        side: const BorderSide(color: Palette.warn, width: 2), borderRadius: BorderRadius.circular(12))
                    : null,
                child: ListTile(
                  title: Text('${s.windowStart}–${s.windowEnd} · ${s.memberName}'),
                  subtitle: Text([
                    s.projectTitle,
                    if (s.late_)
                      t.boardLate
                    else if (s.checkOutAt != null)
                      t.onSiteFromTo(_time(context, s.checkInAt), _time(context, s.checkOutAt))
                    else if (s.checkInAt != null)
                      t.boardIn(_time(context, s.checkInAt)),
                    if (s.checkInAt != null && s.checkInVerified == false) t.arrivalUnverified,
                    if (s.percentDone != null) t.percentDone(s.percentDone!),
                    t.photoCount(s.photosBefore, s.photosAfter),
                  ].join(' · ')),
                  trailing: Text(statusLabel(t, s.status), style: TextStyle(color: statusColor(s.status))),
                ),
              ),
          ],
        ),
      ]),
    );
  }
}
