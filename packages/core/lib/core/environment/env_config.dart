class EnvConfig {
  static const mainSessionBaseUrl = String.fromEnvironment(
      'MAIN_SESSION_BASE_URL',
      defaultValue: 'https://flutter-end-to-end-default-rtdb.firebaseio.com/');
  static const dailyTrackerBaseUrl = String.fromEnvironment(
      'DAILY_TRACKER_BASE_URL',
      defaultValue: 'http://localhost:5168/api/');
  static const mainSessionRefreshEndpoint = String.fromEnvironment(
      'MAIN_SESSION_REFRESH_ENDPOINT',
      defaultValue: '/auth/refresh');
  static List<String> get mainSessionPins =>
      _pins(const String.fromEnvironment('MAIN_SESSION_PINS'));
  static List<String> get dailyTrackerPins =>
      _pins(const String.fromEnvironment('DAILY_TRACKER_PINS'));
  static List<String> _pins(String raw) =>
      raw.split(',').map((e) => e.trim()).where((e) => e.isNotEmpty).toList();
}
