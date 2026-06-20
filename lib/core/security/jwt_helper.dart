import 'dart:convert';

/// Minimal, dependency-free JWT decoding/expiry helper.
///
/// Note: this only *decodes* the token to read claims such as `exp` — it does
/// not verify the signature (verification is the backend's responsibility).
class JwtHelper {
  JwtHelper._();

  /// Decodes the payload claims of a JWT. Returns an empty map if malformed.
  static Map<String, dynamic> decode(String token) {
    try {
      final List<String> parts = token.split('.');
      if (parts.length != 3) return <String, dynamic>{};
      final String normalized = base64Url.normalize(parts[1]);
      final String payload = utf8.decode(base64Url.decode(normalized));
      final Object? decoded = jsonDecode(payload);
      return decoded is Map<String, dynamic> ? decoded : <String, dynamic>{};
    } catch (_) {
      return <String, dynamic>{};
    }
  }

  /// Returns the token expiry, or null when no `exp` claim is present.
  static DateTime? expiry(String token) {
    final Map<String, dynamic> claims = decode(token);
    final Object? exp = claims['exp'];
    if (exp is int) {
      return DateTime.fromMillisecondsSinceEpoch(exp * 1000, isUtc: true);
    }
    return null;
  }

  /// True when the token is expired or expires within [leeway].
  static bool isExpired(String token,
      {Duration leeway = const Duration(seconds: 30)}) {
    final DateTime? exp = expiry(token);
    if (exp == null) return false;
    return DateTime.now().toUtc().add(leeway).isAfter(exp);
  }

  /// Extracts the subject (user id) claim if present.
  static String? subject(String token) => decode(token)['sub']?.toString();
}
