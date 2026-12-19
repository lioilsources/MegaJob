import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:megajob_api/api.dart' as api;

import '../l10n/gen/app_localizations.dart';
import 'labels.dart';
import 'rating.dart';
import 'repository.dart';
import 'session.dart';

final privacyProvider = FutureProvider<api.Privacy>((ref) => ref.watch(repositoryProvider).privacy());

/// R10 Soukromí: whether coordinators see "busy" at times of other work (B2).
class PrivacyScreen extends ConsumerWidget {
  const PrivacyScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context);
    final p = ref.watch(privacyProvider);
    return ListView(padding: const EdgeInsets.all(16), children: [
      Text(t.privacy, style: Theme.of(context).textTheme.headlineSmall),
      const SizedBox(height: 8),
      Text(t.privacyLocation),
      const SizedBox(height: 16),
      p.when(
        loading: () => const LinearProgressIndicator(),
        error: (e, _) => Text(errorText(t, e)),
        data: (v) => SwitchListTile(
          key: const Key('busy-visible'),
          title: Text(t.busyVisible),
          subtitle: Text(t.busyVisibleNote),
          value: v.busyVisibleToMyCoordinators,
          onChanged: (on) async {
            try {
              await ref.read(repositoryProvider).setBusyVisible(on);
            } catch (e) {
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(errorText(t, e))));
              }
            }
            ref.invalidate(privacyProvider);
          },
        ),
      ),
      ListTile(
        key: const Key('rate-app'),
        leading: const Icon(Icons.star_outline),
        title: Text(t.rateApp),
        onTap: () => ref.read(ratingProvider).openStorePage(),
      ),
      const SizedBox(height: 32),
      OutlinedButton(
        onPressed: () => ref.read(authSessionProvider.notifier).signOut(),
        child: Text(t.signOut),
      ),
    ]);
  }
}
