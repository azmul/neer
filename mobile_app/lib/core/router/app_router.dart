import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../providers/auth_provider.dart';
import '../../screens/article/article_screen.dart';
import '../../screens/auth/login_screen.dart';
import '../../screens/auth/otp_screen.dart';
import '../../screens/auth/splash_screen.dart';
import '../../screens/book/book_screen.dart';
import '../../screens/call/call_screen.dart';
import '../../screens/checkin/checkin_screen.dart';
import '../../screens/chat/chat_screen.dart';
import '../../screens/home/home_screen.dart';
import '../../screens/learn/learn_screen.dart';
import '../../screens/partner/partner_screen.dart';
import '../../screens/prescription/prescription_screen.dart';
import '../../screens/profile/profile_screen.dart';
import '../../screens/quiz/quiz_screen.dart';
import '../../screens/referral/referral_screen.dart';
import '../../screens/reports/reports_screen.dart';
import '../../screens/result/result_screen.dart';
import '../../screens/shell/main_shell.dart';
import '../../screens/subscribe/subscribe_screen.dart';
import '../../screens/tests/tests_screen.dart';
import '../../screens/welcome/welcome_screen.dart';
import '../utils/page_transitions.dart';
import 'route_names.dart';

final _rootKey = GlobalKey<NavigatorState>(debugLabel: 'root');

/// The auth routes; visiting any of these while signed out is allowed.
const _authRoutes = {Routes.splash, Routes.login, Routes.verifyOtp};

/// App-wide [GoRouter], rebuilt with an auth-aware redirect. It refreshes when
/// the session changes and gates the app behind login.
final routerProvider = Provider<GoRouter>((ref) {
  // Bridge the auth status to a Listenable so go_router re-runs its redirect.
  final refresh = ValueNotifier<AuthStatus>(
    ref.read(authControllerProvider).status,
  );
  ref.listen(authControllerProvider, (_, next) => refresh.value = next.status);
  ref.onDispose(refresh.dispose);

  return GoRouter(
    navigatorKey: _rootKey,
    initialLocation: Routes.splash,
    refreshListenable: refresh,
    redirect: (context, state) {
      final status = ref.read(authControllerProvider).status;
      final loc = state.matchedLocation;
      final onAuthRoute = _authRoutes.contains(loc);

      switch (status) {
        case AuthStatus.unknown:
          // Still restoring the session — wait on the splash.
          return loc == Routes.splash ? null : Routes.splash;
        case AuthStatus.unauthenticated:
          // Signed out → only auth routes are reachable.
          return onAuthRoute && loc != Routes.splash ? null : Routes.login;
        case AuthStatus.authenticated:
          // Signed in → keep auth routes out of reach.
          return onAuthRoute ? Routes.welcome : null;
      }
    },
    routes: [
      // ── Auth flow ─────────────────────────────────────────────
      GoRoute(
        path: Routes.splash,
        builder: (c, s) => const SplashScreen(),
      ),
      GoRoute(
        path: Routes.login,
        pageBuilder: (c, s) =>
            AppTransitions.fadeUp(key: s.pageKey, child: const LoginScreen()),
      ),
      GoRoute(
        path: Routes.verifyOtp,
        pageBuilder: (c, s) => AppTransitions.fadeUp(
          key: s.pageKey,
          child: OtpScreen(
            phone: s.uri.queryParameters['phone'] ?? '',
            devCode: s.uri.queryParameters['dev'],
          ),
        ),
      ),

      // ── Full-screen onboarding flow (no tab bar) ────────────────
      GoRoute(
        path: Routes.welcome,
        pageBuilder: (c, s) =>
            AppTransitions.fadeUp(key: s.pageKey, child: const WelcomeScreen()),
      ),
    GoRoute(
      path: Routes.quiz,
      pageBuilder: (c, s) =>
          AppTransitions.fadeUp(key: s.pageKey, child: const QuizScreen()),
    ),
    GoRoute(
      path: Routes.result,
      pageBuilder: (c, s) =>
          AppTransitions.fadeUp(key: s.pageKey, child: const ResultScreen()),
    ),

    // ── Full-screen overlays (cover the tab bar) ────────────────
    GoRoute(
      path: Routes.call,
      pageBuilder: (c, s) => AppTransitions.modal(
        key: s.pageKey,
        child: CallScreen(
          appointmentId: s.uri.queryParameters['appointmentId'] ?? '',
        ),
      ),
    ),
    GoRoute(
      path: Routes.article,
      pageBuilder: (c, s) => AppTransitions.modal(
        key: s.pageKey,
        child: ArticleScreen(
          articleId: s.uri.queryParameters['id'] ?? 'start',
        ),
      ),
    ),
    GoRoute(
      path: Routes.partner,
      pageBuilder: (c, s) =>
          AppTransitions.modal(key: s.pageKey, child: const PartnerScreen()),
    ),

    // ── Bottom-nav shell (5 branches) ───────────────────────────
    StatefulShellRoute.indexedStack(
      builder: (context, state, navigationShell) =>
          MainShell(navigationShell: navigationShell),
      branches: [
        // 0 · Journey + nested screens that keep the tab bar visible.
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: Routes.home,
              pageBuilder: (c, s) =>
                  const NoTransitionPage(child: HomeScreen()),
              routes: [
                GoRoute(
                  path: 'subscribe',
                  pageBuilder: (c, s) => AppTransitions.fadeUp(
                    key: s.pageKey,
                    child: const SubscribeScreen(),
                  ),
                ),
                GoRoute(
                  path: 'tests',
                  pageBuilder: (c, s) => AppTransitions.fadeUp(
                    key: s.pageKey,
                    child: const TestsScreen(),
                  ),
                ),
                GoRoute(
                  path: 'prescription',
                  pageBuilder: (c, s) => AppTransitions.fadeUp(
                    key: s.pageKey,
                    child: const PrescriptionScreen(),
                  ),
                ),
                GoRoute(
                  path: 'referral',
                  pageBuilder: (c, s) => AppTransitions.fadeUp(
                    key: s.pageKey,
                    child: const ReferralScreen(),
                  ),
                ),
                GoRoute(
                  path: 'learn',
                  pageBuilder: (c, s) => AppTransitions.fadeUp(
                    key: s.pageKey,
                    child: const LearnScreen(),
                  ),
                ),
                GoRoute(
                  path: 'checkin',
                  pageBuilder: (c, s) => AppTransitions.fadeUp(
                    key: s.pageKey,
                    child: const CheckinScreen(),
                  ),
                ),
              ],
            ),
          ],
        ),
        // 1 · Booking
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: Routes.book,
              pageBuilder: (c, s) =>
                  const NoTransitionPage(child: BookScreen()),
            ),
          ],
        ),
        // 2 · Support chat
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: Routes.chat,
              pageBuilder: (c, s) =>
                  const NoTransitionPage(child: ChatScreen()),
            ),
          ],
        ),
        // 3 · Reports
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: Routes.reports,
              pageBuilder: (c, s) =>
                  const NoTransitionPage(child: ReportsScreen()),
            ),
          ],
        ),
        // 4 · Profile
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: Routes.profile,
              pageBuilder: (c, s) =>
                  const NoTransitionPage(child: ProfileScreen()),
            ),
          ],
        ),
      ],
    ),
  ],
  );
});
