/// Global, environment-agnostic application constants.
///
/// Keeping these in one place avoids magic strings/numbers scattered across
/// the codebase and makes the app easier to reason about and test.
class AppConstants {
  AppConstants._();

  static const String appName = 'WaveGo';
  static const String appTagline = 'Premium rides, on demand.';
  static const String appVersion = '1.0.0';

  /// Hive box names.
  static const String settingsBox = 'wavego_settings';
  static const String cacheBox = 'wavego_cache';
  static const String sessionBox = 'wavego_session';

  /// Secure storage keys.
  static const String accessTokenKey = 'wavego_access_token';
  static const String refreshTokenKey = 'wavego_refresh_token';
  static const String deviceIdKey = 'wavego_device_id';

  /// Settings keys.
  static const String themeModeKey = 'theme_mode';
  static const String localeKey = 'locale';
  static const String onboardingSeenKey = 'onboarding_seen';
  static const String biometricEnabledKey = 'biometric_enabled';
  static const String notificationsEnabledKey = 'notifications_enabled';

  /// Session / security.
  static const Duration sessionTimeout = Duration(minutes: 15);
  static const Duration accessTokenLifetime = Duration(minutes: 30);
  static const Duration refreshTokenLifetime = Duration(days: 30);

  /// Networking.
  static const Duration connectTimeout = Duration(seconds: 20);
  static const Duration receiveTimeout = Duration(seconds: 20);

  /// Pagination.
  static const int defaultPageSize = 20;
}
