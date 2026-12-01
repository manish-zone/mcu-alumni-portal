import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mcu_alumni_app/models/alumni_model.dart';
import 'package:mcu_alumni_app/providers/alumni_provider.dart';
import 'package:mcu_alumni_app/providers/language_provider.dart';
import 'package:mcu_alumni_app/screens/directory/alumni_directory_screen.dart';
import 'package:mcu_alumni_app/widgets/smart_avatar.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

// 1x1 transparent PNG so NetworkImage in CircleAvatar renders without HTTP errors in tests.
final Uint8List _transparentPng = Uint8List.fromList(<int>[
  0x89, 0x50, 0x4E, 0x47, 0x0D, 0x0A, 0x1A, 0x0A, 0x00, 0x00, 0x00, 0x0D,
  0x49, 0x48, 0x44, 0x52, 0x00, 0x00, 0x00, 0x01, 0x00, 0x00, 0x00, 0x01,
  0x08, 0x06, 0x00, 0x00, 0x00, 0x1F, 0x15, 0xC4, 0x89, 0x00, 0x00, 0x00,
  0x0A, 0x49, 0x44, 0x41, 0x54, 0x78, 0x9C, 0x63, 0x00, 0x01, 0x00, 0x00,
  0x05, 0x00, 0x01, 0x0D, 0x0A, 0x2D, 0xB4, 0x00, 0x00, 0x00, 0x00, 0x49,
  0x45, 0x4E, 0x44, 0xAE, 0x42, 0x60, 0x82,
]);

class _TestHttpOverrides extends HttpOverrides {
  @override
  HttpClient createHttpClient(SecurityContext? context) => _FakeHttpClient();
}

class _FakeHttpClient implements HttpClient {
  @override
  bool autoUncompress = true;

