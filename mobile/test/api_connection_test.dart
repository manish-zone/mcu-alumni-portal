import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mcu_alumni_app/core/constants/api_endpoints.dart';
import 'package:mcu_alumni_app/core/network/api_client.dart';
import 'package:mcu_alumni_app/core/utils/media_url_helper.dart';
import 'package:mcu_alumni_app/models/alumni_model.dart';
import 'package:mcu_alumni_app/models/event_model.dart';
import 'package:mcu_alumni_app/models/job_model.dart';
import 'package:mcu_alumni_app/providers/alumni_provider.dart';
import 'package:mcu_alumni_app/providers/auth_provider.dart';
import 'package:mcu_alumni_app/providers/events_provider.dart';
import 'package:mcu_alumni_app/providers/jobs_provider.dart';
import 'package:mcu_alumni_app/providers/language_provider.dart';
import 'package:mcu_alumni_app/providers/memories_provider.dart';
import 'package:mcu_alumni_app/screens/auth/google_academic_setup_screen.dart';
import 'package:mcu_alumni_app/screens/auth/login_screen.dart';
import 'package:mcu_alumni_app/screens/events/events_screen.dart';
import 'package:mcu_alumni_app/screens/jobs/jobs_screen.dart';
import 'package:mcu_alumni_app/services/google_auth_service.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  test('ApiEndpoints match Go microservices gateway routes', () {
    expect(ApiEndpoints.login, '/auth/login');
    expect(ApiEndpoints.register, '/auth/register');
    expect(ApiEndpoints.googleAuth, '/auth/google');
    expect(ApiEndpoints.me, '/auth/me');
    expect(ApiEndpoints.updateProfile, '/auth/profile');
    expect(ApiEndpoints.forgotPassword, '/auth/forgot-password');
    expect(ApiEndpoints.resetPassword, '/auth/reset-password');
    expect(ApiEndpoints.jobApply, '/jobs/applications');
    expect(ApiEndpoints.eventRsvp(42), '/events/42/rsvp');
    expect(ApiEndpoints.mentorshipRequest, '/mentorship/requests');
    expect(ApiEndpoints.mentorshipMyRequests, '/mentorship/my-requests');
    expect(ApiEndpoints.jobApplications, '/jobs/applications');
    expect(ApiEndpoints.updateJobStatus(7), '/jobs/7/status');
    expect(ApiEndpoints.deleteJob(7), '/jobs/7');
    expect(ApiEndpoints.allEventRsvps, '/events/rsvps');
    expect(ApiEndpoints.verifyAlumni(12), '/alumni/12/verify');
    expect(ApiEndpoints.bulkVerifyAlumni, '/alumni/verify-all');
    expect(ApiEndpoints.broadcastNotice, '/meta/broadcast');
    expect(ApiEndpoints.metaStats, '/meta/stats');
    expect(ApiEndpoints.candidateBaseUrls, isNotEmpty);
  });

  test('buildImageProvider supports base64, relative paths, and HTTP URLs', () {
    expect(buildImageProvider(null), isNull);
    expect(buildImageProvider(''), isNull);
    expect(buildImageProvider('null'), isNull);

    const tinyBase64Png =
        'data:image/png;base64,iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAQAAAC1HAwCAAAAC0lEQVR42mNk+A8AAQUBAScY42YAAAAASUVORK5CYII=';
    expect(buildImageProvider(tinyBase64Png), isA<MemoryImage>());
    expect(
      buildImageProvider('/memories/library-01.jpeg'),
      isA<NetworkImage>(),
    );
    expect(
      buildImageProvider('https://example.com/avatar.jpg'),
      isA<NetworkImage>(),
    );
  });

  test('EventModel formats ISO event_date and start_time cleanly', () {
    final ev = EventModel.fromJson({
      'id': 1,
      'title': 'Abhyuday 2026',
      'category': 'Annual Flagship',
      'event_date': '2026-09-18T00:00:00Z',
      'start_time': '09:30 AM',
      'venue': 'MCU Bhopal',
      'description': 'Annual meet',
      'rsvp_count': 120,
    });
    expect(ev.eventDate, contains('September 18, 2026'));
    expect(ev.eventDate, contains('09:30 AM'));
  });

  test('ApiClient.extractErrorMessage surfaces backend error JSON', () {
    final err = DioException(
      requestOptions: RequestOptions(path: '/auth/login'),
      response: Response(
        requestOptions: RequestOptions(path: '/auth/login'),
        statusCode: 401,
        data: {'error': 'Invalid email or password'},
      ),
      type: DioExceptionType.badResponse,
    );
    expect(
      ApiClient.extractErrorMessage(err, 'Fallback error'),
      'Invalid email or password',
    );
  });

  test('AlumniModel identifies real current students vs alumni and formats specialization', () {
    final student = AlumniModel.fromJson({
      'id': 30,
      'name': 'Manish Vishwakarma',
      'email': 'manish@mcu.ac.in',
      'batch_year': 2026,
      'degree': 'MCA',
      'current_role': 'Student • Full Stack Software Development',
      'company': 'MCU Bhopal (MCA 3rd Semester)',
    });
    expect(student.isStudent, isTrue);
    expect(student.displaySpecialization, 'Full Stack Software Development');

    final alum = AlumniModel.fromJson({
      'id': 1,
      'name': 'Prashant Shrivastava',
      'email': 'prashant@mcu.ac.in',
      'batch_year': 2011,
      'degree': 'MCA',
      'current_role': 'Principal Software Architect',
      'company': 'Microsoft India',
    });
    expect(alum.isStudent, isFalse);

    final admin = AlumniModel.fromJson({
      'id': 99,
      'name': 'Portal Admin',
      'role': 'admin',
      'current_role': 'Student Affairs Coordinator',
    });
    expect(admin.isStudent, isFalse);
  });

  testWidgets('EventsScreen Confirm RSVP button opens interactive E-Pass sheet without overflow',
      (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({});
    await tester.binding.setSurfaceSize(const Size(360, 780));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    final eventsProv = EventsProvider(fetchOnInit: false);
    eventsProv.events = [
      EventModel(
        id: 1,
        title: 'Abhyuday 2026: 35th National Alumni Conclave',
        category: 'Annual Flagship',
        eventDate: 'November 28, 2026 • 10:00 AM IST',
        venue: 'Ganesh Shankar Vidyarthi Auditorium, MCU Bhopal',
        description: 'Grand alumni conclave.',
        bannerUrl: '',
        totalSeats: 2500,
        rsvpCount: 840,
        organizerName: 'MCU Alumni & Academic Council',
      ),
    ];
    final memProv = MemoriesProvider(fetchOnInit: false);
    final authProv = AuthProvider(checkOnInit: false);
    final langProv = LanguageProvider();

    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider<EventsProvider>.value(value: eventsProv),
          ChangeNotifierProvider<MemoriesProvider>.value(value: memProv),
          ChangeNotifierProvider<AuthProvider>.value(value: authProv),
          ChangeNotifierProvider<LanguageProvider>.value(value: langProv),
        ],
        child: const MaterialApp(home: EventsScreen()),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Confirm RSVP Attendance'), findsOneWidget);
    await tester.tap(find.text('Confirm RSVP Attendance'));
    await tester.pumpAndSettle();

    expect(find.text('Confirm Attendance & Get E-Pass'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('JobsScreen long location and salary render cleanly on 360px screen',
      (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({});
    await tester.binding.setSurfaceSize(const Size(360, 780));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    final jobsProv = JobsProvider(fetchOnInit: false);
    jobsProv.allJobs.insert(
      0,
      JobModel(
        id: 99,
        title: 'Senior Principal Cloud Systems Architect',
        company: 'Makhanlal Tech & Media Systems',
        location: 'Noida, Uttar Pradesh / Hybrid India',
        jobType: 'Contract / Freelance',
        experience: '5-8 Years',
        salary: '₹28 - ₹42 LPA + Bonus',
        description: 'Architect distributed cloud and media workloads.',
      ),
    );
    final authProv = AuthProvider();

    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider<JobsProvider>.value(value: jobsProv),
          ChangeNotifierProvider<AuthProvider>.value(value: authProv),
        ],
        child: const MaterialApp(home: JobsScreen()),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Senior Principal Cloud Systems Architect'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  test('LanguageProvider defaults global alumni count to 5000+ and tech hero description', () {
    SharedPreferences.setMockInitialValues({});
    final lang = LanguageProvider();
    expect(lang.alumniCount, '5000+');
    expect(lang.liveTicker, contains('5000+'));
    expect(
      lang.heroDescription,
      'Makhanlal Chaturvedi National University of Journalism and Communication connecting 5,000+ tech enthusiasts, developers, innovators, and IT professionals driving the future of technology.',
    );
  });

  test('GoogleAuthService validates emails strictly and extracts personal details', () {
    expect(GoogleAuthService.validateGoogleEmail(''), isNotNull);
    expect(GoogleAuthService.validateGoogleEmail('bad email@gmail.com'), isNotNull);
    expect(GoogleAuthService.validateGoogleEmail('rahul@gmial.com'), contains('@gmail.com'));
    expect(
      GoogleAuthService.validateGoogleEmail('admin@mcu.ac.in'),
      contains('Administrator'),
    );
    expect(GoogleAuthService.validateGoogleEmail('rahul.sharma@gmail.com'), isNull);

    final extracted = GoogleAuthService.extractPersonalDetailsFromEmail(
      'rahul.sharma2024@gmail.com',
    );
    expect(extracted.email, 'rahul.sharma2024@gmail.com');
    expect(extracted.firstName, 'Rahul');
    expect(extracted.lastName, 'Sharma');
    expect(extracted.fullName, 'Rahul Sharma');
  });

  testWidgets(
      'Google email flow verifies existing account OR extracts personal details to Academic Setup page',
      (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({});
    final stubAuth = _StubAuthProvider(existingEmails: {'existing.alumnus@gmail.com'});
    final langProv = LanguageProvider();
    final alumniProv = AlumniProvider(fetchOnInit: false);
    final jobsProv = JobsProvider(fetchOnInit: false);
    final eventsProv = EventsProvider(fetchOnInit: false);
    final memoriesProv = MemoriesProvider(fetchOnInit: false);

    Widget buildApp() => MultiProvider(
          providers: [
            ChangeNotifierProvider<AuthProvider>.value(value: stubAuth),
            ChangeNotifierProvider<LanguageProvider>.value(value: langProv),
            ChangeNotifierProvider<AlumniProvider>.value(value: alumniProv),
            ChangeNotifierProvider<JobsProvider>.value(value: jobsProv),
            ChangeNotifierProvider<EventsProvider>.value(value: eventsProv),
            ChangeNotifierProvider<MemoriesProvider>.value(value: memoriesProv),
          ],
          child: MaterialApp(
            home: Builder(
              builder: (ctx) => Scaffold(
                body: ElevatedButton(
                  onPressed: () => Navigator.of(ctx).push(
                    MaterialPageRoute(builder: (_) => const LoginScreen()),
                  ),
                  child: const Text('Open Login'),
                ),
              ),
            ),
          ),
        );

    addTearDown(() => GoogleAuthService.testSignInOverride = null);

    // 1. Unit check: GoogleSignInAccount profile mapping & email validation
    final mappedProfile = GoogleAuthService.buildProfileFromGoogleAccount(
      email: 'Rahul.Verma@gmail.com',
      displayName: 'Rahul Verma',
      id: 'google-sub-101',
      photoUrl: 'https://lh3.googleusercontent.com/a/test-photo',
      idToken: 'mock-id-token',
    );
    expect(mappedProfile.email, 'rahul.verma@gmail.com');
    expect(mappedProfile.firstName, 'Rahul');
    expect(mappedProfile.lastName, 'Verma');
    expect(mappedProfile.fullName, 'Rahul Verma');
    expect(mappedProfile.googleId, 'google-sub-101');
    expect(
      mappedProfile.picture,
      'https://lh3.googleusercontent.com/a/test-photo',
    );
    expect(mappedProfile.credential, 'mock-id-token');
    expect(GoogleAuthService.validateGoogleEmail('bad email@gmail.com'), isNotNull);
    expect(
      GoogleAuthService.validateGoogleEmail('admin@mcu.ac.in'),
      'Administrator accounts must sign in using Email & Password.',
    );

    // 2. Open LoginScreen and verify stale portal buttons & SHA-1 warnings are absent
    await tester.pumpWidget(buildApp());
    await tester.tap(find.text('Open Login'));
    await tester.pumpAndSettle();

    expect(find.text('Or select a registered portal account:'), findsNothing);
    expect(find.text('Manish (Alumni)'), findsNothing);
    expect(find.text('Sandeep (Student)'), findsNothing);
    expect(find.textContaining('SHA-1'), findsNothing);

    final toRegisterFinder =
        find.textContaining('New Registration', findRichText: true);
    await tester.ensureVisible(toRegisterFinder);
    await tester.tap(toRegisterFinder);
    await tester.pumpAndSettle();
    expect(find.text('Sign up with Google'), findsOneWidget);

    final toSignInFinder =
        find.textContaining('Already have an account?', findRichText: true);
    await tester.ensureVisible(toSignInFinder);
    await tester.tap(toSignInFinder);
    await tester.pumpAndSettle();
    expect(find.text('Continue with Google'), findsOneWidget);

    // 3. Default Google dialog canceled -> stays cleanly on LoginScreen without opening custom dialog
    GoogleAuthService.testSignInOverride = () async =>
        const GoogleNativeSignInResult(status: GoogleNativeSignInStatus.canceled);
    await tester.ensureVisible(find.text('Continue with Google'));
    await tester.tap(find.text('Continue with Google'));
    await tester.pumpAndSettle();

    expect(find.byType(Dialog), findsNothing);
    expect(find.text('Continue with Google'), findsOneWidget);
    expect(find.byType(GoogleAcademicSetupScreen), findsNothing);

    // 4. Default Google dialog error -> displays toast cleanly
    GoogleAuthService.testSignInOverride = () async =>
        const GoogleNativeSignInResult(
          status: GoogleNativeSignInStatus.error,
          message: 'Google Sign-In configuration error. Add Android package SHA-1 in Google Cloud Console.',
        );
    await tester.ensureVisible(find.text('Continue with Google'));
    await tester.tap(find.text('Continue with Google'));
    await tester.pumpAndSettle();
    expect(
      find.text(
        'Google Sign-In configuration error. Add Android package SHA-1 in Google Cloud Console.',
      ),
      findsOneWidget,
    );

    // 5. Admin email blocked cleanly
    await tester.pump(const Duration(seconds: 4));
    await tester.pumpAndSettle();
    GoogleAuthService.testSignInOverride = () async =>
        const GoogleNativeSignInResult(
          status: GoogleNativeSignInStatus.success,
          profile: ExtractedEmailProfile(
            email: 'admin@mcu.ac.in',
            firstName: 'Portal',
            lastName: 'Admin',
            fullName: 'Portal Admin',
            googleId: 'sub-admin-1',
            credential: 'id-token-admin',
          ),
        );
    await tester.ensureVisible(find.text('Continue with Google'));
    await tester.tap(find.text('Continue with Google'));
    await tester.pumpAndSettle();
    expect(
      find.text('Administrator accounts must sign in using Email & Password.'),
      findsOneWidget,
    );
    expect(find.byType(GoogleAcademicSetupScreen), findsNothing);

    // 6. New Google account -> backend returns 404 -> navigates to Academic Setup + submits signup
    await tester.pump(const Duration(seconds: 4));
    await tester.pumpAndSettle();
    GoogleAuthService.testSignInOverride = () async =>
        const GoogleNativeSignInResult(
          status: GoogleNativeSignInStatus.success,
          profile: ExtractedEmailProfile(
            email: 'rahul.verma@gmail.com',
            firstName: 'Rahul',
            lastName: 'Verma',
            fullName: 'Rahul Verma',
            googleId: 'sub-rahul-1',
            credential: 'id-token-new-user',
          ),
        );
    await tester.ensureVisible(find.text('Continue with Google'));
    await tester.tap(find.text('Continue with Google'));
    await tester.pumpAndSettle();

    expect(find.byType(GoogleAcademicSetupScreen), findsOneWidget);
    expect(find.text('Academic & Career Details'), findsOneWidget);
    expect(find.text('Step 2 of 2'), findsOneWidget);
    expect(find.text('Google Account Verified'), findsOneWidget);
    expect(find.text('rahul.verma@gmail.com'), findsOneWidget);
    expect(find.text('Rahul Verma'), findsOneWidget);

    await tester.ensureVisible(find.text('Complete Academic Setup & Join'));
    await tester.tap(find.text('Complete Academic Setup & Join'));
    await tester.pumpAndSettle();
    expect(
      find.text('Please enter your current role or designation.'),
      findsOneWidget,
    );

    await tester.enterText(
      find.widgetWithText(TextFormField, 'e.g. Software Engineer'),
      'Backend Engineer',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'e.g. Infosys / TCS'),
      'TCS India',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'https://linkedin.com/in/your-name'),
      'https://linkedin.com/in/rahul-verma',
    );
    await tester.ensureVisible(find.text('Complete Academic Setup & Join'));
    await tester.tap(find.text('Complete Academic Setup & Join'));
    await tester.pumpAndSettle();

    expect(stubAuth.lastMode, 'signup');
    expect(stubAuth.lastEmail, 'rahul.verma@gmail.com');
    expect(stubAuth.lastCredential, 'id-token-new-user');
    expect(find.byType(GoogleAcademicSetupScreen), findsNothing);
    expect(find.text('Open Login'), findsOneWidget);

    // 7. Existing Google account -> verifies idToken & signs straight into portal
    await tester.pump(const Duration(seconds: 4));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Open Login'));
    await tester.pumpAndSettle();

    GoogleAuthService.testSignInOverride = () async =>
        const GoogleNativeSignInResult(
          status: GoogleNativeSignInStatus.success,
          profile: ExtractedEmailProfile(
            email: 'existing.alumnus@gmail.com',
            firstName: 'Manish',
            lastName: 'Vishwakarma',
            fullName: 'Manish Vishwakarma',
            googleId: 'sub-existing-1',
            credential: 'id-token-existing-user',
          ),
        );
    await tester.ensureVisible(find.text('Continue with Google'));
    await tester.tap(find.text('Continue with Google'));
    await tester.pumpAndSettle();

    expect(stubAuth.lastMode, 'signin');
    expect(stubAuth.lastEmail, 'existing.alumnus@gmail.com');
    expect(stubAuth.lastCredential, 'id-token-existing-user');
    expect(find.byType(GoogleAcademicSetupScreen), findsNothing);
    expect(find.text('Open Login'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}

class _StubAuthProvider extends AuthProvider {
  final Set<String> existingEmails;
  String? lastMode;
  String? lastEmail;
  String? lastCredential;

  _StubAuthProvider({required this.existingEmails}) : super(checkOnInit: false);

  @override
  Future<bool> googleLogin({
    required String email,
    required String name,
    String? googleId,
    String? credential,
    String? picture,
    String mode = 'signin',
    String role = 'alumni',
    String? department,
    String? degree,
    String? campus,
    int? batchYear,
    String? currentRole,
    String? company,
    String? location,
    String? linkedinUrl,
    String? phone,
    bool? openToMentor,
  }) async {
    lastMode = mode;
    lastEmail = email.trim().toLowerCase();
    lastCredential = credential;
    lastGoogleAccountNotFound = false;
    error = null;

    if (mode == 'signin' && !existingEmails.contains(lastEmail)) {
      lastGoogleAccountNotFound = true;
      error = 'You do not have an account with $lastEmail.';
      notifyListeners();
      return false;
    }

    existingEmails.add(lastEmail!);
    token = 'stub-jwt-token';
    notifyListeners();
    return true;
  }
}
