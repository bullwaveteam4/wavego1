import '../../../core/utils/result.dart';
import '../../../shared/models/driver_model.dart';
import '../../../shared/models/enums.dart';
import '../../../shared/models/fare_estimate.dart';
import '../../../shared/models/location_model.dart';
import '../../../shared/models/promotion_model.dart';
import '../../../shared/models/ride_model.dart';

/// Contract for ride discovery, booking and tracking.
abstract interface class RideRepository {
  Future<Result<List<DriverModel>>> getNearbyDrivers(LatLngModel around);

  Future<Result<List<PlaceModel>>> searchPlaces(String query);

  Future<Result<List<PlaceModel>>> getRecentPlaces();

  Future<Result<List<PlaceModel>>> getSavedPlaces();

  Future<Result<List<PromotionModel>>> getPromotions();

  /// Returns a fare estimate for every ride category for the given trip.
  Future<Result<List<FareEstimate>>> estimateFares({
    required PlaceModel pickup,
    required PlaceModel destination,
  });

  Future<Result<RideModel>> createBooking({
    required PlaceModel pickup,
    required PlaceModel destination,
    required RideCategory category,
    required PaymentMethod paymentMethod,
    required FareEstimate estimate,
  });

  /// Emits the ride as its status advances through the lifecycle (driver
  /// assigned -> arriving -> started -> completed) and the driver moves.
  Stream<RideModel> trackRide(RideModel ride);

  Future<Result<void>> cancelRide(String rideId);

  Future<Result<RideModel>> rateRide({
    required RideModel ride,
    required double rating,
  });

  Future<Result<List<RideModel>>> getRideHistory();
}
