/// Set with --dart-define=API_URL=... when building or running.
/// The default reaches a backend on this PC from the Android emulator.
const apiUrl = String.fromEnvironment(
  'API_URL',
  defaultValue: 'http://10.0.2.2:5000/api',
);
