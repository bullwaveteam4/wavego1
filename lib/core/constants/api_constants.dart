/// API endpoint constants.
///
/// These point at a placeholder base URL. When a real backend (e.g. a Django
/// REST service) is attached later, only [baseUrl] and the relative paths need
/// to change — the repository interfaces and the rest of the app stay intact.
class ApiConstants {
  ApiConstants._();

  /// Base URL for the (future) real backend. The mock layer ignores this.
  static const String baseUrl = 'https://api.wavego.example.com/v1';

  /// SSL public key hashes used by the SSL pinning architecture.
  /// Populate with real base64 SHA-256 SPKI hashes before going live.
  static const List<String> pinnedSha256Keys = <String>[
    // 'sha256/AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA=',
  ];

  // Auth
  static const String login = '/auth/login';
  static const String register = '/auth/register';
  static const String refresh = '/auth/refresh';
  static const String logout = '/auth/logout';
  static const String forgotPassword = '/auth/forgot-password';
  static const String verifyOtp = '/auth/verify-otp';
  static const String resetPassword = '/auth/reset-password';

  // User
  static const String profile = '/user/profile';
  static const String changePassword = '/user/change-password';
  static const String deleteAccount = '/user/delete';

  // Rides
  static const String fareEstimate = '/rides/estimate';
  static const String createBooking = '/rides/book';
  static const String rideHistory = '/rides/history';

  // Wallet & payments
  static const String wallet = '/wallet';
  static const String transactions = '/wallet/transactions';
  static const String payments = '/payments';

  // Notifications
  static const String notifications = '/notifications';
}
