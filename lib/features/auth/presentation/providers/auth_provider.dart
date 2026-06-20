import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/di/repository_providers.dart';
import '../../../../core/di/service_providers.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/security/input_sanitizer.dart';
import '../../../../core/security/jwt_helper.dart';
import '../../../../core/services/secure_storage_service.dart';
import '../../../../core/utils/app_logger.dart';
import '../../../../core/utils/result.dart';
import '../../../../shared/models/auth_session.dart';
import '../../../../shared/models/auth_token.dart';
import '../../../../shared/models/user_model.dart';
import '../../domain/auth_repository.dart';
import 'auth_state.dart';

final authProvider = NotifierProvider<AuthNotifier, AuthState>(AuthNotifier.new);

/// Central authentication controller: handles login, registration, password
/// recovery, silent/auto login, token refresh and secure logout.
class AuthNotifier extends Notifier<AuthState> {
  late final AuthRepository _repo = ref.read(authRepositoryProvider);
  late final SecureStorageService _secureStorage =
      ref.read(secureStorageProvider);

  @override
  AuthState build() => const AuthState();

  /// Auto/silent login on startup: validates stored tokens, refreshing the
  /// access token when expired, and restores the user session.
  Future<void> bootstrap() async {
    state = state.copyWith(status: AuthStatus.authenticating);
    try {
      String? access = await _secureStorage.readAccessToken();
      final String? refresh = await _secureStorage.readRefreshToken();

      if (access == null || refresh == null) {
        state = state.copyWith(status: AuthStatus.unauthenticated);
        return;
      }

      // Silent refresh if the access token is expired but refresh is valid.
      if (JwtHelper.isExpired(access)) {
        if (JwtHelper.isExpired(refresh)) {
          await _clearSession();
          state = state.copyWith(status: AuthStatus.unauthenticated);
          return;
        }
        final bool refreshed = await refreshTokens();
        if (!refreshed) {
          state = state.copyWith(status: AuthStatus.unauthenticated);
          return;
        }
        access = await _secureStorage.readAccessToken();
      }

      final Result<UserModel> result = await _repo.currentUser(access!);
      result.when(
        success: (UserModel user) => state = state.copyWith(
          status: AuthStatus.authenticated,
          user: user,
        ),
        failure: (Failure _) async {
          await _clearSession();
          state = state.copyWith(status: AuthStatus.unauthenticated);
        },
      );
    } catch (e, s) {
      AppLogger.e('bootstrap failed', e, s);
      state = state.copyWith(status: AuthStatus.unauthenticated);
    }
  }

  Future<bool> login({required String email, required String password}) async {
    state = state.copyWith(isSubmitting: true, clearFailure: true);
    final Result<AuthSession> result = await _repo.login(
      email: InputSanitizer.email(email),
      password: password,
    );
    return _consumeSession(result);
  }

  Future<bool> register({
    required String name,
    required String email,
    required String phone,
    required String password,
  }) async {
    state = state.copyWith(isSubmitting: true, clearFailure: true);
    final Result<AuthSession> result = await _repo.register(
      name: InputSanitizer.sanitize(name),
      email: InputSanitizer.email(email),
      phone: InputSanitizer.phone(phone),
      password: password,
    );
    return _consumeSession(result);
  }

  Future<bool> forgotPassword(String email) async {
    state = state.copyWith(isSubmitting: true, clearFailure: true);
    final Result<void> result =
        await _repo.forgotPassword(InputSanitizer.email(email));
    return _consumeVoid(result);
  }

  Future<bool> verifyOtp({required String email, required String otp}) async {
    state = state.copyWith(isSubmitting: true, clearFailure: true);
    final Result<void> result =
        await _repo.verifyOtp(email: InputSanitizer.email(email), otp: otp);
    return _consumeVoid(result);
  }

  Future<bool> resetPassword({
    required String email,
    required String otp,
    required String newPassword,
  }) async {
    state = state.copyWith(isSubmitting: true, clearFailure: true);
    final Result<void> result = await _repo.resetPassword(
      email: InputSanitizer.email(email),
      otp: otp,
      newPassword: newPassword,
    );
    return _consumeVoid(result);
  }

  /// Exchanges the refresh token for a fresh access/refresh pair.
  Future<bool> refreshTokens() async {
    final String? refresh = await _secureStorage.readRefreshToken();
    if (refresh == null || refresh.isEmpty) return false;
    final Result<AuthToken> result = await _repo.refreshToken(refresh);
    return result.when<Future<bool>>(
      success: (AuthToken token) async {
        await _persistToken(token);
        return true;
      },
      failure: (Failure _) async {
        await _clearSession();
        state = state.copyWith(status: AuthStatus.unauthenticated);
        return false;
      },
    );
  }

  /// Updates the in-memory user (e.g. after a profile edit).
  void updateUser(UserModel user) => state = state.copyWith(user: user);

  /// Secure logout: clears tokens, session storage and resets state.
  Future<void> logout() async {
    await _repo.logout();
    await _clearSession();
    state = const AuthState(status: AuthStatus.unauthenticated);
  }

  // ---- helpers -----------------------------------------------------------

  Future<bool> _consumeSession(Result<AuthSession> result) {
    return result.when<Future<bool>>(
      success: (AuthSession session) async {
        await _persistToken(session.token);
        state = state.copyWith(
          status: AuthStatus.authenticated,
          user: session.user,
          isSubmitting: false,
          clearFailure: true,
        );
        return true;
      },
      failure: (Failure failure) async {
        state = state.copyWith(isSubmitting: false, failure: failure);
        return false;
      },
    );
  }

  bool _consumeVoid(Result<void> result) {
    return result.when(
      success: (_) {
        state = state.copyWith(isSubmitting: false, clearFailure: true);
        return true;
      },
      failure: (Failure failure) {
        state = state.copyWith(isSubmitting: false, failure: failure);
        return false;
      },
    );
  }

  Future<void> _persistToken(AuthToken token) async {
    await _secureStorage.writeAccessToken(token.accessToken);
    await _secureStorage.writeRefreshToken(token.refreshToken);
  }

  Future<void> _clearSession() async {
    await _secureStorage.clearTokens();
    ref.read(storageServiceProvider).clearSession();
  }
}
