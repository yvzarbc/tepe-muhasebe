/// Tepe Pancur — Ön Muhasebe (Flutter Android Port of https://tepe-pancur.vercel.app)
/// Pass Supabase credentials via --dart-define=SUPABASE_URL=... --dart-define=SUPABASE_ANON_KEY=...
/// When omitted, runs seamlessly in Offline-First Local SQLite mode.
class AppConfig {
  static const String appName = 'Tepe Pancur';
  static const String appSubtitle = 'Ön Muhasebe & Proje Yönetimi';
  static const String cloudTable = 'om_records';

  static const String supabaseUrl = String.fromEnvironment('SUPABASE_URL', defaultValue: '');
  static const String supabaseAnonKey = String.fromEnvironment('SUPABASE_ANON_KEY', defaultValue: '');

  static bool get isCloudConfigured =>
      supabaseUrl.isNotEmpty && supabaseAnonKey.isNotEmpty;
}
