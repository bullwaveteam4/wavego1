import 'package:equatable/equatable.dart';

/// A promotional banner shown on the home dashboard.
class PromotionModel extends Equatable {
  const PromotionModel({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.ctaLabel,
    this.colorHex = '0xFF2563EB',
  });

  final String id;
  final String title;
  final String subtitle;
  final String ctaLabel;
  final String colorHex;

  factory PromotionModel.fromJson(Map<String, dynamic> json) => PromotionModel(
        id: json['id'] as String,
        title: json['title'] as String,
        subtitle: json['subtitle'] as String,
        ctaLabel: json['ctaLabel'] as String,
        colorHex: json['colorHex'] as String? ?? '0xFF2563EB',
      );

  Map<String, dynamic> toJson() => <String, dynamic>{
        'id': id,
        'title': title,
        'subtitle': subtitle,
        'ctaLabel': ctaLabel,
        'colorHex': colorHex,
      };

  @override
  List<Object?> get props =>
      <Object?>[id, title, subtitle, ctaLabel, colorHex];
}
