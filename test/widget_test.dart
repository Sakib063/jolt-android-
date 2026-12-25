import 'dart:convert';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:job_tracker/main.dart';
import 'package:job_tracker/services/api_client.dart';
import 'package:job_tracker/services/auth_service.dart';
import 'package:job_tracker/services/job_service.dart';
import 'package:job_tracker/services/token_store.dart';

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
  int listStatus = 200;

  Future<http.Response> backend(http.Request request) async {
    final path = '${request.method} ${request.url.path}';
    final (status, body) = switch (path) {
      'GET /api/jobs' => (listStatus, saved),
      'POST /api/jobs/extract' => (
        200,
        {
          'title': 'Dev',
          'company': 'Acme',
          'description': 'Build APIs',
          'benefits': '40k ৳',
          'location': 'Dhaka',
          'jobType': 3,
          'jobLink': null,
          'additionalLink': null,
          'skills': ['React', '.NET'],
        },
      ),
      'POST /api/jobs' => (201, <String, dynamic>{}),
      _ => (404, {'message': 'Route not found'}),
    };
    if (path == 'POST /api/jobs') {
      saved.add({'_id': '1', ...jsonDecode(request.body)});
    }
    return http.Response.bytes(utf8.encode(jsonEncode(body)), status);
  }

  Future<void> start(WidgetTester tester, {String? token = 'token'}) async {
    final api = ApiClient(MockClient(backend));
    final auth = AuthService(api, FakeTokenStore(token));
    await auth.restore();
    await tester.pumpWidget(JobTrackerApp(auth: auth, jobs: JobService(api)));
    await tester.pumpAndSettle();
  }

  Future<void> tap(WidgetTester tester, String text) async {
    await tester.tap(find.text(text));
    await tester.pumpAndSettle();
  }

  setUp(() {
    saved.clear();
    listStatus = 200;
  });

  testWidgets('extracted details can be changed before saving', (tester) async {
    await start(tester);
    await tap(tester, 'Add job');
    await tester.enterText(find.byType(TextField), 'We are hiring');
    await tester.pump();
    await tap(tester, 'Extract details');

    expect(find.text('40k ৳'), findsOneWidget);
    expect(saved, isEmpty);

    await tester.enterText(
      find.widgetWithText(TextFormField, 'Dev'),
      'Senior Dev',
    );
    await tap(tester, 'Save');

    expect(saved.single['title'], 'Senior Dev');
    expect(saved.single['jobType'], 3);
    expect(saved.single['skills'], ['React', '.NET']);
    expect(find.text('Senior Dev'), findsOneWidget);
    expect(find.text('Acme · Dhaka · Hybrid'), findsOneWidget);
  });

  testWidgets('manual form checks required fields and links', (tester) async {
    await start(tester);
    await tap(tester, 'Add job');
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

  testWidgets('an expired login returns to the login screen', (tester) async {
    listStatus = 401;
    await start(tester);
    expect(find.text('Log in'), findsOneWidget);
  });
}
