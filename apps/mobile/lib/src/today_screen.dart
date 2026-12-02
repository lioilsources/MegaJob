import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:megajob_api/api.dart' as api;

import '../l10n/gen/app_localizations.dart';
import 'labels.dart';
import 'outbox_banner.dart';
import 'repository.dart';
import 'shift_card.dart';
import 'shift_screen.dart';

/// Groups shifts by day, in order.
Map<DateTime, List<api.CraftShift>> byDay(List<api.CraftShift> shifts) {
  final out = <DateTime, List<api.CraftShift>>{};
  for (final s in shifts) {
    final d = DateTime(s.plannedDate.year, s.plannedDate.month, s.plannedDate.day);
    out.putIfAbsent(d, () => []).add(s);
  }
  return out;
}

void openShift(BuildContext context, api.CraftShift s) =>
    Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => ShiftScreen(shift: s)));

/// R02 Dnes: the shifts of every coordinator in one list (B2), offers first.
class TodayScreen extends ConsumerWidget {
  const TodayScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context);
    final shifts = ref.watch(upcomingShiftsProvider);
    return RefreshIndicator(
      onRefresh: () => ref.refresh(upcomingShiftsProvider.future),
      child: shifts.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => ListView(padding: const EdgeInsets.all(16), children: [
          const OutboxBanner(),
          Padding(padding: const EdgeInsets.all(8), child: Text(errorText(t, e))),
        ]),
        data: (list) {
          final offers = list.where((s) => s.status == api.ShiftStatus.offered).toList();
          final taken = list.where((s) => s.status != api.ShiftStatus.offered && s.status != api.ShiftStatus.declined);
          final days = byDay(taken.toList());
          return ListView(padding: const EdgeInsets.all(16), children: [
            Text(t.tabToday, style: Theme.of(context).textTheme.headlineSmall),
            const OutboxBanner(),
            if (list.isEmpty) Padding(padding: const EdgeInsets.only(top: 24), child: Text(t.noShifts)),
            if (offers.isNotEmpty) ...[
              const SizedBox(height: 16),
              Text(t.offers(offers.length), style: Theme.of(context).textTheme.titleMedium),
              for (final s in offers) ShiftCard(shift: s, onTap: () => openShift(context, s)),
            ],
            for (final e in days.entries) ...[
              const SizedBox(height: 16),
              Text(dayLabel(context, e.key), style: Theme.of(context).textTheme.titleMedium),
              for (final s in e.value) ShiftCard(shift: s, onTap: () => openShift(context, s)),
            ],
          ]);
        },
      ),
    );
  }
}
