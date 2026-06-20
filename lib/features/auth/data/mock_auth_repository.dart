import 'dart:convert';

import '../../../core/constants/app_constants.dart';
import '../../../core/error/failures.dart';
import '../../../core/utils/result.dart';
import '../../../shared/models/auth_session.dart';
import '../../../shared/models/auth_token.dart';
import '../../../shared/models/enums.dart';
import '../../../shared/models/user_model.dart';
import '../domain/auth_repository.dart';

/// In-memory mock implementation of [AuthRepository].
///
/// It mints structurally valid (unsigned) JWTs with real `exp` claims so the
/// token-expiry / refresh logic can be exercised end-to-end without a backend.
class MockAuthRepository implements AuthRepository {
  MockAuthRepository();

  static const Duration _latency = Duration(milliseconds: 700);

  /// Registered users keyed by email, with their password (mock only!).
  final Map<String, _Account> _accounts = <String, _Account>{
    'demo@wavego.app': _Account(
      password: 'Wavego@123',
      user: const UserModel(
        id: 'u_demo',
        name: 'Alex Rider',
        email: 'demo@wavego.app',
        phone: '+919876543210',
        gender: Gender.preferNotToSay,
        rating: 4.92,
      ),
    ),
  };

  /// In-flight OTPs keyed by email (mock always uses 123456).
  static const String _mockOtp = '123456';

  Future<T> _delayed<T>(T value) =>
      Future<T>.delayed(_latency, () => value);

  @override
  Future<Result<AuthSession>> login({
    required String email,
    required String password,
  }) async {
    final String key = email.toLowerCase().trim();
    final _Account? account = _accounts[key];
    if (account == null) {
      return _delayed(const Error<AuthSession>(
          AuthFailure('No account found for this email.', 'user_not_found')));
    }
    if (account.password != password) {
      return _delayed(const Error<AuthSession>(
          AuthFailure('Incorrect password. Please try again.', 'bad_password')));
    }
    return _delayed(Success<AuthSession>(_sessionFor(account.user)));
  }

  @override
  Future<Result<AuthSession>> register({
    required String name,
    required String email,
    required String phone,
    required String password,
  }) async {
    final String key = email.toLowerCase().trim();
    if (_accounts.containsKey(key)) {
      return _delayed(const Error<AuthSession>(
          AuthFailure('An account with this email already exists.', 'exists')));
    }
    final UserModel user = UserModel(
      id: 'u_${DateTime.now().millisecondsSinceEpoch}',
      name: name,
      email: key,
      phone: phone,
      createdAt: DateTime.now(),
    );
    _accounts[key] = _Account(password: password, user: user);
    return _delayed(Success<AuthSession>(_sessionFor(user)));
  }

  @override
  Future<Result<void>> forgotPassword(String email) async {
    // In mock mode the OTP is always 123456; a real backend would email/SMS it.
    return _delayed(const Success<void>(null));
  }

  @override
  Future<Result<void>> verifyOtp({
    required String email,
    required String otp,
  }) async {
    if (otp.trim() == _mockOtp) return _delayed(const Success<void>(null));
    return _delayed(const Error<void>(
        AuthFailure('Invalid verification code.', 'bad_otp')));
  }

  @override
  Future<Result<void>> resetPassword({
    required String email,
    required String otp,
    required String newPassword,
  }) async {
    if (otp.trim() != _mockOtp) {
      return _delayed(const Error<void>(
          AuthFailure('Invalid verification code.', 'bad_otp')));
    }
    final String key = email.toLowerCase().trim();
    final _Account? account = _accounts[key];
    if (account != null) {
      _accounts[key] = _Account(password: newPassword, user: account.user);
    }
    return _delayed(const Success<void>(null));
  }

  @override
  Future<Result<AuthToken>> refreshToken(String refreshToken) async {
    // Accept any non-empty refresh token in mock mode and reissue a pair.
    if (refreshToken.isEmpty) {
      return const Error<AuthToken>(AuthFailure('Session expired.'));
    }
    final String? sub = _subjectOf(refreshToken);
    return _delayed(Success<AuthToken>(_mintToken(sub ?? 'u_demo')));
  }

  @override
  Future<Result<void>> logout() async => _delayed(const Success<void>(null));

  @override
  Future<Result<UserModel>> currentUser(String accessToken) async {
    final String? sub = _subjectOf(accessToken);
    final _Account? account = _accounts.values
        .where((_Account a) => a.user.id == sub)
        .cast<_Account?>()
        .firstWhere((_) => true, orElse: () => null);
    if (account == null) {
      return const Error<UserModel>(AuthFailure('Session expired.'));
    }
    return _delayed(Success<UserModel>(account.user));
  }

  // ---- JWT helpers -------------------------------------------------------

  AuthSession _sessionFor(UserModel user) =>
      AuthSession(token: _mintToken(user.id), user: user);

  AuthToken _mintToken(String subject) => AuthToken(
        accessToken: _fakeJwt(subject, AppConstants.accessTokenLifetime),
        refreshToken: _fakeJwt(subject, AppConstants.refreshTokenLifetime),
      );

  String? _subjectOf(String token) {
    try {
      final List<String> parts = token.split('.');
      if (parts.length != 3) return null;
      final Map<String, dynamic> payload = jsonDecode(
          utf8.decode(base64Url.decode(base64Url.normalize(parts[1]))))
          as Map<String, dynamic>;
      return payload['sub'] as String?;
    } catch (_) {
      return null;
    }
  }

  /// Builds a structurally valid (but unsigned) JWT carrying `sub` and `exp`.
  String _fakeJwt(String subject, Duration lifetime) {
    final DateTime now = DateTime.now().toUtc();
    final Map<String, dynamic> header = <String, dynamic>{
      'alg': 'none',
      'typ': 'JWT',
    };
    final Map<String, dynamic> payload = <String, dynamic>{
      'sub': subject,
      'iat': now.millisecondsSinceEpoch ~/ 1000,
      'exp': now.add(lifetime).millisecondsSinceEpoch ~/ 1000,
      'iss': 'wavego-mock',
    };
    String enc(Map<String, dynamic> m) =>
        base64Url.encode(utf8.encode(jsonEncode(m))).replaceAll('=', '');
    return '${enc(header)}.${enc(payload)}.mocksignature';
  }
}

class _Account {
  const _Account({required this.password, required this.user});
  final String password;
  final UserModel user;
}
