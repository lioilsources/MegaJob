import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../l10n/gen/app_localizations.dart';
import 'app.dart';
import 'labels.dart';
import 'outbox.dart';

/// R09 Fronta odeslání: what waits for signal, and what the server refused.
class OutboxBanner extends ConsumerWidget {
  const OutboxBanner({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context);
    final box = ref.watch(outboxProvider);
    if (box.pending.isEmpty && box.refused.isEmpty) return const SizedBox.shrink();
    final loc = MaterialLocalizations.of(context);
    return Card(
      key: const Key('outbox'),
      color: Palette.fill,
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          if (box.pending.isNotEmpty)
            Row(children: [
              const Icon(Icons.cloud_off, color: Palette.warn),
              const SizedBox(width: 8),
              Expanded(child: Text(t.outboxPending(box.pending.length))),
              TextButton(
                key: const Key('send-now'),
                onPressed: box.sending ? null : () => ref.read(outboxProvider.notifier).flush(),
                child: Text(t.sendNow),
              ),
            ]),
          for (final e in box.refused)
            Row(children: [
              Expanded(
                child: Text(t.outboxRefused(
                    '${presenceLabel(t, e.kind)} ${loc.formatTimeOfDay(TimeOfDay.fromDateTime(e.capturedAt.toLocal()))}',
                    codeText(t, e.error ?? ''))),
              ),
              TextButton(onPressed: () => ref.read(outboxProvider.notifier).dismiss(e.key), child: Text(t.dismiss)),
            ]),
        ]),
      ),
    );
  }
}
