import 'dart:math' as math;

import 'package:equatable/equatable.dart';

/// A simple geographic coordinate (decoupled from any maps SDK).
class LatLngModel extends Equatable {
  const LatLngModel(this.latitude, this.longitude);

  final double latitude;
  final double longitude;

  factory LatLngModel.fromJson(Map<String, dynamic> json) => LatLngModel(
        (json['lat'] as num).toDouble(),
        (json['lng'] as num).toDouble(),
      );

  Map<String, dynamic> toJson() =>
      <String, dynamic>{'lat': latitude, 'lng': longitude};

  /// Great-circle distance in kilometres (Haversine).
  double distanceTo(LatLngModel other) {
    const double earthRadiusKm = 6371;
    final double dLat = _deg2rad(other.latitude - latitude);
    final double dLng = _deg2rad(other.longitude - longitude);
    final double a = math.sin(dLat / 2) * math.sin(dLat / 2) +
        math.cos(_deg2rad(latitude)) *
            math.cos(_deg2rad(other.latitude)) *
            math.sin(dLng / 2) *
            math.sin(dLng / 2);
    return earthRadiusKm * 2 * math.atan2(math.sqrt(a), math.sqrt(1 - a));
  }

  static double _deg2rad(double deg) => deg * (math.pi / 180);

  @override
  List<Object?> get props => <Object?>[latitude, longitude];
}

/// A named place — a search result, recent location or saved place.
class PlaceModel extends Equatable {
  const PlaceModel({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.location,
    this.label,
    this.isSaved = false,
  });

  final String id;
  final String title;
  final String subtitle;
  final LatLngModel location;

  /// e.g. "Home", "Work" for saved places.
  final String? label;
  final bool isSaved;

  factory PlaceModel.fromJson(Map<String, dynamic> json) => PlaceModel(
        id: json['id'] as String,
        title: json['title'] as String,
        subtitle: json['subtitle'] as String,
        location: LatLngModel.fromJson(json['location'] as Map<String, dynamic>),
        label: json['label'] as String?,
        isSaved: json['isSaved'] as bool? ?? false,
      );

  Map<String, dynamic> toJson() => <String, dynamic>{
        'id': id,
        'title': title,
        'subtitle': subtitle,
        'location': location.toJson(),
        'label': label,
        'isSaved': isSaved,
      };

  @override
  List<Object?> get props =>
      <Object?>[id, title, subtitle, location, label, isSaved];
}
