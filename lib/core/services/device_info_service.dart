import 'package:uuid/uuid.dart';

import 'secure_storage_service.dart';

/// Device identification layer.
///
/// Generates and persists a stable, anonymous device identifier in secure
/// storage. The id is attached to requests via an interceptor so the backend
/// can implement device-based trust / fraud checks later.
class DeviceInfoService {
  DeviceInfoService(this._secureStorage);

  final SecureStorageService _secureStorage;
  String? _cached;

  Future<String> getDeviceId() async {
    if (_cached != null) return _cached!;
    String? id = await _secureStorage.readDeviceId();
    if (id == null || id.isEmpty) {
      id = const Uuid().v4();
      await _secureStorage.writeDeviceId(id);
    }
    _cached = id;
    return id;
  }
}
