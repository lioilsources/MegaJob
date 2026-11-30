import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'src/app.dart';
import 'src/config.dart';
import 'src/session.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // A release build without API_URL fails at start instead of talking to localhost.
  final apiUrl = defaultApiUrl();
  const store = SecureTokenStore();
  final token = await restoreSession(store);
  runApp(ProviderScope(
    overrides: [
      apiBaseUrlProvider.overrideWithValue(apiUrl),
      tokenStoreProvider.overrideWithValue(store),
      initialSessionProvider.overrideWithValue(token),
    ],
    child: const MegaJobApp(),
  ));
}
