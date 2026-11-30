import 'package:material_ui/material_ui.dart';
import 'package:megajob_api/api.dart' as api;

import '../l10n/gen/app_localizations.dart';
import 'labels.dart';

/// One shift in a list: time, job, client, status. Tentative ones have a
/// dashed look in the sketches; here a lighter outline.
class ShiftCard extends StatelessWidget {
  const ShiftCard({super.key, required this.shift, this.onTap});

  final api.CraftShift shift;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final s = shift;
    final color = statusColor(s.status);
    final tentative = s.status == api.ShiftStatus.held || s.status == api.ShiftStatus.offered;
    return Card(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: tentative ? color.withValues(alpha: 0.5) : color, width: tentative ? 1 : 2),
      ),
      child: ListTile(
        onTap: onTap,
        title: Text('${s.windowStart}–${s.windowEnd} · ${s.nodeTitle ?? s.projectTitle}'),
        subtitle: Text([s.workspaceName, s.addressText ?? s.projectTitle].join(' · ')),
        trailing: Chip(
          label: Text(statusLabel(t, s.status)),
          labelStyle: TextStyle(color: color),
          side: BorderSide(color: color),
        ),
      ),
    );
  }
}
