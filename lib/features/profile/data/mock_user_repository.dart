import '../../../core/error/failures.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/utils/result.dart';
import '../../../shared/models/ride_model.dart';
import '../../../shared/models/user_model.dart';
import '../../rides/data/mock_ride_repository.dart';
import '../domain/user_repository.dart';

/// Mock implementation of [UserRepository].
class MockUserRepository implements UserRepository {
  static const Duration _latency = Duration(milliseconds: 600);

  @override
  Future<Result<UserModel>> updateProfile(UserModel user) async {
    return Future<Result<UserModel>>.delayed(
      _latency,
      () => Success<UserModel>(user),
    );
  }

  @override
  Future<Result<void>> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    if (currentPassword == newPassword) {
      return const Error<void>(
        ValidationFailure('New password must differ from the current one.'),
      );
    }
    return Future<Result<void>>.delayed(
      _latency,
      () => const Success<void>(null),
    );
  }

  @override
  Future<Result<void>> deleteAccount() async {
    return Future<Result<void>>.delayed(
      _latency,
      () => const Success<void>(null),
    );
  }

  @override
  Future<Result<String>> downloadRideHistory() async {
    final List<RideModel> rides = MockRideRepository.seedHistory();
    final StringBuffer csv = StringBuffer()
      ..writeln('Ride ID,Date,From,To,Category,Fare,Status');
    for (final RideModel r in rides) {
      csv.writeln(
        '${r.id},${Formatters.dateTime(r.createdAt)},'
        '"${r.pickup.title}","${r.destination.title}",'
        '${r.category.label},${r.fare.toStringAsFixed(2)},${r.status.label}',
      );
    }
    return Future<Result<String>>.delayed(
      _latency,
      () => Success<String>(csv.toString()),
    );
  }
}
