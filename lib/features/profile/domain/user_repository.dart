import '../../../core/utils/result.dart';
import '../../../shared/models/user_model.dart';

/// Contract for user profile operations.
abstract interface class UserRepository {
  Future<Result<UserModel>> updateProfile(UserModel user);

  Future<Result<void>> changePassword({
    required String currentPassword,
    required String newPassword,
  });

  Future<Result<void>> deleteAccount();

  /// Returns the user's ride history exported as CSV text.
  Future<Result<String>> downloadRideHistory();
}
