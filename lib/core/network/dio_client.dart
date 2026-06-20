// ignore_for_file: prefer_initializing_formals
import 'package:dio/dio.dart';

import '../constants/api_constants.dart';
import '../constants/app_constants.dart';
import '../security/ssl_pinning.dart';
import '../services/device_info_service.dart';
import '../services/secure_storage_service.dart';
import 'api_interceptors.dart';

/// Configures and exposes the shared [Dio] instance.
///
/// This is the single seam through which a real backend is attached: the mock
/// repositories don't use it today, but the interceptors, SSL-pinning hook and
/// token-refresh wiring are all production-ready.
class DioClient {
  DioClient({
    required SecureStorageService secureStorage,
    required DeviceInfoService deviceInfo,
  })  : _secureStorage = secureStorage,
        _deviceInfo = deviceInfo {
    _dio = Dio(
      BaseOptions(
        baseUrl: ApiConstants.baseUrl,
        connectTimeout: AppConstants.connectTimeout,
        receiveTimeout: AppConstants.receiveTimeout,
        contentType: 'application/json',
        responseType: ResponseType.json,
      ),
    );

    SslPinning.apply(_dio);

    _dio.interceptors.addAll(<Interceptor>[
      TokenExpiryInterceptor(
        secureStorage: _secureStorage,
        onRefresh: _refreshToken,
      ),
      AuthInterceptor(
        secureStorage: _secureStorage,
        deviceInfo: _deviceInfo,
        onRefresh: _refreshToken,
        dio: _dio,
      ),
      LoggingInterceptor(),
    ]);
  }

  final SecureStorageService _secureStorage;
  final DeviceInfoService _deviceInfo;
  late final Dio _dio;

  Dio get dio => _dio;

  /// Token-refresh callback. Wired to a no-op in mock mode (mock auth handles
  /// refresh itself); the real backend would POST the refresh token here.
  Future<bool> Function() _refreshOverride = () async => false;

  set onRefreshToken(Future<bool> Function() callback) =>
      _refreshOverride = callback;

  Future<bool> _refreshToken() => _refreshOverride();
}
