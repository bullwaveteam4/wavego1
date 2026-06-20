import 'dart:developer' as developer;

import 'package:flutter/foundation.dart';

/// Thin logging wrapper so logging policy lives in one place.
///
/// In release builds verbose/debug logs are suppressed; only warnings and
/// errors are emitted. Swap the implementation for a remote sink (Crashlytics,
/// Sentry, etc.) without touching call sites.
class AppLogger {
  AppLogger._();

  static void d(String message) {
    if (kDebugMode) developer.log(message, name: 'WaveGo');
  }

  static void i(String message) {
    if (kDebugMode) developer.log(message, name: 'WaveGo/INFO');
  }

  static void w(String message) {
    developer.log(message, name: 'WaveGo/WARN', level: 900);
  }

  static void e(String message, [Object? error, StackTrace? stack]) {
    developer.log(
      message,
      name: 'WaveGo/ERROR',
      level: 1000,
      error: error,
      stackTrace: stack,
    );
  }
}
