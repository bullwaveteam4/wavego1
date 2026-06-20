/// Prevents duplicate concurrent requests (e.g. double-tapping a submit
/// button) by sharing the in-flight [Future] keyed by a caller-supplied id.
class RequestDeduplicator {
  final Map<String, Future<dynamic>> _inFlight = <String, Future<dynamic>>{};

  /// Runs [action] unless an identical [key] is already in flight, in which
  /// case the existing future is awaited and its result reused.
  Future<T> run<T>(String key, Future<T> Function() action) {
    final Future<dynamic>? existing = _inFlight[key];
    if (existing != null) return existing.then((dynamic v) => v as T);

    final Future<T> future = action();
    _inFlight[key] = future;
    return future.whenComplete(() => _inFlight.remove(key));
  }

  bool isInFlight(String key) => _inFlight.containsKey(key);

  void clear() => _inFlight.clear();
}
