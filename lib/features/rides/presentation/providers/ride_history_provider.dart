import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/di/repository_providers.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/utils/result.dart';
import '../../../../shared/models/ride_model.dart';

final rideHistoryProvider = FutureProvider<List<RideModel>>((ref) async {
  final Result<List<RideModel>> result =
      await ref.watch(rideRepositoryProvider).getRideHistory();
  return result.when(
    success: (List<RideModel> r) => r,
    failure: (Failure f) => throw f,
  );
});
