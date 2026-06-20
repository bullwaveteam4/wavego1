import 'package:equatable/equatable.dart';

import 'location_model.dart';
import 'vehicle_model.dart';

/// A driver assigned to a ride. Part of the admin-ready data layer.
class DriverModel extends Equatable {
  const DriverModel({
    required this.id,
    required this.name,
    required this.phone,
    required this.rating,
    required this.photoUrl,
    required this.vehicle,
    required this.totalTrips,
    this.location,
  });

  final String id;
  final String name;
  final String phone;
  final double rating;
  final String photoUrl;
  final VehicleModel vehicle;
  final int totalTrips;
  final LatLngModel? location;

  factory DriverModel.fromJson(Map<String, dynamic> json) => DriverModel(
        id: json['id'] as String,
        name: json['name'] as String,
        phone: json['phone'] as String,
        rating: (json['rating'] as num).toDouble(),
        photoUrl: json['photoUrl'] as String,
        vehicle:
            VehicleModel.fromJson(json['vehicle'] as Map<String, dynamic>),
        totalTrips: json['totalTrips'] as int? ?? 0,
        location: json['location'] == null
            ? null
            : LatLngModel.fromJson(json['location'] as Map<String, dynamic>),
      );

  Map<String, dynamic> toJson() => <String, dynamic>{
        'id': id,
        'name': name,
        'phone': phone,
        'rating': rating,
        'photoUrl': photoUrl,
        'vehicle': vehicle.toJson(),
        'totalTrips': totalTrips,
        'location': location?.toJson(),
      };

  DriverModel copyWith({LatLngModel? location}) => DriverModel(
        id: id,
        name: name,
        phone: phone,
        rating: rating,
        photoUrl: photoUrl,
        vehicle: vehicle,
        totalTrips: totalTrips,
        location: location ?? this.location,
      );

  @override
  List<Object?> get props =>
      <Object?>[id, name, phone, rating, photoUrl, vehicle, totalTrips, location];
}
