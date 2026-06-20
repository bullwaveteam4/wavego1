import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/di/repository_providers.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/utils/result.dart';
import '../../../../shared/mock/mock_data.dart';
import '../../../../shared/models/driver_model.dart';
import '../../../../shared/models/location_model.dart';
import '../../../../shared/models/promotion_model.dart';

/// Read-only data providers backing the home dashboard.

final nearbyDriversProvider = FutureProvider<List<DriverModel>>((ref) async {
  final Result<List<DriverModel>> result = await ref
      .watch(rideRepositoryProvider)
      .getNearbyDrivers(MockData.cityCenter);
  return result.when(
    success: (List<DriverModel> d) => d,
    failure: (Failure f) => throw f,
  );
});

final recentPlacesProvider = FutureProvider<List<PlaceModel>>((ref) async {
  final Result<List<PlaceModel>> result =
      await ref.watch(rideRepositoryProvider).getRecentPlaces();
  return result.when(
    success: (List<PlaceModel> p) => p,
    failure: (Failure f) => throw f,
  );
});

final savedPlacesProvider = FutureProvider<List<PlaceModel>>((ref) async {
  final Result<List<PlaceModel>> result =
      await ref.watch(rideRepositoryProvider).getSavedPlaces();
  return result.when(
    success: (List<PlaceModel> p) => p,
    failure: (Failure f) => throw f,
  );
});

final promotionsProvider = FutureProvider<List<PromotionModel>>((ref) async {
  final Result<List<PromotionModel>> result =
      await ref.watch(rideRepositoryProvider).getPromotions();
  return result.when(
    success: (List<PromotionModel> p) => p,
    failure: (Failure f) => throw f,
  );
});

/// The user's current location (mocked).
final currentLocationProvider = Provider<PlaceModel>((_) => MockData.currentLocation);
