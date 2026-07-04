import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/services/token_store.dart';
import 'data_providers.dart';

/// Where the auth flow currently stands.
enum AuthStatus {
  /// Startup: still restoring any persisted token.
  unknown,
  authenticated,
  unauthenticated,
}

/// Immutable auth state: status + (when signed in) token and phone.
class AuthState {
  const AuthState({required this.status, this.token, this.phone});

  final AuthStatus status;
  final String? token;
  final String? phone;

  const AuthState.unknown() : this(status: AuthStatus.unknown);
  const AuthState.signedOut() : this(status: AuthStatus.unauthenticated);

  bool get isAuthenticated => status == AuthStatus.authenticated;
}

/// Owns the session: restores a persisted token on launch, drives the OTP
/// login flow, and clears everything on logout. The token is exposed via
/// [AuthState.token], which [repositoryProvider] watches.
class AuthController extends Notifier<AuthState> {
  TokenStore get _store => ref.read(tokenStoreProvider);

  @override
  AuthState build() {
    // Kick off restore; state flips to authenticated/unauthenticated when done.
    Future(_restore);
    return const AuthState.unknown();
  }

  Future<void> _restore() async {
    final session = await _store.read();
    state = session != null
        ? AuthState(
            status: AuthStatus.authenticated,
            token: session.token,
            phone: session.phone,
          )
        : const AuthState.signedOut();
  }

  /// Requests an OTP; returns the dev-mode code (backend echoes it locally).
  Future<String?> requestOtp(String phone) =>
      ref.read(repositoryProvider).requestOtp(phone);

  /// Verifies the code and, on success, persists the token and signs in.
  Future<void> verifyOtp(String phone, String code) async {
    final result = await ref.read(repositoryProvider).verifyOtp(phone, code);
    final session = (token: result.token, phone: result.user.phone);
    await _store.write(session);
    state = AuthState(
      status: AuthStatus.authenticated,
      token: session.token,
      phone: session.phone,
    );
  }

  /// Clears the session (also invoked automatically on a 401 from the API).
  Future<void> logout() async {
    if (state.status == AuthStatus.unauthenticated) return;
    await _store.clear();
    state = const AuthState.signedOut();
  }
}

final authControllerProvider =
    NotifierProvider<AuthController, AuthState>(AuthController.new);
