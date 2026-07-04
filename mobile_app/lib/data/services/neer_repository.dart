import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart' show MediaType;

import '../../models/appointment.dart';
import '../../models/article.dart';
import '../../models/chat_message.dart';
import '../../models/clinic.dart';
import '../../models/daily_log.dart';
import '../../models/doctor.dart';
import '../../models/medication_reminder.dart';
import '../../models/today.dart';
import '../../models/journey_step.dart';
import '../../models/lab_test.dart';
import '../../models/package.dart';
import '../../models/prescription.dart';
import '../../models/quiz_question.dart';
import '../../models/report_file.dart';
import '../../models/time_slot.dart';
import '../../models/user_profile.dart';

/// Seed payload for the care-coordinator chat: the initial thread plus the
/// coordinator's identity. Replies are fetched on demand from the backend.
typedef ChatSeed = ({
  List<ChatMessage> messages,
  String coordinatorName,
  String coordinatorStatus,
});

/// A verified account returned by the auth endpoints.
typedef AuthUser = ({String id, String phone, String role});

/// Result of a successful OTP verification.
typedef AuthResult = ({String token, AuthUser user});

/// A Daily.co video session for an appointment. [live] is false in dev-stub
/// mode (backend has no Daily API key), so the UI can degrade gracefully.
typedef CallSession = ({String roomUrl, String token, bool live});

/// Talks to the Gin backend over HTTP. Every method mirrors the shape the
/// screens/providers expect, so the UI is agnostic to the data source.
class NeerRepository {
  NeerRepository({
    required this.baseUrl,
    this.token,
    this.onUnauthorized,
    http.Client? client,
  }) : _client = client ?? http.Client();

  /// Backend origin, e.g. `http://localhost:8080` (see `ApiConfig`).
  final String baseUrl;

  /// Bearer token sent on protected requests (null before login).
  final String? token;

  /// Invoked when a protected request returns 401 (expired/revoked session),
  /// so the app can log the user out. Not called for the auth endpoints.
  final void Function()? onUnauthorized;

  final http.Client _client;

  static const _apiPrefix = '/api/v1';

  Uri _uri(String path) => Uri.parse('$baseUrl$_apiPrefix$path');

  Map<String, String> get _headers => {
        'Content-Type': 'application/json',
        if (token != null) 'Authorization': 'Bearer $token',
      };

  /// GETs [path] and returns the decoded JSON body, or throws on a non-200.
  /// A 401 triggers [onUnauthorized] (stale session) before throwing.
  Future<dynamic> _get(String path) async {
    final res = await _client.get(_uri(path), headers: _headers);
    if (res.statusCode == 401) {
      onUnauthorized?.call();
    }
    if (res.statusCode != 200) {
      throw NeerApiException(path, res.statusCode);
    }
    return jsonDecode(utf8.decode(res.bodyBytes));
  }

  List<Map<String, dynamic>> _asList(dynamic body) =>
      (body as List).cast<Map<String, dynamic>>();

  Future<List<Doctor>> fetchDoctors() async =>
      _asList(await _get('/doctors')).map(Doctor.fromJson).toList();

  Future<List<TimeSlot>> fetchSlots() async =>
      _asList(await _get('/slots')).map(TimeSlot.fromJson).toList();

  Future<List<Package>> fetchPackages() async =>
      _asList(await _get('/packages')).map(Package.fromJson).toList();

  Future<List<JourneyStep>> fetchJourney() async =>
      _asList(await _get('/journey')).map(JourneyStep.fromJson).toList();

  Future<({List<ReportFile> files, String note})> fetchReports() async {
    final body = await _get('/reports') as Map<String, dynamic>;
    return (
      files: _asList(body['files']).map(ReportFile.fromJson).toList(),
      note: body['note'] as String? ?? '',
    );
  }

  Future<List<Article>> fetchArticles() async =>
      _asList(await _get('/articles')).map(Article.fromJson).toList();

