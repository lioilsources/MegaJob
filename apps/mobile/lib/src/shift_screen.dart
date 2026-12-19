import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:megajob_api/api.dart' as api;

import '../l10n/gen/app_localizations.dart';
import 'app.dart';
import 'camera.dart';
import 'diary_screen.dart';
import 'labels.dart';
import 'locator.dart';
import 'outbox.dart';
import 'rating.dart';
import 'repository.dart';

/// R03 Detail šichty: Beru / Nemůžu for an offer, Uvolnit for a taken
/// shift (with a reason once it is firm), and when it locks. On the day:
/// Vyrážím / Jsem na místě / Odcházím and the outcome of the check (R04),
/// and photos before and after from the app's camera (A5).
class ShiftScreen extends ConsumerStatefulWidget {
  const ShiftScreen({super.key, required this.shift});

  final api.CraftShift shift;

  @override
  ConsumerState<ShiftScreen> createState() => _ShiftScreenState();
}

class _ShiftScreenState extends ConsumerState<ShiftScreen> {
  late api.CraftShift _s = widget.shift;
  bool _busy = false;

  /// Where presence has taken the shift on this device, before the server knows.
  api.ShiftStatus? _local;

  static const _order = [api.ShiftStatus.held, api.ShiftStatus.firm, api.ShiftStatus.enRoute,
    api.ShiftStatus.checkedIn, api.ShiftStatus.checkedOut];

  api.ShiftStatus get _status {
    final l = _local;
    if (l == null || _order.indexOf(l) <= _order.indexOf(_s.status)) return _s.status;
    return l;
  }

  bool _today(DateTime now) =>
      _s.plannedDate.year == now.year && _s.plannedDate.month == now.month && _s.plannedDate.day == now.day;

  Future<void> _capture(api.PresenceKind kind, api.ShiftStatus next) async {
    final t = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _busy = true);
    try {
      // Only arrival and departure need a position; nothing else reads it.
      final fix = kind == api.PresenceKind.enRoute ? null : await ref.read(locatorProvider).fix();
      await ref.read(outboxProvider.notifier).capture(_s.id, kind, fix: fix, at: ref.read(clockProvider)());
      if (mounted) setState(() => _local = next);
      ref.invalidate(upcomingShiftsProvider);
      if (kind == api.PresenceKind.checkOut) ref.read(ratingProvider).success(kCoreAction);
    } catch (e) {
      messenger.showSnackBar(SnackBar(content: Text(errorText(t, e))));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _photo(api.MediaKind kind) async {
    final t = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _busy = true);
    try {
      final bytes = await ref.read(cameraProvider).take();
      if (bytes != null) {
        await ref.read(outboxProvider.notifier).photo(_s.id, kind, bytes, at: ref.read(clockProvider)());
      }
    } catch (e) {
      messenger.showSnackBar(SnackBar(content: Text(errorText(t, e))));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  List<Widget> _photos(AppLocalizations t, BuildContext context) {
    final box = ref.watch(outboxProvider);
    final on = _today(ref.watch(clockProvider)()) &&
        const ['held', 'firm', 'en_route', 'checked_in', 'checked_out'].contains(_status.value);
    if (!on) return const [];
    Widget button(api.MediaKind kind, String key) => OutlinedButton.icon(
          key: Key(key),
          onPressed: _busy ? null : () => _photo(kind),
          icon: const Icon(Icons.photo_camera),
          label: Text(photoLabel(t, kind)),
        );
    return [
      Wrap(spacing: 8, runSpacing: 8, children: [
        button(api.MediaKind.before, 'photo-before'),
        button(api.MediaKind.after, 'photo-after'),
        button(api.MediaKind.problem, 'photo-problem'),
      ]),
      const SizedBox(height: 8),
      Text(t.photoCount(box.photos(_s.id, api.MediaKind.before), box.photos(_s.id, api.MediaKind.after)),
          key: const Key('photo-count')),
      Text(t.photoNote, style: Theme.of(context).textTheme.bodySmall),
      const SizedBox(height: 8),
      FilledButton.tonalIcon(
        key: const Key('diary'),
        onPressed: () =>
            Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => DiaryScreen(shift: _s))),
        icon: const Icon(Icons.edit_note),
        label: Text(t.diaryOpen),
      ),
      const SizedBox(height: 16),
    ];
  }