  @override
  Future<HttpClientRequest> getUrl(Uri url) async => _FakeHttpClientRequest();

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _FakeHttpClientRequest implements HttpClientRequest {
  @override
  final HttpHeaders headers = _FakeHttpHeaders();

  @override
  Future<HttpClientResponse> close() async => _FakeHttpClientResponse();

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _FakeHttpHeaders implements HttpHeaders {
  @override
  dynamic noSuchMethod(Invocation invocation) => null;
}

class _FakeHttpClientResponse extends Stream<List<int>> implements HttpClientResponse {
  @override
  int get statusCode => 200;

  @override
  int get contentLength => _transparentPng.length;

  @override
  HttpClientResponseCompressionState get compressionState =>
      HttpClientResponseCompressionState.notCompressed;

  @override
  StreamSubscription<List<int>> listen(
    void Function(List<int> event)? onData, {
    Function? onError,
    void Function()? onDone,
    bool? cancelOnError,
  }) {
    return Stream<List<int>>.fromIterable(<List<int>>[_transparentPng]).listen(
      onData,
      onError: onError,
      onDone: onDone,
      cancelOnError: cancelOnError,
    );
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  setUpAll(() {
    HttpOverrides.global = _TestHttpOverrides();
  });

  tearDownAll(() {
    HttpOverrides.global = null;
  });

  testWidgets('AlumniDirectoryScreen removes directory subtitle and shows All/MCA/BCA filters',
      (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({});
    final alumniProvider = AlumniProvider(fetchOnInit: false);
    final langProvider = LanguageProvider();

    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider<AlumniProvider>.value(value: alumniProvider),
          ChangeNotifierProvider<LanguageProvider>.value(value: langProvider),
        ],
        child: const MaterialApp(
          home: AlumniDirectoryScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(
      find.text('Search and connect with over 5000 media and tech professionals worldwide.'),
      findsNothing,
    );
    expect(
      find.text('Search and connect with over 38,000 media and tech professionals worldwide.'),
      findsNothing,
    );
    expect(find.text('Journalism & New Media'), findsNothing);
    expect(find.text('Computer Applications & Media Tech'), findsNothing);
    expect(find.text('Electronic Media & Cinema'), findsNothing);
    expect(find.text('Public Relations & Advertising'), findsNothing);

    expect(find.text('All'), findsOneWidget);
    expect(find.text('MCA'), findsOneWidget);
    expect(find.text('BCA'), findsOneWidget);
    expect(find.text('Mentors Only'), findsOneWidget);
    expect(
      tester.getTopLeft(find.text('Mentors Only')).dx,
      greaterThan(tester.getTopLeft(find.text('BCA')).dx),
    );
    expect(find.text('Showing 4 verified alumni'), findsOneWidget);

    await tester.tap(find.text('MCA'));
    await tester.pumpAndSettle();
    expect(find.text('Showing 2 verified alumni'), findsOneWidget);
    expect(find.text('Prashant Shrivastava'), findsOneWidget);
    expect(find.text('Priyanka Sharma'), findsOneWidget);
    expect(find.text('Vikramaditya Parmar'), findsNothing);

    await tester.tap(find.text('BCA'));
    await tester.pumpAndSettle();
    expect(find.text('Showing 2 verified alumni'), findsOneWidget);
    expect(find.text('Vikramaditya Parmar'), findsOneWidget);
    expect(find.text('Ananya Deshmukh'), findsOneWidget);
    expect(find.text('Prashant Shrivastava'), findsNothing);

    // Tapping Mentors Only even from BCA shows ALL mentors across MCA & BCA directly
    await tester.tap(find.text('Mentors Only'));
    await tester.pumpAndSettle();
    expect(find.text('Showing 3 verified alumni'), findsOneWidget);
    expect(find.text('Prashant Shrivastava'), findsOneWidget);
    expect(find.text('Priyanka Sharma'), findsOneWidget);
    expect(find.text('Vikramaditya Parmar'), findsOneWidget);
    expect(find.text('Ananya Deshmukh'), findsNothing);

    // Tapping Mentors Only again toggles back to All
    await tester.tap(find.text('Mentors Only'));
    await tester.pumpAndSettle();
    expect(find.text('Showing 4 verified alumni'), findsOneWidget);

    // Typing in search box and tapping X clears the entire query at once
    await tester.enterText(find.byType(TextField), 'Priy');
    await tester.pumpAndSettle();
    expect(find.text('Showing 1 verified alumni'), findsOneWidget);
    expect(find.text('Priyanka Sharma'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.clear));
    await tester.pumpAndSettle();
    expect(tester.widget<TextField>(find.byType(TextField)).controller!.text, '');
    expect(alumniProvider.searchQuery, '');
    expect(find.text('Showing 4 verified alumni'), findsOneWidget);

    // Extra tap when already empty stays empty safely
    await tester.tap(find.byIcon(Icons.clear));
    await tester.pumpAndSettle();
    expect(tester.widget<TextField>(find.byType(TextField)).controller!.text, '');
  });

  testWidgets('Long alumnus location renders without RenderFlex overflow on narrow screen',
      (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({});
    await tester.binding.setSurfaceSize(const Size(360, 780));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    final alumniProvider = AlumniProvider(fetchOnInit: false);
    alumniProvider.setAlumniList([
      AlumniModel(
        id: 99,
        name: 'Siddhartha Mukherji',
        email: 'sid@metlife.com',
        batchYear: 2005,
        degree: 'MCA',
        department: 'MCA',
        campus: 'Bhopal Main Campus',
        currentRole: 'Software Engineer',
        company: 'MetLife',
        location: 'Noida, Uttar Pradesh, India',
        openToMentor: true,
        skills: ['Full Stack Web Development', 'React.js & Next.js'],
      ),
      AlumniModel(
        id: 100,
        name: 'MCU Administrator',
        email: 'admin@mcu.ac.in',
        batchYear: 1990,
        degree: 'Administration',
        department: 'MCA',
        campus: 'Bhopal Main Campus',
        currentRole: 'Alumni Portal Administrator',
        company: 'MCU Bhopal',
        location: 'Bishenkhedi, Bhopal',
        openToMentor: true,
        accountRole: 'admin',
      ),
      AlumniModel(
        id: 30,
        name: 'Manish Vishwakarma',
        email: 'manish@mcu.ac.in',
        batchYear: 2026,
        degree: 'MCA',
        department: 'MCA',
        campus: 'Bhopal Main Campus',
        currentRole: 'Student • Full Stack Development',
        company: 'MCU Bhopal (MCA 3rd Semester)',
        location: 'Bhopal, MP',
        openToMentor: false,
        accountRole: 'student',
      ),
      ...alumniProvider.allAlumni,
    ]);
    final langProvider = LanguageProvider();

    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider<AlumniProvider>.value(value: alumniProvider),
          ChangeNotifierProvider<LanguageProvider>.value(value: langProvider),
        ],
        child: const MaterialApp(
          home: AlumniDirectoryScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Siddhartha Mukherji'), findsOneWidget);
    expect(find.text('•  Batch of 2005'), findsOneWidget);
    expect(find.text('ALUMNI'), findsWidgets);
    expect(find.text('STUDENT'), findsOneWidget);
    expect(find.byIcon(Icons.star_rounded), findsWidgets);
    expect(
      find.descendant(
        of: find.byType(FramedMemberAvatar),
        matching: find.byType(ClipOval),
      ),
      findsWidgets,
    );
    expect(find.text('MCU Administrator'), findsNothing);
    expect(alumniProvider.allAlumni.any((a) => a.isAdminAccount), isFalse);
    expect(alumniProvider.spotlightAlumni.any((a) => a.isAdminAccount), isFalse);
    expect(alumniProvider.currentStudents.any((a) => a.isAdminAccount), isFalse);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Tapping profile photo opens full-screen zoomable photo viewer',
      (WidgetTester tester) async {
    final dataUri = 'data:image/png;base64,${base64Encode(_transparentPng)}';

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Column(
            children: [
              FramedMemberAvatar(
                imageUrl: dataUri,
                name: 'Siddhartha Mukherji',
                subtitle: 'Software Engineer • MetLife',
                size: 68,
              ),
              SmartAvatar(
                imageUrl: dataUri,
                name: 'Anurag Verma',
                subtitle: 'Lead Architect',
                radius: 30,
                backgroundColor: Colors.blue,
                textColor: Colors.white,
              ),
            ],
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    // Tap FramedMemberAvatar -> opens full-screen viewer with zoom + info
    await tester.tap(find.byType(FramedMemberAvatar));
    await tester.pumpAndSettle();

    expect(find.byType(InteractiveViewer), findsOneWidget);
    expect(find.text('Siddhartha Mukherji'), findsOneWidget);
    expect(find.text('Software Engineer • MetLife'), findsOneWidget);
    expect(
      find.text('Pinch or double-tap to zoom • Tap outside to close'),
      findsOneWidget,
    );

    // Tap outside circular portrait on dark backdrop -> dismisses like LinkedIn
    await tester.tapAt(const Offset(10, 120));
    await tester.pumpAndSettle();
    expect(find.byType(InteractiveViewer), findsNothing);

    // Tap SmartAvatar -> also opens circular LinkedIn viewer
    await tester.tap(find.byType(SmartAvatar));
    await tester.pumpAndSettle();

    expect(find.byType(InteractiveViewer), findsOneWidget);
    expect(find.text('Anurag Verma'), findsOneWidget);
    expect(find.text('Lead Architect'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.close));
    await tester.pumpAndSettle();
    expect(find.byType(InteractiveViewer), findsNothing);
    expect(tester.takeException(), isNull);
  });
}
