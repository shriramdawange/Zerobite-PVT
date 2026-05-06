/// ZeroBite App Configuration
///
/// Centralises all environment-level constants so they are
/// never scattered across multiple files.
///
/// TODO: In production, load these from a build-time --dart-define
/// or a secrets manager instead of hardcoding.
class AppConfig {
  AppConfig._(); // prevent instantiation

  // ─── Supabase ───────────────────────────────────────────────────────────────
  static const String supabaseUrl =
      'https://wxlmuociotckyaebjwqs.supabase.co';

  static const String supabaseAnonKey =
      'sb_publishable_D-qUTg8ILAvrJuLlOLNpNw_0kGKXwID';

  // ─── App Meta ───────────────────────────────────────────────────────────────
  static const String appName = 'ZeroBite';
  static const String appVersion = '1.0.0';
}
