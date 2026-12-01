import 'dart:io' show Platform;
import 'package:flutter/foundation.dart' show kIsWeb;

class ApiEndpoints {
  /// Optional compile-time override:
  /// `flutter run --dart-define=API_BASE_URL=http://192.168.1.10:8000/api`
  static const String envBaseUrl = String.fromEnvironment('API_BASE_URL');

  /// Host machine LAN IPv4 fallback for wireless physical Android testing (Port 8000)
  static const String lanHostBaseUrl = 'http://10.45.85.56:8000/api';

  /// Default base API URL for MCU Microservices Gateway (Port 8000).
  /// On physical Android phones connected over USB (`adb reverse tcp:8000 tcp:8000`),
  /// 127.0.0.1:8000 routes directly to the host PC backend.
  static String get baseUrl => candidateBaseUrls.first;

  static List<String> get candidateBaseUrls {
    final urls = <String>[];
    if (envBaseUrl.trim().isNotEmpty) {
      urls.add(envBaseUrl.trim().replaceAll(RegExp(r'/+$'), ''));
    }

    if (kIsWeb) {
      urls.addAll([
        'http://localhost:8000/api',
        'http://127.0.0.1:8000/api',
      ]);
      return urls.toSet().toList();
    }

    var isAndroid = false;
    try {
      isAndroid = Platform.isAndroid;
    } catch (_) {}

    if (isAndroid) {
      urls.addAll([
        'http://127.0.0.1:8000/api', // USB adb reverse
        lanHostBaseUrl,              // Wi-Fi / Hotspot LAN IP
        'http://10.0.2.2:8000/api',  // Android Emulator
      ]);
    } else {
      urls.addAll([
        'http://127.0.0.1:8000/api',
        'http://localhost:8000/api',
      ]);
    }
    return urls.toSet().toList();
  }

  // Gateway Health
  static const String health = '/health';

  // Auth Service
  static const String login = '/auth/login';
  static const String register = '/auth/register';
  static const String googleAuth = '/auth/google';
  static const String me = '/auth/me';
  static const String profile = '/auth/profile';
  static const String updateProfile = '/auth/profile';
  static const String forgotPassword = '/auth/forgot-password';
  static const String resetPassword = '/auth/reset-password';

  // Alumni Service
  static const String alumniList = '/alumni';
  static const String alumniDetail = '/alumni/'; // + id
  static const String bulkVerifyAlumni = '/alumni/verify-all';
  static String verifyAlumni(int id) => '/alumni/$id/verify';
  static String toggleMentor(int id) => '/alumni/$id/mentor';
  static String deleteAlumni(int id) => '/alumni/$id';

  // Jobs Service
  static const String jobsList = '/jobs';
  static const String jobApply = '/jobs/applications';
  static const String jobApplications = '/jobs/applications';
  static const String createJob = '/jobs';
  static String updateJobStatus(int jobId) => '/jobs/$jobId/status';
  static String deleteJob(int jobId) => '/jobs/$jobId';
  static String jobApplicationStatus(int appId) => '/jobs/applications/$appId/status';
  static String deleteJobApplication(int appId) => '/jobs/applications/$appId';

  // Events Service
  static const String eventsList = '/events';
  static const String allEventRsvps = '/events/rsvps';
  static String deleteEvent(int eventId) => '/events/$eventId';
  static String eventRsvp(int eventId) => '/events/$eventId/rsvp';

  // Engagement & Memories
  static const String memories = '/memories';
  static String deleteMemory(int memoryId) => '/memories/$memoryId';
  static const String mentorship = '/mentorship';
  static const String mentorshipRequest = '/mentorship/requests';
  static const String mentorshipMyRequests = '/mentorship/my-requests';
  static String mentorshipRequestStatus(int reqId) => '/mentorship/requests/$reqId/status';
  static String deleteMentorshipRequest(int reqId) => '/mentorship/requests/$reqId';

  // Meta & Stats
  static const String metaStats = '/meta/stats';
  static const String broadcastNotice = '/meta/broadcast';
}