  Future<List<LabTest>> fetchTests() async =>
      _asList(await _get('/tests')).map(LabTest.fromJson).toList();

  Future<({List<Clinic> clinics, String transparency})> fetchClinics() async {
    final body = await _get('/clinics') as Map<String, dynamic>;
    return (
      clinics: _asList(body['clinics']).map(Clinic.fromJson).toList(),
      transparency: body['transparency'] as String? ?? '',
    );
  }

  Future<Prescription> fetchPrescription() async =>
      Prescription.fromJson(await _get('/prescription') as Map<String, dynamic>);

  Future<UserProfile> fetchProfile() async =>
      UserProfile.fromJson(await _get('/profile') as Map<String, dynamic>);

  Future<List<QuizQuestion>> fetchQuiz() async =>
      _asList(await _get('/quiz')).map(QuizQuestion.fromJson).toList();

  Future<ChatSeed> fetchChat() async {
    final body = await _get('/chat') as Map<String, dynamic>;
    return (
      messages: _asList(body['messages']).map(ChatMessage.fromJson).toList(),
      coordinatorName: body['coordinatorName'] as String? ?? '',
      coordinatorStatus: body['coordinatorStatus'] as String? ?? '',
    );
  }

  /// Sends the user's [text] and returns the coordinator's canned reply text.
  /// [turn] selects the reply round-robin on the backend.
  Future<String> sendChatMessage(String text, {int turn = 0}) async {
    final res = await _client.post(
      _uri('/chat/reply'),
      headers: _headers,
      body: jsonEncode({'text': text, 'turn': turn}),
    );
    if (res.statusCode == 401) {
      onUnauthorized?.call();
    }
    if (res.statusCode != 200) {
      throw NeerApiException('/chat/reply', res.statusCode);
    }
    final body = jsonDecode(utf8.decode(res.bodyBytes)) as Map<String, dynamic>;
    return body['text'] as String? ?? '';
  }

  /// POSTs [body] to a protected [path]; returns decoded JSON (200/201).
  Future<dynamic> _post(String path, Map<String, dynamic> body) async {
    final res = await _client.post(
      _uri(path),
      headers: _headers,
      body: jsonEncode(body),
    );
    if (res.statusCode == 401) onUnauthorized?.call();
    if (res.statusCode != 200 && res.statusCode != 201) {
      throw NeerApiException(path, res.statusCode);
    }
    return jsonDecode(utf8.decode(res.bodyBytes));
  }

  /// DELETEs a protected [path] (expects 200/204).
  Future<void> _delete(String path) async {
    final res = await _client.delete(_uri(path), headers: _headers);
    if (res.statusCode == 401) onUnauthorized?.call();
    if (res.statusCode != 200 && res.statusCode != 204) {
      throw NeerApiException(path, res.statusCode);
    }
  }

  // ── Appointments ──────────────────────────────────────────────

  Future<List<Appointment>> fetchAppointments() async =>
      _asList(await _get('/appointments')).map(Appointment.fromJson).toList();

  Future<Appointment> bookAppointment({
    required String doctorId,
    required String slotId,
    String mode = 'audio',
  }) async {
    final body = await _post('/appointments', {
      'doctorId': doctorId,
      'slotId': slotId,
      'mode': mode,
    }) as Map<String, dynamic>;
    return Appointment.fromJson(body);
  }

  Future<void> cancelAppointment(String id) => _delete('/appointments/$id');

  /// Starts (or rejoins) the video consult for an appointment.
  Future<CallSession> startCall(String appointmentId) async {
    final body = await _post('/appointments/$appointmentId/call', const {})
        as Map<String, dynamic>;
    return (
      roomUrl: body['roomUrl'] as String? ?? '',
      token: body['token'] as String? ?? '',
      live: body['live'] as bool? ?? false,
    );
  }

  // ── Daily logs ────────────────────────────────────────────────

