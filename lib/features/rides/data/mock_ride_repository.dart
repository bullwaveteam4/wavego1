import 'dart:math' as math;

import '../../../core/utils/result.dart';
import '../../../shared/mock/mock_data.dart';
import '../../../shared/models/driver_model.dart';
import '../../../shared/models/enums.dart';
import '../../../shared/models/fare_estimate.dart';
import '../../../shared/models/location_model.dart';
import '../../../shared/models/promotion_model.dart';
import '../../../shared/models/ride_model.dart';
import '../domain/ride_repository.dart';

/// Mock implementation of [RideRepository] with a realistic, time-based ride
/// lifecycle simulation.
class MockRideRepository implements RideRepository {
  static const Duration _latency = Duration(milliseconds: 600);
  final math.Random _rng = math.Random();

  static const double _baseFarePerKm = 14.0;
  static const double _bookingFee = 25.0;

  @override
  Future<Result<List<DriverModel>>> getNearbyDrivers(LatLngModel around) async {
    return Future<Result<List<DriverModel>>>.delayed(
      _latency,
      () => Success<List<DriverModel>>(MockData.nearbyDrivers()),
    );
  }

  @override
  Future<Result<List<PlaceModel>>> searchPlaces(String query) async {
    final String q = query.trim().toLowerCase();
    final List<PlaceModel> results = q.isEmpty
        ? MockData.searchablePlaces
        : MockData.searchablePlaces
            .where((PlaceModel p) =>
                p.title.toLowerCase().contains(q) ||
                p.subtitle.toLowerCase().contains(q))
            .toList();
    return Future<Result<List<PlaceModel>>>.delayed(
      const Duration(milliseconds: 300),
      () => Success<List<PlaceModel>>(results),
    );
  }

  @override
  Future<Result<List<PlaceModel>>> getRecentPlaces() async =>
      Future<Result<List<PlaceModel>>>.delayed(
        _latency,
        () => const Success<List<PlaceModel>>(MockData.recentPlaces),
      );

  @override
  Future<Result<List<PlaceModel>>> getSavedPlaces() async =>
      Future<Result<List<PlaceModel>>>.delayed(
        _latency,
        () => const Success<List<PlaceModel>>(MockData.savedPlaces),
      );

  @override
  Future<Result<List<PromotionModel>>> getPromotions() async =>
      Future<Result<List<PromotionModel>>>.delayed(
        _latency,
        () => const Success<List<PromotionModel>>(MockData.promotions),
      );

  @override
  Future<Result<List<FareEstimate>>> estimateFares({
    required PlaceModel pickup,
    required PlaceModel destination,
  }) async {
    final double distance =
        math.max(0.8, pickup.location.distanceTo(destination.location));
    // Demand-based surge between 1.0x and 1.4x.
    final double surge = 1.0 + (_rng.nextInt(5) * 0.1);
    final List<FareEstimate> estimates = RideCategory.values.map((RideCategory c) {
      final double base = distance * _baseFarePerKm * c.fareMultiplier;
      final double total = (base + _bookingFee) * surge;
      final int eta = (distance * 2.5).ceil() + _rng.nextInt(4) + 2;
      return FareEstimate(
        category: c,
        distanceKm: distance,
        etaMinutes: eta,
        baseFare: base,
        total: double.parse(total.toStringAsFixed(0)),
        surgeMultiplier: double.parse(surge.toStringAsFixed(1)),
      );
    }).toList();
    return Future<Result<List<FareEstimate>>>.delayed(
      _latency,
      () => Success<List<FareEstimate>>(estimates),
    );
  }

  @override
  Future<Result<RideModel>> createBooking({
    required PlaceModel pickup,
    required PlaceModel destination,
    required RideCategory category,
    required PaymentMethod paymentMethod,
    required FareEstimate estimate,
  }) async {
    final RideModel ride = RideModel(
      id: 'ride_${DateTime.now().millisecondsSinceEpoch}',
      pickup: pickup,
      destination: destination,
      category: category,
      status: RideStatus.searching,
      fare: estimate.total,
      distanceKm: estimate.distanceKm,
      etaMinutes: estimate.etaMinutes,
      paymentMethod: paymentMethod,
      createdAt: DateTime.now(),
      otp: (1000 + _rng.nextInt(8999)).toString(),
    );
    return Future<Result<RideModel>>.delayed(
      _latency,
      () => Success<RideModel>(ride),
    );
  }

