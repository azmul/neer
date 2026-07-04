import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/config/api_config.dart';
import '../data/services/neer_repository.dart';
import '../models/appointment.dart';
import '../models/article.dart';
import '../models/clinic.dart';
import '../models/daily_log.dart';
import '../models/doctor.dart';
import '../models/medication_reminder.dart';
import '../models/today.dart';
import '../models/journey_step.dart';
import '../models/lab_test.dart';
import '../models/package.dart';
import '../models/prescription.dart';
import '../models/quiz_question.dart';
import '../models/report_file.dart';
import '../models/time_slot.dart';
import '../models/user_profile.dart';
import 'auth_provider.dart';

/// Single source of the backend client (Gin REST API). Rebuilds when the auth
/// token changes so protected requests carry `Authorization: Bearer <token>`
/// and dependent data providers refetch after login/logout. A 401 on any
/// protected request logs the user out (stale/expired session).
final repositoryProvider = Provider<NeerRepository>((ref) {
  final token = ref.watch(authControllerProvider.select((s) => s.token));
  return NeerRepository(
    baseUrl: ApiConfig.baseUrl,
    token: token,
    onUnauthorized: () => ref.read(authControllerProvider.notifier).logout(),
  );
});

// ── Read-only async data, each backed by the repository ───────────
//
// Screen-scoped catalog/record reads use `.autoDispose`: they free their cache
// when no screen is watching and refetch on return (via `ref.invalidate`).
// Providers consumed by long-lived notifiers (tests/quiz/chat) stay cached so
// those notifiers keep a stable dependency.

final doctorsProvider = FutureProvider.autoDispose<List<Doctor>>(
  (ref) => ref.watch(repositoryProvider).fetchDoctors(),
);

final slotsProvider = FutureProvider.autoDispose<List<TimeSlot>>(
  (ref) => ref.watch(repositoryProvider).fetchSlots(),
);

final packagesProvider = FutureProvider.autoDispose<List<Package>>(
  (ref) => ref.watch(repositoryProvider).fetchPackages(),
);

final journeyProvider = FutureProvider.autoDispose<List<JourneyStep>>(
  (ref) => ref.watch(repositoryProvider).fetchJourney(),
);

final reportsProvider =
    FutureProvider.autoDispose<({List<ReportFile> files, String note})>(
  (ref) => ref.watch(repositoryProvider).fetchReports(),
);

final articlesProvider = FutureProvider.autoDispose<List<Article>>(
  (ref) => ref.watch(repositoryProvider).fetchArticles(),
);

final clinicsProvider =
    FutureProvider.autoDispose<({List<Clinic> clinics, String transparency})>(
  (ref) => ref.watch(repositoryProvider).fetchClinics(),
);

final prescriptionProvider = FutureProvider.autoDispose<Prescription>(
  (ref) => ref.watch(repositoryProvider).fetchPrescription(),
);

final profileProvider = FutureProvider.autoDispose<UserProfile>(
  (ref) => ref.watch(repositoryProvider).fetchProfile(),
);

/// Screening-quiz questions (drives the quiz notifier + screen loader). Kept
/// alive because [quizProvider] (a long-lived notifier) depends on it.
final quizQuestionsProvider = FutureProvider<List<QuizQuestion>>(
  (ref) => ref.watch(repositoryProvider).fetchQuiz(),
);

/// Test catalog (drives the tests notifier's default selection). Kept alive.
final testsListProvider = FutureProvider<List<LabTest>>(
  (ref) => ref.watch(repositoryProvider).fetchTests(),
);

/// Care-coordinator chat seed (initial thread + coordinator identity). Kept
/// alive because [chatProvider] depends on it.
final chatSeedProvider = FutureProvider<ChatSeed>(
  (ref) => ref.watch(repositoryProvider).fetchChat(),
);

/// The user's persisted appointments (most recent first).
final appointmentsProvider = FutureProvider.autoDispose<List<Appointment>>(
  (ref) => ref.watch(repositoryProvider).fetchAppointments(),
);

/// The user's daily check-in history (most recent first).
final dailyLogsProvider = FutureProvider.autoDispose<List<DailyLog>>(
  (ref) => ref.watch(repositoryProvider).fetchDailyLogs(),
);

/// Medication reminders + today's taken counts and rolling adherence.
final medicationsProvider = FutureProvider.autoDispose<
    ({List<MedicationReminder> items, int adherencePct})>(
  (ref) => ref.watch(repositoryProvider).fetchMedications(),
);

/// Home "today" aggregate (check-in status, meds due/taken, next appointment).
final todayProvider = FutureProvider.autoDispose<Today>(
  (ref) => ref.watch(repositoryProvider).fetchToday(),
);
