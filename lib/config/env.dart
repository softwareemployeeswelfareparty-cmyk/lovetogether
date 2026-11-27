// ========================================================
// APP CONFIGURATION & ENVIRONMENT VARIABLES
// ========================================================

class Env {
  // Supabase Credentials
  // In production, pass via --dart-define or .env
  static const String supabaseUrl = String.fromEnvironment(
    'SUPABASE_URL',
    defaultValue: 'https://xcyotjbcbuqmpugobayz.supabase.co',
  );

  static const String supabaseAnonKey = String.fromEnvironment(
    'SUPABASE_ANON_KEY',
    defaultValue: 'sb_publishable_jcDxCFTFSkvhL9FOucb8Wg_H7LnFOcg',
  );

  // Deep Link Base URL
  static const String appLinkPrefix = 'https://love.app/u/';
  static const String deepLinkScheme = 'loveapp';

  // FCM / Push Notifications Config Point
  static const String fcmAndroidNotificationChannelId = 'love_app_high_importance_channel';
  static const String fcmAndroidNotificationChannelName = 'Love & Friend Important Alerts';
  static const String fcmAndroidNotificationChannelDesc = 'Alerts for partner activities, streaks, and silent pings.';
}
