import 'package:material_ui/material_ui.dart';

import 'screens/job_list_screen.dart';
import 'screens/login_screen.dart';
import 'services/api_client.dart';
import 'services/auth_service.dart';
import 'services/job_service.dart';
import 'services/profile_service.dart';
import 'services/token_store.dart';
import 'theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final api = ApiClient();
  final auth = AuthService(api, SecureTokenStore());
  await auth.restore();
  runApp(
    JobTrackerApp(
      auth: auth,
      jobs: JobService(api),
      profile: ProfileService(api),
    ),
  );
}

class JobTrackerApp extends StatelessWidget {
  const JobTrackerApp({
    super.key,
    required this.auth,
    required this.jobs,
    required this.profile,
  });

  final AuthService auth;
  final JobService jobs;
  final ProfileService profile;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: auth,
    builder: (_, _) => MaterialApp(
      // A new key closes every open screen when the user logs in or out
      key: ValueKey(auth.isLoggedIn),
      title: 'Job Tracker',
      debugShowCheckedModeBanner: false,
      theme: lightTheme,
      darkTheme: darkTheme,
      home: auth.isLoggedIn
          ? JobListScreen(auth: auth, jobs: jobs, profile: profile)
          : LoginScreen(auth: auth),
    ),
  );
}