  Future<List<DailyLog>> fetchDailyLogs() async =>
      _asList(await _get('/logs')).map(DailyLog.fromJson).toList();

  Future<DailyLog> createDailyLog({
    required String date,
    required String mood,
    required List<String> symptoms,
    String note = '',
  }) async {
    final body = await _post('/logs', {
      'date': date,
      'mood': mood,
      'symptoms': symptoms,
      'note': note,
    }) as Map<String, dynamic>;
    return DailyLog.fromJson(body);
  }

  /// Uploads a report file (PDF/JPG/PNG) as multipart form-data.
  Future<ReportFile> uploadReport({
    required String title,
    required List<int> bytes,
    required String filename,
    required String contentType,
  }) async {
    final req = http.MultipartRequest('POST', _uri('/reports'));
    if (token != null) req.headers['Authorization'] = 'Bearer $token';
    req.fields['title'] = title;
    req.files.add(http.MultipartFile.fromBytes(
      'file',
      bytes,
      filename: filename,
      contentType: MediaType.parse(contentType),
    ),);
    final res = await http.Response.fromStream(await _client.send(req));
    if (res.statusCode == 401) onUnauthorized?.call();
    if (res.statusCode != 200 && res.statusCode != 201) {
      throw NeerApiException('/reports', res.statusCode);
    }
    return ReportFile.fromJson(
      jsonDecode(utf8.decode(res.bodyBytes)) as Map<String, dynamic>,
    );
  }

  // ── Medications ───────────────────────────────────────────────

  Future<({List<MedicationReminder> items, int adherencePct})>
      fetchMedications() async {
    final body = await _get('/medications') as Map<String, dynamic>;
    return (
      items: _asList(body['items']).map(MedicationReminder.fromJson).toList(),
      adherencePct: body['adherencePct'] as int? ?? 0,
    );
  }

  Future<MedicationReminder> markDoseTaken(String reminderId) async {
    final body = await _post('/medications/$reminderId/taken', const {})
        as Map<String, dynamic>;
    return MedicationReminder.fromJson(body);
  }

  // ── Today (home aggregate) ─────────────────────────────────────

  Future<Today> fetchToday() async =>
      Today.fromJson(await _get('/today') as Map<String, dynamic>);

  // ── Auth (public endpoints — no token required) ───────────────

  /// Requests an OTP for [phone]. Returns the dev-mode code the backend echoes
  /// back (no SMS gateway is configured), or null in a production build.
  Future<String?> requestOtp(String phone) async {
    final res = await _client.post(
      _uri('/auth/request-otp'),
      headers: _headers,
      body: jsonEncode({'phone': phone}),
    );
    if (res.statusCode != 200) {
      throw NeerApiException('/auth/request-otp', res.statusCode);
    }
    final body = jsonDecode(utf8.decode(res.bodyBytes)) as Map<String, dynamic>;
    return body['devCode'] as String?;
  }

  /// Verifies [code] for [phone]; returns the access token + user on success.
  Future<AuthResult> verifyOtp(String phone, String code) async {
    final res = await _client.post(
      _uri('/auth/verify-otp'),
      headers: _headers,
      body: jsonEncode({'phone': phone, 'code': code}),
    );
    if (res.statusCode != 200) {
      throw NeerApiException('/auth/verify-otp', res.statusCode);
    }
    final body = jsonDecode(utf8.decode(res.bodyBytes)) as Map<String, dynamic>;
    final user = body['user'] as Map<String, dynamic>;
    return (
      token: body['token'] as String,
      user: (
        id: user['id'] as String,
        phone: user['phone'] as String,
        role: user['role'] as String? ?? 'patient',
      ),
    );
  }
}

/// Thrown when the backend returns a non-200 response.
class NeerApiException implements Exception {
  const NeerApiException(this.path, this.statusCode);
  final String path;
  final int statusCode;

  @override
  String toString() => 'NeerApiException: $path → HTTP $statusCode';
}
