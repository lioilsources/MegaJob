import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:megajob_api/api.dart' as api;

import '../l10n/gen/app_localizations.dart';
import 'app.dart';
import 'customer.dart';
import 'labels.dart';
import 'locator.dart';

String _time(BuildContext context, DateTime? t) =>
    t == null ? '' : MaterialLocalizations.of(context).formatTimeOfDay(TimeOfDay.fromDateTime(t.toLocal()));

bool _sameDay(DateTime a, DateTime b) => a.year == b.year && a.month == b.month && a.day == b.day;

/// Zakázky: the jobs the user follows as a customer contact, and their inbox.
class JobsScreen extends ConsumerWidget {
  const JobsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context);
    final jobs = ref.watch(myProjectsProvider);
    final unread = ref.watch(notificationsProvider).value?.where((n) => n.readAt == null).length ?? 0;
    return RefreshIndicator(
      onRefresh: () async {
        ref.invalidate(notificationsProvider);
        ref.invalidate(myProjectsProvider);
        await ref.read(myProjectsProvider.future);
      },
      child: ListView(padding: const EdgeInsets.all(16), children: [
        Row(children: [
          Expanded(child: Text(t.tabJobs, style: Theme.of(context).textTheme.headlineSmall)),
          IconButton(
            key: const Key('inbox'),
            tooltip: t.inbox,
            onPressed: () =>
                Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const InboxScreen())),
            icon: Badge(isLabelVisible: unread > 0, label: Text('$unread'), child: const Icon(Icons.notifications)),
          ),
        ]),
        ...jobs.when(
          loading: () => [const Center(child: CircularProgressIndicator())],
          error: (e, _) => [Text(errorText(t, e))],
          data: (list) => [
            if (list.isEmpty) Padding(padding: const EdgeInsets.only(top: 24), child: Text(t.noJobs)),
            for (final p in list)
              Card(
                child: ListTile(
                  title: Text(p.title),
                  subtitle: Text(p.addressText),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () =>
                      Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => JobScreen(project: p))),
                ),
              ),
          ],
        ),
      ]),
    );
  }
}

/// One job for its customer: Dnes (who is on site and since when), Deník
/// by days, Osnova (plan 10, Průběh). Times, never places (A8).
class JobScreen extends ConsumerWidget {
  const JobScreen({super.key, required this.project});

  final api.CustomerProject project;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context);
    final shifts = ref.watch(projectShiftsProvider(project.id));
    final outline = ref.watch(projectOutlineProvider(project.id));
    final now = ref.watch(clockProvider)();
    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          title: Text(project.title),
          bottom: TabBar(tabs: [Tab(text: t.jobToday), Tab(text: t.jobDiary), Tab(text: t.jobOutline)]),
        ),
        body: TabBarView(children: [
          shifts.when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (e, _) => Center(child: Text(errorText(t, e))),
            data: (list) {
              final today = list.where((s) => _sameDay(s.plannedDate, now)).toList();
              return ListView(padding: const EdgeInsets.all(16), children: [
                if (today.isEmpty) Text(t.nobodyToday),
                for (final s in today) _TodayTile(shift: s),
              ]);
            },
          ),
          shifts.when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (e, _) => Center(child: Text(errorText(t, e))),
            data: (list) {
              final done = list.where((s) => s.checkInAt != null || s.photos.isNotEmpty || s.percentDone != null).toList()
                ..sort((a, b) => b.plannedDate.compareTo(a.plannedDate));
              return ListView(padding: const EdgeInsets.all(16), children: [
                if (done.isEmpty) Text(t.diaryEmpty),
                for (final s in done) _DiaryCard(projectId: project.id, shift: s),
              ]);
            },
          ),
          outline.when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (e, _) => Center(child: Text(errorText(t, e))),
            data: (nodes) => ListView(padding: const EdgeInsets.all(16), children: [
              for (final n in _ordered(nodes))
                ListTile(
                  contentPadding: EdgeInsets.only(left: 16.0 * n.$2),
                  dense: true,
                  title: Text(n.$1.title),
                  trailing: Text(nodeStatusLabel(t, n.$1.status),
                      style: TextStyle(color: n.$1.status == api.NodeStatus.done ? Palette.ok : null)),
                ),
            ]),
          ),
        ]),
      ),
    );
  }

  /// The outline as a tree in reading order, with depth.
  static List<(api.OutlineNode, int)> _ordered(List<api.OutlineNode> nodes) {
    final kids = <String?, List<api.OutlineNode>>{};
    for (final n in nodes) {
      kids.putIfAbsent(n.parentId, () => []).add(n);
    }
    for (final l in kids.values) {
      l.sort((a, b) => a.position.compareTo(b.position));
    }
    final out = <(api.OutlineNode, int)>[];
    void walk(String? parent, int depth) {
      for (final n in kids[parent] ?? const <api.OutlineNode>[]) {
        out.add((n, depth));
        walk(n.id, depth + 1);
      }
    }

    walk(null, 0);
    return out;
  }
}

class _TodayTile extends StatelessWidget {
  const _TodayTile({required this.shift});

