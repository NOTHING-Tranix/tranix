/// Build-time configuration from `--dart-define` (A-004).
///
/// ```
/// flutter run --dart-define=API_BASE_URL=http://10.0.2.2:8080/api/v1   # emulator → local backend
/// flutter run --dart-define=USE_MOCK=true                               # no backend
/// flutter build apk --flavor prod --dart-define=ENV=prod --dart-define=API_BASE_URL=https://…
/// ```
class AppConfig {
  const AppConfig({
    required this.apiBaseUrl,
    required this.useMock,
    required this.env,
  });

  /// Values compiled into this build.
  factory AppConfig.fromEnvironment() {
    return AppConfig(
      apiBaseUrl: const String.fromEnvironment(
        'API_BASE_URL',
        defaultValue: 'http://10.0.2.2:8080/api/v1',
      ),
      useMock: const bool.fromEnvironment('USE_MOCK'),
      env: AppEnv.parse(const String.fromEnvironment('ENV', defaultValue: 'dev')),
    )..checkSecure();
  }

  /// A prod build must talk https: a missing --dart-define would otherwise ship the cleartext dev default
  /// (audit SC2). Fails at start-up rather than sending tokens in the clear.
  void checkSecure() {
    if (isProd && !useMock && !apiBaseUrl.startsWith('https://')) {
      throw StateError('ENV=prod needs an https API_BASE_URL (got $apiBaseUrl)');
    }
  }

  final String apiBaseUrl;
  final bool useMock;
  final AppEnv env;

  bool get isProd => env == AppEnv.prod;
}

enum AppEnv {
  dev,
  staging,
  prod;

  static AppEnv parse(String value) => AppEnv.values.firstWhere(
    (e) => e.name == value,
    orElse: () => AppEnv.dev,
  );
}
