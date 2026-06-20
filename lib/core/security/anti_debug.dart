import 'package:flutter/foundation.dart';

/// Anti-debug / anti-tamper architecture layer.
///
/// This provides the *hook points* a production app would use to detect a
/// debugger, rooted/jailbroken device or an emulator. The concrete native
/// detection (e.g. via `freerasp`, `safe_device` or platform channels) can be
/// dropped into [isCompromised] without changing callers.
class AntiDebug {
  AntiDebug._();

  /// Whether the app is currently running in a debuggable build.
  static bool get isDebuggable => kDebugMode || kProfileMode;

  /// Placeholder for native integrity checks. Returns false in this mock build.
  /// Wire up real detection (root/jailbreak, hooking frameworks, emulators)
  /// behind this method before release.
  static Future<bool> isCompromised() async {
    // Example real-world checks (left as architecture):
    //  - rooted/jailbroken filesystem markers
    //  - debugger attachment (ptrace / TracerPid)
    //  - Frida/Xposed presence
    return false;
  }

  /// Convenience guard used at app start. Returning true means the app should
  /// degrade gracefully (e.g. block sensitive flows).
  static Future<bool> shouldRestrictSensitiveFeatures() async {
    if (isDebuggable) return false; // allow during development
    return isCompromised();
  }
}
