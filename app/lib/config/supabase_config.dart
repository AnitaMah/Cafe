/// Supabase connection details, passed in at build/run time via
/// `--dart-define` so no key is ever committed:
///
///   flutter run \
///     --dart-define=SUPABASE_URL=https://xxxx.supabase.co \
///     --dart-define=SUPABASE_ANON_KEY=xxxx
///
/// Both default to empty, which is deliberate — [SupabaseConfig.isConfigured]
/// lets the app detect a missing config and fall back to the cached/mock
/// menu instead of crashing on startup.
class SupabaseConfig {
  static const String url = String.fromEnvironment('SUPABASE_URL');
  static const String anonKey = String.fromEnvironment('SUPABASE_ANON_KEY');

  static bool get isConfigured => url.isNotEmpty && anonKey.isNotEmpty;
}
