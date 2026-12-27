/// Compile-time application configuration loaded from `--dart-define`.
///
/// Never hardcode credentials in source files. Pass values at build/run time:
/// `flutter run --dart-define=SUPABASE_URL=https://xxx.supabase.co --dart-define=SUPABASE_ANON_KEY=xxx`
abstract final class AppConfig {
  static const String appName = 'SpotWFC';
  static const String appVersion = '1.0.0';

  static const String supabaseUrl = String.fromEnvironment('SUPABASE_URL');
  static const String supabaseAnonKey = String.fromEnvironment(
    'SUPABASE_ANON_KEY',
  );
  static const String privacyPolicyUrl = String.fromEnvironment(
    'PRIVACY_POLICY_URL',
  );

  static const int defaultSearchRadiusMeters = 10000;

  /// Returns `true` only when a valid HTTPS privacy policy URL is configured.
  static bool get hasValidPrivacyPolicyUrl {
    final trimmed = privacyPolicyUrl.trim();
    if (trimmed.isEmpty) {
      return false;
    }
    final uri = Uri.tryParse(trimmed);
    return uri != null && uri.scheme == 'https' && uri.host.isNotEmpty;
  }

  /// Returns `true` only when a valid HTTPS Supabase URL and non-empty anon key
  /// have been provided via `--dart-define`.
  static bool get isSupabaseConfigured {
    final trimmedUrl = supabaseUrl.trim();
    final trimmedKey = supabaseAnonKey.trim();
    if (trimmedUrl.isEmpty || trimmedKey.isEmpty) {
      return false;
    }
    final uri = Uri.tryParse(trimmedUrl);
    return uri != null && uri.scheme == 'https' && uri.host.isNotEmpty;
  }
}
