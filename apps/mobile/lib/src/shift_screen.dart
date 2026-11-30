import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:megajob_api/api.dart' as api;

import '../l10n/gen/app_localizations.dart';
import 'labels.dart';
import 'repository.dart';

/// R03 Detail šichty: Beru / Nemůžu for an offer, Uvolnit for a taken
/// shift (with a reason once it is firm), and when it locks.
class ShiftScreen extends ConsumerStatefulWidget {
  const ShiftScreen({super.key, required this.shift});

  final api.CraftShift shift;

  @override
  ConsumerState<ShiftScreen> createState() => _ShiftScreenState();
}

class _ShiftScreenState extends ConsumerState<ShiftScreen> {
  late api.CraftShift _s = widget.shift;
  bool _busy = false;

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
        Chip(label: Text(statusLabel(t, s.status)), labelStyle: TextStyle(color: statusColor(s.status))),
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
        if (s.status == api.ShiftStatus.held)
          OutlinedButton(
            key: const Key('release'),
            onPressed: _busy ? null : () => _step((r) => r.release(s.id)),
            child: Text(t.release),
          ),
        if (s.status == api.ShiftStatus.firm)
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
