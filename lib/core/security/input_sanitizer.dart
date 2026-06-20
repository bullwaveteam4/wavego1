/// Input sanitisation utilities to defend against injection / XSS-style
/// payloads before values are persisted or sent to a backend.
class InputSanitizer {
  InputSanitizer._();

  static final RegExp _controlChars = RegExp(r'[\x00-\x1F\x7F]');
  static final RegExp _angleBrackets = RegExp(r'[<>]');

  /// Trims, strips control characters and removes angle brackets.
  static String sanitize(String input) {
    return input
        .trim()
        .replaceAll(_controlChars, '')
        .replaceAll(_angleBrackets, '');
  }

  /// Normalises an email: trims, lowercases and sanitises.
  static String email(String input) => sanitize(input).toLowerCase();

  /// Keeps only digits and a leading plus for phone numbers.
  static String phone(String input) {
    final String cleaned = input.replaceAll(RegExp(r'[^0-9+]'), '');
    return cleaned.startsWith('+')
        ? '+${cleaned.substring(1).replaceAll('+', '')}'
        : cleaned.replaceAll('+', '');
  }
}
