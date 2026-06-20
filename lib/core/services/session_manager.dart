import 'dart:async';

import '../constants/app_constants.dart';

/// Inactivity-based session timeout manager.
///
/// Call [recordActivity] on user interactions; when the user is idle for longer
/// than [AppConstants.sessionTimeout] the [onTimeout] callback fires so the app
/// can lock or sign the user out.
class SessionManager {
  SessionManager({Duration? timeout})
      : _timeout = timeout ?? AppConstants.sessionTimeout;

  final Duration _timeout;
  Timer? _timer;
  void Function()? _onTimeout;
  bool _active = false;

  bool get isActive => _active;

  void start(void Function() onTimeout) {
    _onTimeout = onTimeout;
    _active = true;
    recordActivity();
  }

  void recordActivity() {
    if (!_active) return;
    _timer?.cancel();
    _timer = Timer(_timeout, () {
      _active = false;
      _onTimeout?.call();
    });
  }

  void stop() {
    _active = false;
    _timer?.cancel();
    _timer = null;
  }

  void dispose() => stop();
}
