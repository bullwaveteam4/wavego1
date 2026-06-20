import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../features/auth/data/mock_auth_repository.dart';
import '../../features/auth/domain/auth_repository.dart';
import '../../features/notifications/data/mock_notification_repository.dart';
import '../../features/notifications/domain/notification_repository.dart';
import '../../features/payment/data/mock_payment_repository.dart';
import '../../features/payment/domain/payment_repository.dart';
import '../../features/profile/data/mock_user_repository.dart';
import '../../features/profile/domain/user_repository.dart';
import '../../features/rides/data/mock_ride_repository.dart';
import '../../features/rides/domain/ride_repository.dart';
import '../../features/wallet/data/mock_wallet_repository.dart';
import '../../features/wallet/domain/wallet_repository.dart';

/// Repository providers wired to the mock implementations.
///
/// To attach a real backend, swap the right-hand side for the real client
/// (e.g. `DioAuthRepository(ref.read(dioClientProvider).dio)`) — nothing else
/// in the app needs to change.

final authRepositoryProvider = Provider<AuthRepository>(
  (ref) => MockAuthRepository(),
);

final rideRepositoryProvider = Provider<RideRepository>(
  (ref) => MockRideRepository(),
);

final walletRepositoryProvider = Provider<WalletRepository>(
  (ref) => MockWalletRepository(),
);

final paymentRepositoryProvider = Provider<PaymentRepository>(
  (ref) => MockPaymentRepository(),
);

final userRepositoryProvider = Provider<UserRepository>(
  (ref) => MockUserRepository(),
);

final notificationRepositoryProvider = Provider<NotificationRepository>(
  (ref) => MockNotificationRepository(),
);
