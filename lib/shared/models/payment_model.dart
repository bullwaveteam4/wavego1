import 'package:equatable/equatable.dart';

import 'enums.dart';

/// A saved card or payment instrument.
class SavedCard extends Equatable {
  const SavedCard({
    required this.id,
    required this.holderName,
    required this.last4,
    required this.brand,
    required this.expiry,
    this.method = PaymentMethod.creditCard,
    this.isDefault = false,
  });

  final String id;
  final String holderName;
  final String last4;
  final String brand; // Visa, Mastercard, RuPay...
  final String expiry; // MM/YY
  final PaymentMethod method;
  final bool isDefault;

  factory SavedCard.fromJson(Map<String, dynamic> json) => SavedCard(
        id: json['id'] as String,
        holderName: json['holderName'] as String,
        last4: json['last4'] as String,
        brand: json['brand'] as String,
        expiry: json['expiry'] as String,
        method: PaymentMethod.fromName(json['method'] as String?),
        isDefault: json['isDefault'] as bool? ?? false,
      );

  Map<String, dynamic> toJson() => <String, dynamic>{
        'id': id,
        'holderName': holderName,
        'last4': last4,
        'brand': brand,
        'expiry': expiry,
        'method': method.name,
        'isDefault': isDefault,
      };

  @override
  List<Object?> get props =>
      <Object?>[id, holderName, last4, brand, expiry, method, isDefault];
}
