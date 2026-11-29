import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../l10n/gen/app_localizations.dart';
import 'labels.dart';
import 'repository.dart';
import 'shift_card.dart';
import 'today_screen.dart';

DateTime mondayOf(DateTime d) {
  final day = DateTime(d.year, d.month, d.day);
  return day.subtract(Duration(days: day.weekday - 1));
}

/// R08 Kalendář: one week, every day with its shifts.
class CalendarScreen extends ConsumerStatefulWidget {
  const CalendarScreen({super.key, this.now});

  final DateTime? now;

  @override
  ConsumerState<CalendarScreen> createState() => _CalendarScreenState();
}

class _CalendarScreenState extends ConsumerState<CalendarScreen> {
  late DateTime _monday = mondayOf(widget.now ?? DateTime.now());

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final week = ref.watch(weekShiftsProvider(_monday));
    return Column(children: [
      Row(children: [
        IconButton(
            tooltip: t.previousWeek,
            icon: const Icon(Icons.chevron_left),
            onPressed: () => setState(() => _monday = _monday.subtract(const Duration(days: 7)))),
        Expanded(
            child: Text(t.weekOf(dayLabel(context, _monday)),
                textAlign: TextAlign.center, style: Theme.of(context).textTheme.titleMedium)),
        IconButton(
            tooltip: t.nextWeek,
            icon: const Icon(Icons.chevron_right),
            onPressed: () => setState(() => _monday = _monday.add(const Duration(days: 7)))),
      ]),
      Expanded(
        child: week.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (e, _) => Center(child: Text(errorText(t, e))),
          data: (list) {
            final days = byDay(list);
            return ListView(padding: const EdgeInsets.symmetric(horizontal: 16), children: [
              for (var i = 0; i < 7; i++) ...[
                const SizedBox(height: 12),
                Text(dayLabel(context, _monday.add(Duration(days: i))), style: Theme.of(context).textTheme.titleSmall),
                for (final s in days[_monday.add(Duration(days: i))] ?? const [])
                  ShiftCard(shift: s, onTap: () => openShift(context, s)),
                if ((days[_monday.add(Duration(days: i))] ?? const []).isEmpty)
                  Text(t.free, style: Theme.of(context).textTheme.bodySmall),
              ],
            ]);
          },
        ),
      ),
    ]);
  }
}