  final api.CustomerShift shift;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final s = shift;
    final String line;
    if (s.checkOutAt != null) {
      line = t.wasOnSite(s.memberName, _time(context, s.checkInAt), _time(context, s.checkOutAt));
    } else if (s.checkInAt != null) {
      line = t.onSiteSince(s.memberName, _time(context, s.checkInAt));
    } else {
      line = t.comesAt(s.memberName, '${s.windowStart}–${s.windowEnd}');
    }
    return Card(
      key: Key('today-${s.id}'),
      child: ListTile(
        title: Text(line),
        subtitle: Text([
          if (s.nodeTitle != null) s.nodeTitle!,
          statusLabel(t, s.status),
          if (s.checkInAt != null && s.checkInVerified == false) t.arrivalUnverified,
        ].join(' · ')),
      ),
    );
  }
}

class _DiaryCard extends StatelessWidget {
  const _DiaryCard({required this.projectId, required this.shift});

  final String projectId;
  final api.CustomerShift shift;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final s = shift;
    return Card(
      key: Key('diary-${s.id}'),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('${dayLabel(context, s.plannedDate)} · ${s.memberName}', style: Theme.of(context).textTheme.titleMedium),
          if (s.checkInAt != null)
            Text(t.onSiteFromTo(_time(context, s.checkInAt), _time(context, s.checkOutAt))),
          if (s.percentDone != null) Text(t.percentDone(s.percentDone!)),
          if ((s.note ?? '').isNotEmpty) Text(s.note!),
          for (final task in s.tasksDone) Text('✓ $task'),
          for (final text in s.transcripts) Text('„$text“', style: const TextStyle(fontStyle: FontStyle.italic)),
          if (s.photos.isNotEmpty) ...[
            const SizedBox(height: 8),
            Wrap(spacing: 8, runSpacing: 8, children: [
              for (final p in s.photos) _Photo(projectId: projectId, photo: p),
            ]),
          ],
        ]),
      ),
    );
  }
}

class _Photo extends ConsumerWidget {
  const _Photo({required this.projectId, required this.photo});

  final String projectId;
  final api.CustomerPhoto photo;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context);
    final bytes = ref.watch(photoProvider((projectId, photo.id))).value;
    return Column(children: [
      SizedBox(
        width: 96,
        height: 72,
        child: bytes == null
            ? const ColoredBox(color: Palette.fill)
            : Image.memory(bytes,
                fit: BoxFit.cover, errorBuilder: (_, _, _) => const ColoredBox(color: Palette.fill)),
      ),
      Text(photoLabel(t, photo.kind), style: Theme.of(context).textTheme.bodySmall),
    ]);
  }
}

/// Oznámení: arrivals, departures and the summary of the day (A9).
class InboxScreen extends ConsumerStatefulWidget {
  const InboxScreen({super.key});

  @override
  ConsumerState<InboxScreen> createState() => _InboxScreenState();
}

class _InboxScreenState extends ConsumerState<InboxScreen> {
  @override
  void initState() {
    super.initState();
    // Opening the inbox reads what is in it.
    Future.microtask(() async {
      final list = await ref.read(notificationsProvider.future);
      if (list.any((n) => n.readAt == null)) {
        await ref.read(customerRepositoryProvider).markRead(list.first.createdAt);
        ref.invalidate(notificationsProvider);
      }
    });
  }

  String _text(AppLocalizations t, api.Notification n) {
    final p = n.payload;
    final name = '${p['member'] ?? ''}';
    DateTime? at(String k) => p[k] is String ? DateTime.tryParse(p[k] as String) : null;
    return switch (n.type) {
      'presence_check_in' => t.onSiteSince(name, _time(context, at('at'))),
      'presence_check_out' => t.leftAt(name, _time(context, at('at'))),
      'day_summary' => [
          t.daySummary(name, _time(context, at('check_in_at')), _time(context, at('check_out_at'))),
          if (p['percent_done'] is num) t.percentDone((p['percent_done'] as num).toInt()),
          t.photoCount((p['photos_before'] as num?)?.toInt() ?? 0, (p['photos_after'] as num?)?.toInt() ?? 0),
        ].join(' · '),
      _ => t.newNotification,
    };
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final list = ref.watch(notificationsProvider);
    return Scaffold(
      appBar: AppBar(title: Text(t.inbox)),
      body: list.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text(errorText(t, e))),
        data: (items) => ListView(padding: const EdgeInsets.all(16), children: [
          if (items.isEmpty) Text(t.inboxEmpty),
          for (final n in items)
            ListTile(
              key: Key('n-${n.id}'),
              leading: Icon(
                  switch (n.type) {
                    'day_summary' => Icons.summarize,
                    'presence_check_in' => Icons.login,
                    'presence_check_out' => Icons.logout,
                    _ => Icons.notifications,
                  },
                  color: n.readAt == null ? Palette.primary : Palette.muted),
              title: Text(_text(t, n)),
              subtitle: Text(
                  '${dayLabel(context, n.createdAt.toLocal())} ${_time(context, n.createdAt)}'),
            ),
        ]),
      ),
    );
  }
}
