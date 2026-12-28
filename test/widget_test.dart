import 'dart:async';
import 'dart:convert';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:job_tracker/main.dart';
import 'package:job_tracker/services/api_client.dart';
import 'package:job_tracker/services/auth_service.dart';
import 'package:job_tracker/services/job_service.dart';
import 'package:job_tracker/services/profile_service.dart';
import 'package:job_tracker/services/token_store.dart';
import 'package:job_tracker/widgets/scan_overlay.dart';

class FakeTokenStore implements TokenStore {
  FakeTokenStore(this.token);
  String? token;

  @override
  Future<String?> read() async => token;

  @override
  Future<void> write(String? value) async => token = value;
}

void main() {
  final saved = <Map<String, dynamic>>[];
  final user = <String, dynamic>{};
  Map<String, dynamic>? profileChange;
  int listStatus = 200;
  Completer<void>? extracting;
  bool looksLikeJob = true;

  Future<http.Response> backend(http.Request request) async {
    final path = '${request.method} ${request.url.path}';
    if (path == 'PATCH /api/users/me') {
      profileChange = jsonDecode(request.body);
      user.addAll(profileChange!);
    }
    if (path == 'POST /api/jobs/extract') await extracting?.future;
    final (status, body) = switch (path) {
      'POST /api/jobs/extract'
          when !looksLikeJob && jsonDecode(request.body)['check'] == true =>
        (200, {'isJobPost': false}),
      'GET /api/users/me' || 'PATCH /api/users/me' => (200, user),
      'GET /api/jobs' => (listStatus, saved),
      'POST /api/jobs/extract' => (
        200,
        {
          'title': 'Dev',
          'company': 'Acme',
          'description': 'Build APIs',
          'benefits': '40k ৳',
          'education': 'BSc in CSE',
          'deadline': '10 January',
          'location': 'Dhaka',
          'jobType': 3,
          'jobLink': null,
          'additionalLink': null,
          'skills': ['React', '.NET'],
        },
      ),
      'GET /api/jobs/1' => (200, saved.single),
      'DELETE /api/jobs/1' => (204, null),
      'GET /api/jobs/1/tutorials' => (
        200,
        [
          {
            'skill': 'React',
            'searchUrl': 'https://www.youtube.com/results?search_query=React',
            'videos': [
              {
                'title': 'React course',
                'channel': 'Code TV',
                'thumbnail': 'https://i.ytimg.com/vi/1/mqdefault.jpg',
                'url': 'https://www.youtube.com/watch?v=1',
              },
            ],
          },
          {
            'skill': 'SQL',
            'searchUrl': 'https://www.youtube.com/results?search_query=SQL',
            'videos': [],
          },
        ],
      ),
      'POST /api/jobs' => (201, <String, dynamic>{}),
      'PATCH /api/jobs/1' => (200, <String, dynamic>{}),
      _ => (404, {'message': 'Route not found'}),
    };
    if (path == 'PATCH /api/jobs/1') {
      saved.single.addAll(jsonDecode(request.body));
    }
    if (path == 'POST /api/jobs') {
      saved.add({'_id': '1', ...jsonDecode(request.body)});
    }
    return http.Response.bytes(utf8.encode(jsonEncode(body)), status);
  }

  Future<void> start(WidgetTester tester, {String? token = 'token'}) async {
    final api = ApiClient(MockClient(backend));
    final auth = AuthService(api, FakeTokenStore(token));
    await auth.restore();
    await tester.pumpWidget(
      JobTrackerApp(
        auth: auth,
        jobs: JobService(api),
        profile: ProfileService(api),
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> tap(WidgetTester tester, String text) async {
    await tester.ensureVisible(find.text(text));
    await tester.tap(find.text(text));
    await tester.pumpAndSettle();
  }

  setUp(() {
    saved.clear();
    user.addAll({'name': 'Rafi', 'phone': '017', 'email': 'rafi@example.com'});
    listStatus = 200;
    extracting = null;
    looksLikeJob = true;
  });

  testWidgets('shows an animation while the post is read', (tester) async {
    extracting = Completer();
    await start(tester);
    await tap(tester, 'Paste a job post');
    await tester.enterText(find.byType(TextField), 'We are hiring');
    await tester.pump();
    await tester.tap(find.text('Extract details'));
    await tester.pump(const Duration(seconds: 1));
    expect(find.byType(ScanOverlay), findsOneWidget);
    expect(find.text('Reading the post…'), findsOneWidget);

    extracting!.complete();
    await tester.pumpAndSettle();
    expect(find.byType(ScanOverlay), findsNothing);
    expect(find.text('40k ৳'), findsOneWidget);
  });

  testWidgets('a post that does not look like a job can still be read', (
    tester,
  ) async {
    looksLikeJob = false;
    await start(tester);
    await tester.tap(find.text('Paste a job post'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'Happy birthday!');
    await tester.pump();
    await tester.tap(find.text('Extract details'));
    await tester.pumpAndSettle();
    expect(find.text('Job details'), findsNothing);

    await tester.tap(find.text('Read it anyway'));
    await tester.pumpAndSettle();
    expect(find.text('Job details'), findsOneWidget);
  });

  testWidgets('extracted details can be changed before saving', (tester) async {
    await start(tester);
    await tap(tester, 'Paste a job post');
    await tester.enterText(find.byType(TextField), 'We are hiring');
    await tester.pump();
    await tap(tester, 'Extract details');

    expect(find.text('40k ৳'), findsOneWidget);
    expect(saved, isEmpty);

    await tester.enterText(
      find.widgetWithText(TextFormField, 'Dev'),
      'Senior Dev',
    );
    await tester.enterText(
      find.widgetWithText(TextField, 'Add a skill'),
      'SQL',
    );
    await tap(tester, 'Save');

    expect(saved.single['title'], 'Senior Dev');
    expect(saved.single['jobType'], 3);
    expect(saved.single['education'], 'BSc in CSE');
    expect(saved.single['deadline'], '10 January');
    expect(saved.single['skills'], ['React', '.NET', 'SQL']);
    expect(find.text('Senior Dev'), findsOneWidget);

    await tap(tester, 'Rejected 0');
    expect(find.text('Senior Dev'), findsNothing);
    await tap(tester, 'Pending 1');

    await tap(tester, 'Senior Dev');
    expect(find.text('Dhaka'), findsOneWidget);
    expect(find.text('Hybrid'), findsOneWidget);
    await tap(tester, 'Move to Round 1');
    expect(saved.single['status'], 2);
    expect(find.text('Round 1 of 4'), findsOneWidget);
  });

  testWidgets('manual form checks required fields and links', (tester) async {
    await start(tester);
    await tap(tester, 'Paste a job post');
    await tap(tester, 'Fill in manually');
    await tap(tester, 'Save');
    expect(find.text('Required'), findsNWidgets(3));

    Future<void> fill(String label, String text) =>
        tester.enterText(find.widgetWithText(TextFormField, label), text);
    await fill('Job title', 'Dev');
    await fill('Company', 'Acme');
    await fill('Description', 'Build');
    await fill('Job link', 'acme.com');
    await tap(tester, 'Save');
    expect(saved, isEmpty);

    await fill('Job link', 'https://acme.com');
    await tap(tester, 'Save');
    expect(saved.single['jobLink'], 'https://acme.com');
    expect(saved.single['status'], 1);
  });

  testWidgets('a saved job suggests videos for each skill', (tester) async {
    saved.add({
      '_id': '1',
      'title': 'Dev',
      'company': 'Acme',
      'description': 'Build',
      'skills': ['React', 'SQL'],
      'status': 1,
    });
    await start(tester);
    await tap(tester, 'Dev');
    expect(find.text('React course'), findsOneWidget);

    // A search link is offered when there are no videos
    await tester.ensureVisible(find.widgetWithText(ChoiceChip, 'SQL'));
    await tester.tap(find.widgetWithText(ChoiceChip, 'SQL'));
    await tester.pumpAndSettle();
    expect(find.text('React course'), findsNothing);
    expect(find.text('Find SQL tutorials on YouTube'), findsOneWidget);
  });

  testWidgets('a job page shows only what the job has', (tester) async {
    saved.add({
      '_id': '1',
      'title': 'Dev',
      'company': 'Acme',
      'description': 'Build',
      'contactPhone': '01700-000000',
      'status': 1,
    });
    await start(tester);
    await tap(tester, 'Dev');
    expect(find.text('01700-000000'), findsOneWidget);
    expect(find.text('Call'), findsOneWidget);
    expect(find.text('Email'), findsNothing);
    expect(find.text('Responsibilities'), findsNothing);

    await tap(tester, 'Pending');
    await tap(tester, 'Round 3');
    expect(saved.single['status'], 4);
    expect(find.text('Move to Round 4'), findsOneWidget);

    await tester.tap(find.byTooltip('Edit'));
    await tester.pumpAndSettle();
    expect(find.text('Contact email'), findsNothing);
    await tap(tester, 'Show 10 empty fields');
    final email = find.widgetWithText(TextFormField, 'Contact email');
    await tester.enterText(email, 'not an email');
    await tap(tester, 'Save');
    expect(saved.single['contactEmail'], isNull);
    await tester.enterText(email, 'hr@acme.com');
    await tap(tester, 'Save');
    expect(find.text('hr@acme.com'), findsOneWidget);

    await tester.tap(find.byTooltip('Delete'));
    await tester.pumpAndSettle();
    await tap(tester, 'Delete');
    expect(find.text('My jobs'), findsOneWidget);
  });

  testWidgets('profile can be viewed and updated', (tester) async {
    await start(tester);
    await tester.tap(find.byTooltip('Profile'));
    await tester.pumpAndSettle();
    expect(find.text('rafi@example.com'), findsOneWidget);

    Future<void> fill(String label, String text) async {
      await tester.enterText(find.widgetWithText(TextFormField, label), text);
      await tester.pump();
    }

    await tap(tester, 'Edit profile');
    await fill('Phone number', '018');
    expect(find.text('Current password'), findsNothing);
    await fill('Email', 'new@example.com');
    await tap(tester, 'Save');
    expect(profileChange, isNull);

    await fill('Current password', 'old-password');
    await tap(tester, 'Save');
    expect(profileChange, {
      'name': 'Rafi',
      'phone': '018',
      'email': 'new@example.com',
      'currentPassword': 'old-password',
    });
    expect(find.text('new@example.com'), findsOneWidget);

    await tap(tester, 'Log out');
    expect(find.text('Log in'), findsOneWidget);
  });

  testWidgets('an expired login returns to the login screen', (tester) async {
    listStatus = 401;
    await start(tester);
    expect(find.text('Log in'), findsOneWidget);
  });
}
