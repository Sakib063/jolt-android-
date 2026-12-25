# Job Tracker app

Android app for the Job Tracker backend.

    flutter run --dart-define=API_URL=http://10.0.2.2:5000/api

`10.0.2.2` is this PC as seen from the Android emulator. On a phone connected by USB,
run `adb reverse tcp:5000 tcp:5000` and use `http://localhost:5000/api`.
