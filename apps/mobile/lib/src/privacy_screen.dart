import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:megajob_api/api.dart' as api;

import '../l10n/gen/app_localizations.dart';
import 'labels.dart';
import 'rating.dart';
import 'repository.dart';
import 'session.dart';

final privacyProvider = FutureProvider<api.Privacy>((ref) => ref.watch(repositoryProvider).privacy());

final meProvider = FutureProvider<api.Me>((ref) => ref.watch(repositoryProvider).me());

/// The person's own name: what coordinators and customers see instead of
/// the phone number. It starts as the name from the invitation, if any.
class NameForm extends ConsumerStatefulWidget {
  const NameForm({super.key, required this.name});

  final String name;

  @override
  ConsumerState<NameForm> createState() => _NameFormState();
}

class _NameFormState extends ConsumerState<NameForm> {
  late final _name = TextEditingController(text: widget.name);
  bool _busy = false;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final t = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _busy = true);
    var text = t.nameSaved;
    var saved = false;
    try {
      final me = await ref.read(repositoryProvider).setName(_name.text.trim());
      _name.text = me.name;
      saved = true;
    } catch (e) {
      text = errorText(t, e);
    }
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(text)));
    if (!mounted) return;
    setState(() => _busy = false);
    // Last: the screen reads the name from here when it is opened again.
    if (saved) ref.invalidate(meProvider);
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      TextField(
        key: const Key('my-name'),
        controller: _name,
        maxLength: 100,
        textCapitalization: TextCapitalization.words,
        autofillHints: const [AutofillHints.name],
        decoration: InputDecoration(labelText: t.myName, helperText: t.myNameNote, helperMaxLines: 2),
        onSubmitted: (_) => _busy ? null : _save(),
      ),
      Align(
        alignment: Alignment.centerLeft,
        child: FilledButton(
          key: const Key('name-save'),
          onPressed: _busy ? null : _save,
          child: Text(t.save),
        ),
      ),
    ]);
  }
}

/// Já: the person's name and R10 Soukromí, whether coordinators see "busy"
/// at times of other work (B2).
class PrivacyScreen extends ConsumerWidget {
  const PrivacyScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context);
    final p = ref.watch(privacyProvider);
    final me = ref.watch(meProvider);
    return ListView(padding: const EdgeInsets.all(16), children: [
      me.when(
        loading: () => const LinearProgressIndicator(),
        error: (e, _) => Text(errorText(t, e)),
        data: (v) => NameForm(key: ValueKey(v.id), name: v.name),
      ),
      const SizedBox(height: 24),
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
        onPressed: () =>
            signOutEverywhere(ref.read(repositoryProvider), ref.read(authSessionProvider.notifier)),
        child: Text(t.signOut),
      ),
    ]);
  }
}
