import 'package:equatable/equatable.dart';

import 'enums.dart';

/// A fare quote for a given ride category and trip.
class FareEstimate extends Equatable {
  const FareEstimate({
    required this.category,
    required this.distanceKm,
    required this.etaMinutes,
    required this.baseFare,
    required this.total,
    this.surgeMultiplier = 1.0,
  });

  final RideCategory category;
  final double distanceKm;
  final int etaMinutes;
  final double baseFare;
  final double total;
  final double surgeMultiplier;

  bool get hasSurge => surgeMultiplier > 1.0;

  factory FareEstimate.fromJson(Map<String, dynamic> json) => FareEstimate(
        category: RideCategory.fromName(json['category'] as String?),
        distanceKm: (json['distanceKm'] as num).toDouble(),
        etaMinutes: json['etaMinutes'] as int,
        baseFare: (json['baseFare'] as num).toDouble(),
        total: (json['total'] as num).toDouble(),
        surgeMultiplier: (json['surgeMultiplier'] as num?)?.toDouble() ?? 1.0,
      );

  Map<String, dynamic> toJson() => <String, dynamic>{
        'category': category.name,
        'distanceKm': distanceKm,
        'etaMinutes': etaMinutes,
        'baseFare': baseFare,
        'total': total,
        'surgeMultiplier': surgeMultiplier,
      };

  @override
  List<Object?> get props =>
      <Object?>[category, distanceKm, etaMinutes, baseFare, total, surgeMultiplier];
}
