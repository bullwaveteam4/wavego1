import 'package:local_auth/local_auth.dart';

import '../utils/app_logger.dart';

/// Biometric authentication (fingerprint / Face ID) wrapper around
/// [LocalAuthentication].
class BiometricService {
  BiometricService({LocalAuthentication? auth})
      : _auth = auth ?? LocalAuthentication();

  final LocalAuthentication _auth;

  Future<bool> isAvailable() async {
    try {
      final bool supported = await _auth.isDeviceSupported();
      final bool canCheck = await _auth.canCheckBiometrics;
      return supported && canCheck;
    } catch (e) {
      AppLogger.w('Biometric availability check failed: $e');
      return false;
    }
  }

  Future<List<BiometricType>> availableTypes() async {
    try {
      return await _auth.getAvailableBiometrics();
    } catch (_) {
      return <BiometricType>[];
    }
  }

  /// Prompts the user for a biometric (or device credential) check.
  Future<bool> authenticate({
    String reason = 'Authenticate to continue with WaveGo',
  }) async {
    try {
      return await _auth.authenticate(
        localizedReason: reason,
        persistAcrossBackgrounding: true,
      );
    } catch (e) {
      AppLogger.w('Biometric auth failed: $e');
      return false;
    }
  }
}