  List<Widget> _presence(AppLocalizations t, BuildContext context) {
    final status = _status;
    final box = ref.watch(outboxProvider);
    final result = box.results[_s.id];
    final on = _today(ref.watch(clockProvider)()) &&
        const ['held', 'firm', 'en_route', 'checked_in'].contains(status.value);
    return [
      if (on) ...[
        if (status == api.ShiftStatus.held || status == api.ShiftStatus.firm) ...[
          OutlinedButton(
            key: const Key('en-route'),
            onPressed: _busy ? null : () => _capture(api.PresenceKind.enRoute, api.ShiftStatus.enRoute),
            child: Text(t.enRoute),
          ),
          const SizedBox(height: 8),
        ],
        if (status != api.ShiftStatus.checkedIn)
          FilledButton(
            key: const Key('check-in'),
            onPressed: _busy ? null : () => _capture(api.PresenceKind.checkIn, api.ShiftStatus.checkedIn),
            child: Text(t.checkIn),
          ),
        if (status == api.ShiftStatus.checkedIn)
          FilledButton(
            key: const Key('check-out'),
            onPressed: _busy ? null : () => _capture(api.PresenceKind.checkOut, api.ShiftStatus.checkedOut),
            child: Text(t.checkOut),
          ),
        const SizedBox(height: 8),
        Text(t.locationNote, style: Theme.of(context).textTheme.bodySmall),
        const SizedBox(height: 16),
      ],
      if (box.waitingFor(_s.id)) Chip(key: const Key('waiting'), label: Text(t.waiting)),
      if (result != null && result.kind == api.PresenceKind.checkIn)
        Text(result.withinGeofence == false ? t.presenceUnverified : t.presenceVerified,
            key: const Key('presence-result'),
            style: TextStyle(color: result.withinGeofence == false ? Palette.warn : Palette.ok)),
      if (result != null && result.kind == api.PresenceKind.checkOut)
        Text(t.departureSaved, key: const Key('presence-result')),
      const SizedBox(height: 16),
    ];
  }

  Future<void> _step(Future<api.CraftShift> Function(CraftRepository r) fn) async {
    final t = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _busy = true);
    try {
      final next = await fn(ref.read(repositoryProvider));
      ref.invalidate(upcomingShiftsProvider);
      ref.invalidate(weekShiftsProvider);
      if (mounted) setState(() => _s = next);
    } catch (e) {
      messenger.showSnackBar(SnackBar(content: Text(errorText(t, e))));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<String?> _askReason() {
    final t = AppLocalizations.of(context);
    final c = TextEditingController();
    return showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(t.releaseFirmTitle),
        content: Column(mainAxisSize: MainAxisSize.min, children: [
          Text(t.releaseFirmBody),
          TextField(key: const Key('reason'), controller: c, autofocus: true, maxLength: 500),
        ]),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: Text(t.back)),
          FilledButton(
            key: const Key('confirm-release'),
            onPressed: () => c.text.trim().isEmpty ? null : Navigator.pop(ctx, c.text.trim()),
            child: Text(t.release),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final s = _s;
    final status = _status;
    final loc = MaterialLocalizations.of(context);
    final freeze = s.freezeAt.toLocal();
    return Scaffold(
      appBar: AppBar(title: Text(s.nodeTitle ?? s.projectTitle)),
      body: ListView(padding: const EdgeInsets.all(16), children: [
        Text('${dayLabel(context, s.plannedDate)} · ${s.windowStart}–${s.windowEnd}',
            style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: 4),
        Text('${s.projectTitle} · ${s.workspaceName}'),
        const SizedBox(height: 8),
        Chip(label: Text(statusLabel(t, status)), labelStyle: TextStyle(color: statusColor(status))),
        const SizedBox(height: 8),
        if (s.addressText != null) Text(s.addressText!, style: Theme.of(context).textTheme.titleMedium),
        if (s.addressText == null) Text(t.addressAfterAccept),
        if ((s.accessNote ?? '').isNotEmpty) Text(t.access(s.accessNote!)),
        if (s.taskSummary.isNotEmpty) ...[const SizedBox(height: 12), Text(s.taskSummary)],
        for (final task in s.tasks) ListTile(dense: true, leading: const Icon(Icons.check_box_outline_blank), title: Text(task)),
        const SizedBox(height: 12),
        if (s.status == api.ShiftStatus.offered || s.status == api.ShiftStatus.held)
          Text(t.locksAt('${loc.formatMediumDate(freeze)} ${loc.formatTimeOfDay(TimeOfDay.fromDateTime(freeze))}')),
        if (s.status == api.ShiftStatus.firm) Text(t.firmNote),
        const SizedBox(height: 24),
        ..._presence(t, context),
        ..._photos(t, context),
        if (s.status == api.ShiftStatus.offered) ...[
          FilledButton(
            key: const Key('accept'),
            onPressed: _busy ? null : () => _step((r) => r.accept(s.id)),
            child: Text(t.accept),
          ),
          const SizedBox(height: 8),
          OutlinedButton(
            key: const Key('decline'),
            onPressed: _busy ? null : () => _step((r) => r.decline(s.id)),
            child: Text(t.decline),
          ),
          const SizedBox(height: 8),
          Text(t.declineNote, style: Theme.of(context).textTheme.bodySmall),
        ],
        if (status == api.ShiftStatus.held)
          OutlinedButton(
            key: const Key('release'),
            onPressed: _busy ? null : () => _step((r) => r.release(s.id)),
            child: Text(t.release),
          ),
        if (status == api.ShiftStatus.firm)
          OutlinedButton(
            key: const Key('release'),
            onPressed: _busy
                ? null
                : () async {
                    final reason = await _askReason();
                    if (reason != null) await _step((r) => r.release(s.id, reason: reason));
                  },
            child: Text(t.release),
          ),
      ]),
    );
  }
}
