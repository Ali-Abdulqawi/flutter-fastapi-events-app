/// One place to switch between local and deployed backend.
///
/// - Flutter web / iOS simulator / desktop: http://localhost:8000
/// - Android emulator:                       http://10.0.2.2:8000
/// - Deployed (Render, Railway, ...):        https://your-api.onrender.com
///
/// You can also pass it at build time without editing code:
///   flutter run --dart-define=API_BASE_URL=http://10.0.2.2:8000
///   flutter build web --dart-define=API_BASE_URL=https://your-api.onrender.com
const String apiBaseUrl = String.fromEnvironment(
  'API_BASE_URL',
  defaultValue: 'http://localhost:8000',
);
