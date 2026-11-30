import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:megajob_api/api.dart' as api;

import '../l10n/gen/app_localizations.dart';
import 'app.dart';
import 'labels.dart';
import 'locator.dart';
import 'outbox.dart';
import 'recorder.dart';

/// Photos of each kind a closed entry needs (A7, checked again by the server).
const closePhotos = 2;

/// Zápis (plan 11.4 step 6): percent done, a voice note, material, tasks
/// done. Big controls and little typing; it works without signal. The entry
/// closes only with two photos before, two after and the percent (A7).
class DiaryScreen extends ConsumerStatefulWidget {
  const DiaryScreen({super.key, required this.shift});

  final api.CraftShift shift;

  @override
  ConsumerState<DiaryScreen> createState() => _DiaryScreenState();
}

class _DiaryScreenState extends ConsumerState<DiaryScreen> {
  late final Map<String, dynamic> _draft = ref.read(outboxProvider).draft(widget.shift.id);
  late int? _percent = _draft['percent_done'] as int?;
  late final _note = TextEditingController(text: _draft['note'] as String? ?? '');
  late final _material = TextEditingController(text: _draft['material'] as String? ?? '');
  late final Set<String> _tasks = {...?(_draft['tasks_done'] as List?)?.cast<String>()};
  bool _recording = false;
  bool _busy = false;

  @override
  void dispose() {
    _note.dispose();
    _material.dispose();
    super.dispose();
  }

  Future<void> _record() async {
    final t = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final rec = ref.read(recorderProvider);
    try {
      if (!_recording) {
        await rec.start();
        setState(() => _recording = true);
        return;
      }
      setState(() => _recording = false);
      final r = await rec.stop();
      if (r != null) {
        await ref
            .read(outboxProvider.notifier)
            .voiceNote(widget.shift.id, r.bytes, durationMs: r.durationMs, at: ref.read(clockProvider)());
      }
    } catch (e) {
      if (mounted) setState(() => _recording = false);
      messenger.showSnackBar(SnackBar(content: Text(errorText(t, e))));
    }
  }

  Future<void> _save({required bool close}) async {
    setState(() => _busy = true);
    final navigator = Navigator.of(context);
    await ref.read(outboxProvider.notifier).writeDiary(widget.shift.id, {
      if (_percent != null) 'percent_done': _percent,
      'note': _note.text.trim(),
      'material': _material.text.trim(),
      'tasks_done': [for (final task in widget.shift.tasks) if (_tasks.contains(task)) task],
      if (close) 'close': true,
    }, at: ref.read(clockProvider)());
    if (mounted) navigator.pop();
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final s = widget.shift;
    final box = ref.watch(outboxProvider);
    final before = box.photos(s.id, api.MediaKind.before);
    final after = box.photos(s.id, api.MediaKind.after);
    final closed = _draft['closed'] == true;
    final ready = before >= closePhotos && after >= closePhotos && _percent != null;
    return Scaffold(
      appBar: AppBar(title: Text(t.diaryTitle)),
      body: ListView(padding: const EdgeInsets.all(16), children: [
        Text(s.nodeTitle ?? s.projectTitle, style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: 16),
        Text(_percent == null ? t.percentAsk : t.percentDone(_percent!), key: const Key('percent-label'),
            style: Theme.of(context).textTheme.titleLarge),
        Slider(
          key: const Key('percent'),
          value: (_percent ?? 0).toDouble(),
          max: 100,
          divisions: 10,
          label: '${_percent ?? 0} %',
          onChanged: closed ? null : (v) => setState(() => _percent = v.round()),
        ),
        const SizedBox(height: 8),
        FilledButton.tonalIcon(
          key: const Key('record'),
          onPressed: closed ? null : _record,
          icon: Icon(_recording ? Icons.stop : Icons.mic),
          label: Text(_recording ? t.recordStop : t.recordStart),
          style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(56)),
        ),
        const SizedBox(height: 4),
        Text(t.voiceNotes(box.voiceNotes(s.id)), key: const Key('voice-count')),
        const SizedBox(height: 16),
        TextField(
            key: const Key('diary-note'),
            controller: _note,
            enabled: !closed,
            maxLength: 4000,
            maxLines: 3,
            minLines: 1,
            decoration: InputDecoration(labelText: t.diaryNote)),
        TextField(
            key: const Key('diary-material'),
            controller: _material,
            enabled: !closed,
            maxLength: 2000,
            decoration: InputDecoration(labelText: t.diaryMaterial)),
        for (final task in s.tasks)
          CheckboxListTile(
            value: _tasks.contains(task),
            title: Text(task),
            onChanged: closed ? null : (v) => setState(() => v == true ? _tasks.add(task) : _tasks.remove(task)),
          ),
        const SizedBox(height: 16),
        Text(t.photoCount(before, after)),
        if (!ready && !closed)
          Text(t.closeNeeds, key: const Key('close-needs'), style: const TextStyle(color: Palette.warn)),
        if (closed) Text(t.diaryClosed, key: const Key('diary-closed'), style: const TextStyle(color: Palette.ok)),
        const SizedBox(height: 16),
        if (!closed) ...[
          OutlinedButton(
            key: const Key('diary-save'),
            onPressed: _busy || _recording ? null : () => _save(close: false),
            child: Text(t.save),
          ),
          const SizedBox(height: 8),
          FilledButton(
            key: const Key('diary-close'),
            onPressed: _busy || _recording || !ready ? null : () => _save(close: true),
            child: Text(t.diaryClose),
          ),
        ],
      ]),
    );
  }
}
