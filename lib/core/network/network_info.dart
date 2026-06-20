import 'package:connectivity_plus/connectivity_plus.dart';

/// Exposes connectivity status so repositories / UI can surface network-error
/// states and decide whether to hit the cache.
class NetworkInfo {
  NetworkInfo({Connectivity? connectivity})
      : _connectivity = connectivity ?? Connectivity();

  final Connectivity _connectivity;

  Future<bool> get isConnected async {
    final List<ConnectivityResult> result =
        await _connectivity.checkConnectivity();
    return !result.contains(ConnectivityResult.none);
  }

  Stream<bool> get onStatusChange => _connectivity.onConnectivityChanged
      .map((List<ConnectivityResult> r) => !r.contains(ConnectivityResult.none));
}