  @override
  Stream<RideModel> trackRide(RideModel ride) async* {
    final DriverModel driver = MockData.nearbyDrivers().firstWhere(
      (DriverModel d) => d.vehicle.category == ride.category,
      orElse: () => MockData.nearbyDrivers().first,
    );

    // Searching -> driver assigned
    await Future<void>.delayed(const Duration(seconds: 2));
    RideModel current = ride.copyWith(
      status: RideStatus.driverAssigned,
      driver: driver,
    );
    yield current;

    // Driver arriving (animate driver toward pickup)
    await Future<void>.delayed(const Duration(seconds: 2));
    current = current.copyWith(status: RideStatus.driverArriving);
    yield current;

    for (int i = 1; i <= 4; i++) {
      await Future<void>.delayed(const Duration(seconds: 1));
      final LatLngModel from = driver.location ?? ride.pickup.location;
      final LatLngModel moved = LatLngModel(
        from.latitude + (ride.pickup.location.latitude - from.latitude) * i / 4,
        from.longitude +
            (ride.pickup.location.longitude - from.longitude) * i / 4,
      );
      current = current.copyWith(driver: driver.copyWith(location: moved));
      yield current;
    }

    // Trip started
    await Future<void>.delayed(const Duration(seconds: 2));
    current = current.copyWith(status: RideStatus.tripStarted);
    yield current;

    // Trip completed
    await Future<void>.delayed(const Duration(seconds: 3));
    current = current.copyWith(
      status: RideStatus.tripCompleted,
      completedAt: DateTime.now(),
    );
    yield current;
  }

  @override
  Future<Result<void>> cancelRide(String rideId) async {
    return Future<Result<void>>.delayed(
      _latency,
      () => const Success<void>(null),
    );
  }

  @override
  Future<Result<RideModel>> rateRide({
    required RideModel ride,
    required double rating,
  }) async {
    return Future<Result<RideModel>>.delayed(
      _latency,
      () => Success<RideModel>(ride.copyWith(rating: rating)),
    );
  }

  @override
  Future<Result<List<RideModel>>> getRideHistory() async {
    return Future<Result<List<RideModel>>>.delayed(
      _latency,
      () => Success<List<RideModel>>(seedHistory()),
    );
  }

  /// Static seed history reused by the export feature.
  static List<RideModel> seedHistory() => <RideModel>[
        RideModel(
          id: 'ride_1001',
          pickup: MockData.currentLocation,
          destination: MockData.recentPlaces[0],
          category: RideCategory.sedan,
          status: RideStatus.tripCompleted,
          fare: 642,
          distanceKm: 34.2,
          etaMinutes: 52,
          paymentMethod: PaymentMethod.wallet,
          createdAt: DateTime.now().subtract(const Duration(hours: 4)),
          completedAt: DateTime.now()
              .subtract(const Duration(hours: 3, minutes: 8)),
          rating: 5,
        ),
        RideModel(
          id: 'ride_1000',
          pickup: MockData.savedPlaces[0],
          destination: MockData.recentPlaces[1],
          category: RideCategory.mini,
          status: RideStatus.tripCompleted,
          fare: 218,
          distanceKm: 12.1,
          etaMinutes: 28,
          paymentMethod: PaymentMethod.upi,
          createdAt: DateTime.now().subtract(const Duration(days: 1)),
          completedAt: DateTime.now()
              .subtract(const Duration(days: 1)),
          rating: 4,
        ),
        RideModel(
          id: 'ride_0999',
          pickup: MockData.savedPlaces[1],
          destination: MockData.recentPlaces[2],
          category: RideCategory.bike,
          status: RideStatus.cancelled,
          fare: 0,
          distanceKm: 6.4,
          etaMinutes: 18,
          paymentMethod: PaymentMethod.cash,
          createdAt: DateTime.now().subtract(const Duration(days: 3)),
        ),
      ];
}
