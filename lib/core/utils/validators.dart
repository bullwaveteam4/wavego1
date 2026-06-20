/// Reusable, pure form validators.
///
/// Each returns `null` when valid (the contract Flutter's `TextFormField`
/// expects) or an error message string when invalid.
class Validators {
  Validators._();

  static final RegExp _emailRegex = RegExp(
    r'^[a-zA-Z0-9.!#$%&*+/=?^_`{|}~-]+@[a-zA-Z0-9-]+(?:\.[a-zA-Z0-9-]+)+$',
  );

  // E.164-ish: optional +, 8-15 digits.
  static final RegExp _phoneRegex = RegExp(r'^\+?[0-9]{8,15}$');

  static final RegExp _upperRegex = RegExp(r'[A-Z]');
  static final RegExp _lowerRegex = RegExp(r'[a-z]');
  static final RegExp _specialRegex = RegExp(r'[!@#$%^&*(),.?":{}|<>_\-]');

  static String? email(String? value) {
    final String v = (value ?? '').trim();
    if (v.isEmpty) return 'Email is required';
    if (!_emailRegex.hasMatch(v)) return 'Enter a valid email address';
    return null;
  }

  static String? phone(String? value) {
    final String v = (value ?? '').replaceAll(' ', '');
    if (v.isEmpty) return 'Phone number is required';
    if (!_phoneRegex.hasMatch(v)) return 'Enter a valid phone number';
    return null;
  }

  /// Password rules: 8+ chars, uppercase, lowercase and a special character.
  static String? password(String? value) {
    final String v = value ?? '';
    if (v.isEmpty) return 'Password is required';
    if (v.length < 8) return 'Must be at least 8 characters';
    if (!_upperRegex.hasMatch(v)) return 'Add an uppercase letter';
    if (!_lowerRegex.hasMatch(v)) return 'Add a lowercase letter';
    if (!_specialRegex.hasMatch(v)) return 'Add a special character';
    return null;
  }

  static String? confirmPassword(String? value, String original) {
    if ((value ?? '').isEmpty) return 'Please confirm your password';
    if (value != original) return 'Passwords do not match';
    return null;
  }

  static String? required(String? value, {String field = 'This field'}) {
    if ((value ?? '').trim().isEmpty) return '$field is required';
    return null;
  }

  static String? otp(String? value, {int length = 6}) {
    final String v = (value ?? '').trim();
    if (v.isEmpty) return 'Enter the verification code';
    if (v.length != length || int.tryParse(v) == null) {
      return 'Enter the $length-digit code';
    }
    return null;
  }

  static String? name(String? value) {
    final String v = (value ?? '').trim();
    if (v.isEmpty) return 'Name is required';
    if (v.length < 2) return 'Name is too short';
    return null;
  }

  /// Returns the password strength as a 0..1 fraction for UI meters.
  static double passwordStrength(String value) {
    if (value.isEmpty) return 0;
    int score = 0;
    if (value.length >= 8) score++;
    if (_upperRegex.hasMatch(value)) score++;
    if (_lowerRegex.hasMatch(value)) score++;
    if (_specialRegex.hasMatch(value)) score++;
    if (RegExp(r'[0-9]').hasMatch(value)) score++;
    return score / 5;
  }
}
