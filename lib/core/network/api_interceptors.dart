// ignore_for_file: prefer_initializing_formals
import 'package:dio/dio.dart';

import '../services/device_info_service.dart';
import '../services/secure_storage_service.dart';
import '../security/jwt_helper.dart';
import '../utils/app_logger.dart';

/// Attaches the bearer token, device id and standard headers to every request.
///
/// Also performs a single retry of the original request after a transparent
/// token refresh when the server returns 401.
class AuthInterceptor extends Interceptor {
  AuthInterceptor({
    required SecureStorageService secureStorage,
    required DeviceInfoService deviceInfo,
    required Future<bool> Function() onRefresh,
    required Dio dio,
  })  : _secureStorage = secureStorage,
        _deviceInfo = deviceInfo,
        _onRefresh = onRefresh,
        _dio = dio;

  final SecureStorageService _secureStorage;
  final DeviceInfoService _deviceInfo;
  final Future<bool> Function() _onRefresh;
  final Dio _dio;

  @override
  Future<void> onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    final String? token = await _secureStorage.readAccessToken();
    if (token != null && token.isNotEmpty) {
      options.headers['Authorization'] = 'Bearer $token';
    }
    options.headers['X-Device-Id'] = await _deviceInfo.getDeviceId();
    options.headers['X-Client'] = 'wavego-mobile';
    handler.next(options);
  }

  @override
  Future<void> onError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) async {
    final bool isUnauthorized = err.response?.statusCode == 401;
    final bool alreadyRetried = err.requestOptions.extra['retried'] == true;

    if (isUnauthorized && !alreadyRetried) {
      final bool refreshed = await _onRefresh();
      if (refreshed) {
        try {
          final RequestOptions ro = err.requestOptions;
          ro.extra['retried'] = true;
          final String? token = await _secureStorage.readAccessToken();
          if (token != null) ro.headers['Authorization'] = 'Bearer $token';
          final Response<dynamic> response = await _dio.fetch<dynamic>(ro);
          return handler.resolve(response);
        } catch (e) {
          AppLogger.w('Retry after refresh failed: $e');
        }
      }
    }
    handler.next(err);
  }
}

/// Refreshes the access token proactively when it is about to expire.
class TokenExpiryInterceptor extends Interceptor {
  TokenExpiryInterceptor({
    required SecureStorageService secureStorage,
    required Future<bool> Function() onRefresh,
  })  : _secureStorage = secureStorage,
        _onRefresh = onRefresh;

  final SecureStorageService _secureStorage;
  final Future<bool> Function() _onRefresh;

  @override
  Future<void> onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    final String? token = await _secureStorage.readAccessToken();
    if (token != null && JwtHelper.isExpired(token)) {
      await _onRefresh();
    }
    handler.next(options);
  }
}

/// Lightweight request/response logger (debug builds only).
class LoggingInterceptor extends Interceptor {
  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    AppLogger.d('--> ${options.method} ${options.uri}');
    handler.next(options);
  }

  @override
  void onResponse(Response<dynamic> response, ResponseInterceptorHandler handler) {
    AppLogger.d('<-- ${response.statusCode} ${response.requestOptions.uri}');
    handler.next(response);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    AppLogger.w('<-- ERROR ${err.response?.statusCode} '
        '${err.requestOptions.uri}: ${err.message}');
    handler.next(err);
  }
}
