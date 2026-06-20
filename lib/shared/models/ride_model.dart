import 'package:equatable/equatable.dart';

import 'driver_model.dart';
import 'enums.dart';
import 'location_model.dart';

/// A ride/booking record. Doubles as the booking entity for the admin-ready
/// data layer.
class RideModel extends Equatable {
  const RideModel({
    required this.id,
    required this.pickup,
    required this.destination,
    required this.category,
    required this.status,
    required this.fare,
    required this.distanceKm,
    required this.etaMinutes,
    required this.paymentMethod,
    required this.createdAt,
    this.driver,
    this.otp,
    this.completedAt,
    this.rating,
  });

  final String id;
  final PlaceModel pickup;
  final PlaceModel destination;
  final RideCategory category;
  final RideStatus status;
  final double fare;
  final double distanceKm;
  final int etaMinutes;
  final PaymentMethod paymentMethod;
  final DateTime createdAt;
  final DriverModel? driver;

  /// The OTP the rider shares with the driver to start the trip.
  final String? otp;
  final DateTime? completedAt;
  final double? rating;

  factory RideModel.fromJson(Map<String, dynamic> json) => RideModel(
        id: json['id'] as String,
        pickup: PlaceModel.fromJson(json['pickup'] as Map<String, dynamic>),
        destination:
            PlaceModel.fromJson(json['destination'] as Map<String, dynamic>),
        category: RideCategory.fromName(json['category'] as String?),
        status: RideStatus.fromName(json['status'] as String?),
        fare: (json['fare'] as num).toDouble(),
        distanceKm: (json['distanceKm'] as num).toDouble(),
        etaMinutes: json['etaMinutes'] as int,
        paymentMethod: PaymentMethod.fromName(json['paymentMethod'] as String?),
        createdAt: DateTime.parse(json['createdAt'] as String),
        driver: json['driver'] == null
            ? null
            : DriverModel.fromJson(json['driver'] as Map<String, dynamic>),
        otp: json['otp'] as String?,
        completedAt: json['completedAt'] == null
            ? null
            : DateTime.tryParse(json['completedAt'] as String),
        rating: (json['rating'] as num?)?.toDouble(),
      );

  Map<String, dynamic> toJson() => <String, dynamic>{
        'id': id,
        'pickup': pickup.toJson(),
        'destination': destination.toJson(),
        'category': category.name,
        'status': status.name,
        'fare': fare,
        'distanceKm': distanceKm,
        'etaMinutes': etaMinutes,
        'paymentMethod': paymentMethod.name,
        'createdAt': createdAt.toIso8601String(),
        'driver': driver?.toJson(),
        'otp': otp,
        'completedAt': completedAt?.toIso8601String(),
        'rating': rating,
      };

  RideModel copyWith({
    RideStatus? status,
    DriverModel? driver,
    DateTime? completedAt,
    double? rating,
  }) =>
      RideModel(
        id: id,
        pickup: pickup,
        destination: destination,
        category: category,
        status: status ?? this.status,
        fare: fare,
        distanceKm: distanceKm,
        etaMinutes: etaMinutes,
        paymentMethod: paymentMethod,
        createdAt: createdAt,
        driver: driver ?? this.driver,
        otp: otp,
        completedAt: completedAt ?? this.completedAt,
        rating: rating ?? this.rating,
      );

  @override
  List<Object?> get props =>
      <Object?>[id, status, category, fare, driver, createdAt, completedAt, rating];
}
