import 'package:equatable/equatable.dart';

/// The user's wallet snapshot.
class WalletModel extends Equatable {
  const WalletModel({
    required this.balance,
    required this.cashbackEarned,
    this.currency = 'INR',
  });

  final double balance;
  final double cashbackEarned;
  final String currency;

  factory WalletModel.fromJson(Map<String, dynamic> json) => WalletModel(
        balance: (json['balance'] as num).toDouble(),
        cashbackEarned: (json['cashbackEarned'] as num?)?.toDouble() ?? 0,
        currency: json['currency'] as String? ?? 'INR',
      );

  Map<String, dynamic> toJson() => <String, dynamic>{
        'balance': balance,
        'cashbackEarned': cashbackEarned,
        'currency': currency,
      };

  WalletModel copyWith({double? balance, double? cashbackEarned}) => WalletModel(
        balance: balance ?? this.balance,
        cashbackEarned: cashbackEarned ?? this.cashbackEarned,
        currency: currency,
      );

  @override
  List<Object?> get props => <Object?>[balance, cashbackEarned, currency];
}

/// A promotional coupon.
class CouponModel extends Equatable {
  const CouponModel({
    required this.code,
    required this.title,
    required this.description,
    required this.discountPercent,
    required this.expiresAt,
  });

  final String code;
  final String title;
  final String description;
  final int discountPercent;
  final DateTime expiresAt;

  factory CouponModel.fromJson(Map<String, dynamic> json) => CouponModel(
        code: json['code'] as String,
        title: json['title'] as String,
        description: json['description'] as String,
        discountPercent: json['discountPercent'] as int,
        expiresAt: DateTime.parse(json['expiresAt'] as String),
      );

  Map<String, dynamic> toJson() => <String, dynamic>{
        'code': code,
        'title': title,
        'description': description,
        'discountPercent': discountPercent,
        'expiresAt': expiresAt.toIso8601String(),
      };

  @override
  List<Object?> get props =>
      <Object?>[code, title, description, discountPercent, expiresAt];
}
