import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// A persisted session (auth token + the phone it belongs to).
typedef Session = ({String token, String phone});

/// Abstraction over secure persistence of the session, so the auth layer is
/// decoupled from the storage mechanism (and easily faked in tests).
abstract interface class TokenStore {
  Future<Session?> read();
  Future<void> write(Session session);
  Future<void> clear();
}

/// Keychain/Keystore-backed implementation.
class SecureTokenStore implements TokenStore {
  SecureTokenStore([FlutterSecureStorage? storage])
      : _storage = storage ?? const FlutterSecureStorage();

  final FlutterSecureStorage _storage;

  static const _kToken = 'auth_token';
  static const _kPhone = 'auth_phone';

  @override
  Future<Session?> read() async {
    final token = await _storage.read(key: _kToken);
    if (token == null || token.isEmpty) return null;
    final phone = await _storage.read(key: _kPhone) ?? '';
    return (token: token, phone: phone);
  }

  @override
  Future<void> write(Session session) async {
    await _storage.write(key: _kToken, value: session.token);
    await _storage.write(key: _kPhone, value: session.phone);
  }

  @override
  Future<void> clear() async {
    await _storage.delete(key: _kToken);
    await _storage.delete(key: _kPhone);
  }
}

/// Injectable token store (override in tests with an in-memory fake).
final tokenStoreProvider = Provider<TokenStore>((_) => SecureTokenStore());
