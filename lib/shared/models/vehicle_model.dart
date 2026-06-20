import 'package:equatable/equatable.dart';

import 'enums.dart';

/// A driver's vehicle. Part of the admin-ready data layer.
class VehicleModel extends Equatable {
  const VehicleModel({
    required this.id,
    required this.model,
    required this.plateNumber,
    required this.category,
    this.color = 'Black',
  });

  final String id;
  final String model;
  final String plateNumber;
  final RideCategory category;
  final String color;

  factory VehicleModel.fromJson(Map<String, dynamic> json) => VehicleModel(
        id: json['id'] as String,
        model: json['model'] as String,
        plateNumber: json['plateNumber'] as String,
        category: RideCategory.fromName(json['category'] as String?),
        color: json['color'] as String? ?? 'Black',
      );

  Map<String, dynamic> toJson() => <String, dynamic>{
        'id': id,
        'model': model,
        'plateNumber': plateNumber,
        'category': category.name,
        'color': color,
      };

  @override
  List<Object?> get props =>
      <Object?>[id, model, plateNumber, category, color];
}
