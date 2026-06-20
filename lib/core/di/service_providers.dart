import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../network/dio_client.dart';
import '../network/network_info.dart';
import '../security/request_deduplicator.dart';
import '../services/biometric_service.dart';
import '../services/device_info_service.dart';
import '../services/local_notification_service.dart';
import '../services/secure_storage_service.dart';
import '../services/session_manager.dart';
import '../services/storage_service.dart';

/// Dependency-injection providers for app-wide singletons.
///
/// [storageServiceProvider] is overridden in `main` with an already-initialised
/// instance (Hive boxes must be opened before use).

final secureStorageProvider = Provider<SecureStorageService>(
  (ref) => SecureStorageService(),
);

/// Overridden in main() with an initialised instance.
final storageServiceProvider = Provider<StorageService>(
  (ref) => throw UnimplementedError(
    'storageServiceProvider must be overridden in main()',
  ),
);

final deviceInfoProvider = Provider<DeviceInfoService>(
  (ref) => DeviceInfoService(ref.read(secureStorageProvider)),
);

final biometricServiceProvider = Provider<BiometricService>(
  (ref) => BiometricService(),
);

final networkInfoProvider = Provider<NetworkInfo>((ref) => NetworkInfo());

final sessionManagerProvider = Provider<SessionManager>((ref) {
  final SessionManager manager = SessionManager();
  ref.onDispose(manager.dispose);
  return manager;
});

final requestDeduplicatorProvider = Provider<RequestDeduplicator>(
  (ref) => RequestDeduplicator(),
);

final localNotificationServiceProvider = Provider<LocalNotificationService>(
  (ref) {
    final LocalNotificationService service = LocalNotificationService();
    ref.onDispose(service.dispose);
    return service;
  },
);

final dioClientProvider = Provider<DioClient>(
  (ref) => DioClient(
    secureStorage: ref.read(secureStorageProvider),
    deviceInfo: ref.read(deviceInfoProvider),
  ),
);
