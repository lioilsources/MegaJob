import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../l10n/gen/app_localizations.dart';
import 'labels.dart';
import 'repository.dart';
import 'session.dart';

/// R01 Přihlášení: e-mail or phone, then the code from the message.
class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _phone = TextEditingController();
  final _code = TextEditingController();
  bool _sent = false, _busy = false;
  String? _error;

  @override
  void dispose() {
    _phone.dispose();
    _code.dispose();
    super.dispose();
  }

  Future<void> _run(Future<void> Function() fn) async {
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await fn();
    } catch (e) {
      if (mounted) setState(() => _error = errorText(AppLocalizations.of(context), e));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  String get _locale => Localizations.localeOf(context).languageCode;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final repo = ref.read(repositoryProvider);
    return Scaffold(
      body: SafeArea(
        child: ListView(padding: const EdgeInsets.all(24), children: [
          const SizedBox(height: 48),
          Text(t.appName, style: Theme.of(context).textTheme.headlineMedium),
          const SizedBox(height: 8),
          Text(t.loginIntro),
          const SizedBox(height: 24),
          TextField(
            key: const Key('phone'),
            controller: _phone,
            enabled: !_sent,
            keyboardType: TextInputType.emailAddress,
            autocorrect: false,
            autofillHints: const [AutofillHints.email, AutofillHints.telephoneNumber],
            decoration: InputDecoration(labelText: t.phoneOrEmail, border: const OutlineInputBorder()),
          ),
          if (_sent) ...[
            const SizedBox(height: 16),
            Text(t.codeSent(_phone.text)),
            const SizedBox(height: 8),
            TextField(
              key: const Key('code'),
              controller: _code,
              keyboardType: TextInputType.number,
              autofillHints: const [AutofillHints.oneTimeCode],
              decoration: InputDecoration(labelText: t.code, border: const OutlineInputBorder()),
            ),
          ],
          const SizedBox(height: 16),
          if (_error != null) Text(_error!, style: TextStyle(color: Theme.of(context).colorScheme.error)),
          const SizedBox(height: 8),
          FilledButton(
            key: const Key('submit'),
            onPressed: _busy
                ? null
                : () => _run(() async {
                      if (!_sent) {
                        await repo.requestCode(_phone.text.trim(), _locale);
                        if (mounted) setState(() => _sent = true);
                      } else {
                        final token = await repo.verify(_phone.text.trim(), _code.text.trim(), _locale);
                        await ref.read(authSessionProvider.notifier).signIn(token);
                      }
                    }),
            child: Text(_sent ? t.signIn : t.sendCode),
          ),
          if (_sent)
            TextButton(onPressed: _busy ? null : () => setState(() => _sent = false), child: Text(t.otherNumber)),
        ]),
      ),
    );
  }
}
