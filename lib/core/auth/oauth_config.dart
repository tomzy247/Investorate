/// Google OAuth web client ID (for backend `idToken` verification).
/// Pass at build/run time: `--dart-define=GOOGLE_SERVER_CLIENT_ID=xxx.apps.googleusercontent.com`
abstract final class OAuthConfig {
  static const googleServerClientId = String.fromEnvironment(
    'GOOGLE_SERVER_CLIENT_ID',
    defaultValue: '',
  );

  static bool get googleConfigured => googleServerClientId.isNotEmpty;
}