import 'package:equatable/equatable.dart';

import 'enums.dart';

/// A wallet / payment transaction record.
class TransactionModel extends Equatable {
  const TransactionModel({
    required this.id,
    required this.title,
    required this.amount,
    required this.type,
    required this.method,
    required this.createdAt,
    this.isCashback = false,
  });

  final String id;
  final String title;
  final double amount;
  final TransactionType type;
  final PaymentMethod method;
  final DateTime createdAt;
  final bool isCashback;

  factory TransactionModel.fromJson(Map<String, dynamic> json) =>
      TransactionModel(
        id: json['id'] as String,
        title: json['title'] as String,
        amount: (json['amount'] as num).toDouble(),
        type: TransactionType.fromName(json['type'] as String?),
        method: PaymentMethod.fromName(json['method'] as String?),
        createdAt: DateTime.parse(json['createdAt'] as String),
        isCashback: json['isCashback'] as bool? ?? false,
      );

  Map<String, dynamic> toJson() => <String, dynamic>{
        'id': id,
        'title': title,
        'amount': amount,
        'type': type.name,
        'method': method.name,
        'createdAt': createdAt.toIso8601String(),
        'isCashback': isCashback,
      };

  @override
  List<Object?> get props =>
      <Object?>[id, title, amount, type, method, createdAt, isCashback];
}