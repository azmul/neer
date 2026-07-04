/// Canonical route paths + names. Screens reference these constants only —
/// never raw path strings — so navigation stays refactor-safe.
abstract final class Routes {
  // ── Auth flow (no session required) ───────────────────────────
  static const splash = '/splash';
  static const login = '/login';
  static const verifyOtp = '/verify';

  // ── Full-screen flow (no bottom tab bar) ──────────────────────
  static const welcome = '/welcome';
  static const quiz = '/quiz';
  static const result = '/result';
  static const call = '/call';
  static const article = '/article';
  static const partner = '/partner';

  // ── Shell branches (bottom tab bar visible) ───────────────────
  static const home = '/home';
  static const book = '/book';
  static const chat = '/chat';
  static const reports = '/reports';
  static const profile = '/profile';

  // ── Nested under the Journey (home) branch — keep the tab bar ──
  static const subscribe = '/home/subscribe';
  static const tests = '/home/tests';
  static const prescription = '/home/prescription';
  static const referral = '/home/referral';
  static const learn = '/home/learn';
  static const checkin = '/home/checkin';
}
