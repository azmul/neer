// Smoke test for the নীড় app shell.
//
// With auth gating, a signed-out launch boots to the login screen. Verifies
// the app renders the brand wordmark and the "send code" CTA — a cheap guard
// against router/theme/auth-redirect regressions.

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:neer/app.dart';
import 'package:neer/data/services/token_store.dart';

/// In-memory TokenStore so tests don't touch platform secure storage.
class FakeTokenStore implements TokenStore {
  Session? _session;
  FakeTokenStore([this._session]);

  @override
  Future<Session?> read() async => _session;
  @override
  Future<void> write(Session session) async => _session = session;
  @override
  Future<void> clear() async => _session = null;
}

void main() {
  testWidgets('boots to the login screen with brand + send-code CTA',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          tokenStoreProvider.overrideWithValue(FakeTokenStore()), // signed out
        ],
        child: const NeerApp(),
      ),
    );
    await tester.pumpAndSettle();

    // Brand wordmark rendered in the login header.
    expect(find.text('নীড়'), findsWidgets);
    // Primary "send code" call to action.
    expect(find.text('কোড পাঠান'), findsOneWidget);
  });
}
