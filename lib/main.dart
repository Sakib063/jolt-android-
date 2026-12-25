import 'package:material_ui/material_ui.dart';

import 'screens/job_list_screen.dart';
import 'screens/login_screen.dart';
import 'services/api_client.dart';
import 'services/auth_service.dart';
import 'services/job_service.dart';
import 'services/token_store.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final api = ApiClient();
  final auth = AuthService(api, SecureTokenStore());
  await auth.restore();
  runApp(JobTrackerApp(auth: auth, jobs: JobService(api)));
}

class JobTrackerApp extends StatelessWidget {
  const JobTrackerApp({super.key, required this.auth, required this.jobs});

  final AuthService auth;
  final JobService jobs;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: auth,
    builder: (_, _) => MaterialApp(
      // A new key closes every open screen when the user logs in or out
      key: ValueKey(auth.isLoggedIn),
      title: 'Job Tracker',
      theme: ThemeData(colorSchemeSeed: Colors.indigo),
      darkTheme: ThemeData(
        colorSchemeSeed: Colors.indigo,
        brightness: Brightness.dark,
      ),
      home: auth.isLoggedIn
          ? JobListScreen(auth: auth, jobs: jobs)
          : LoginScreen(auth: auth),
    ),
  );
}
