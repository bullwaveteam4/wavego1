/// Centralised route paths and names for GoRouter.
class AppRoutes {
  AppRoutes._();

  static const String splash = '/';
  static const String onboarding = '/onboarding';

  // Auth
  static const String login = '/login';
  static const String signup = '/signup';
  static const String forgotPassword = '/forgot-password';
  static const String otp = '/otp';
  static const String resetPassword = '/reset-password';

  // Shell tabs
  static const String home = '/home';
  static const String rides = '/rides';
  static const String wallet = '/wallet';
  static const String profile = '/profile';

  // Booking flow
  static const String booking = '/booking';
  static const String tracking = '/tracking';

  // Secondary
  static const String notifications = '/notifications';
  static const String settings = '/settings';
  static const String editProfile = '/profile/edit';
  static const String changePassword = '/profile/change-password';
  static const String paymentMethods = '/payment-methods';
  static const String addCard = '/payment-methods/add';
  static const String emergency = '/emergency';
  static const String support = '/support';
}
