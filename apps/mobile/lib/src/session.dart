import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Where the session token lives between launches: the platform keystore,
/// or memory in tests.
abstract class TokenStore {
  Future<String?> readToken();
  Future<void> writeToken(String? token);
}

class SecureTokenStore implements TokenStore {
  const SecureTokenStore();

  static const _key = 'session_token';
  static const _storage = FlutterSecureStorage(
    iOptions: IOSOptions(accessibility: KeychainAccessibility.first_unlock_this_device),
  );

  @override
  Future<String?> readToken() => _storage.read(key: _key);

  @override
  Future<void> writeToken(String? token) =>
      token == null ? _storage.delete(key: _key) : _storage.write(key: _key, value: token);
}

class MemoryTokenStore implements TokenStore {
  MemoryTokenStore([this.token]);

  String? token;

  @override
  Future<String?> readToken() async => token;

  @override
  Future<void> writeToken(String? token) async => this.token = token;
}

final tokenStoreProvider = Provider<TokenStore>((ref) => const SecureTokenStore());

/// The session restored before the first frame (main overrides it).
final initialSessionProvider = Provider<String?>((ref) => null);

/// A broken keystore means "signed out", never a crash.
Future<String?> restoreSession(TokenStore store) async {
  try {
    return await store.readToken();
  } catch (e) {
    debugPrint('session restore failed: $e');
    return null;
  }
}

/// The signed-in session token, null when signed out.
class AuthSession extends Notifier<String?> {
  @override
  String? build() => ref.read(initialSessionProvider);

  Future<void> signIn(String token) => _set(token);

  Future<void> signOut() => _set(null);

  Future<void> _set(String? token) async {
    state = token;
    try {
      await ref.read(tokenStoreProvider).writeToken(token);
    } catch (e) {
      debugPrint('token store failed: $e'); // works for this run only
    }
  }
}

final authSessionProvider = NotifierProvider<AuthSession, String?>(AuthSession.new);
