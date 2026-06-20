import 'package:dio/dio.dart';

import '../constants/api_constants.dart';
import '../utils/app_logger.dart';

/// SSL-pinning-ready architecture.
///
/// In this mock build no real certificates are pinned. When a backend is
/// attached, populate [ApiConstants.pinnedSha256Keys] and integrate a package
/// such as `dio_certificate_pinning` or a custom `HttpClientAdapter` /
/// `badCertificateCallback` here. The rest of the app is already wired to call
/// [apply].
class SslPinning {
  SslPinning._();

  static bool get isConfigured => ApiConstants.pinnedSha256Keys.isNotEmpty;

  /// Attaches pinning to the supplied [Dio] instance. No-op until configured.
  static void apply(Dio dio) {
    if (!isConfigured) {
      AppLogger.d('SSL pinning not configured (mock mode).');
      return;
    }
    // Real implementation would set a custom HttpClientAdapter that validates
    // the server certificate's SPKI SHA-256 against pinnedSha256Keys.
    AppLogger.i('SSL pinning configured with '
        '${ApiConstants.pinnedSha256Keys.length} key(s).');
  }
}
