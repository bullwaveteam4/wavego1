import '../../../core/utils/result.dart';
import '../../../shared/models/auth_session.dart';
import '../../../shared/models/auth_token.dart';
import '../../../shared/models/user_model.dart';

/// Contract for authentication. The UI/providers depend only on this interface,
/// so the mock implementation can be swapped for a real backend client without
/// touching anything above the data layer (Dependency Inversion).
abstract interface class AuthRepository {
  Future<Result<AuthSession>> login({
    required String email,
    required String password,
  });

  Future<Result<AuthSession>> register({
    required String name,
    required String email,
    required String phone,
    required String password,
  });

  /// Sends a (mock) OTP to the given email/phone for password recovery.
  Future<Result<void>> forgotPassword(String email);

  Future<Result<void>> verifyOtp({required String email, required String otp});

  Future<Result<void>> resetPassword({
    required String email,
    required String otp,
    required String newPassword,
  });

  /// Exchanges a refresh token for a new access/refresh pair.
  Future<Result<AuthToken>> refreshToken(String refreshToken);

  Future<Result<void>> logout();

  /// Restores the current user from a valid access token (silent login).
  Future<Result<UserModel>> currentUser(String accessToken);
}
