import 'package:equatable/equatable.dart';

import 'enums.dart';

/// An emergency contact attached to a user's safety profile.
class EmergencyContact extends Equatable {
  const EmergencyContact({
    required this.name,
    required this.phone,
    this.relation,
  });

  final String name;
  final String phone;
  final String? relation;

  factory EmergencyContact.fromJson(Map<String, dynamic> json) =>
      EmergencyContact(
        name: json['name'] as String,
        phone: json['phone'] as String,
        relation: json['relation'] as String?,
      );

  Map<String, dynamic> toJson() => <String, dynamic>{
        'name': name,
        'phone': phone,
        'relation': relation,
      };

  @override
  List<Object?> get props => <Object?>[name, phone, relation];
}

/// The authenticated app user.
class UserModel extends Equatable {
  const UserModel({
    required this.id,
    required this.name,
    required this.email,
    required this.phone,
    this.gender = Gender.preferNotToSay,
    this.photoUrl,
    this.emergencyContact,
    this.rating = 5.0,
    this.createdAt,
  });

  final String id;
  final String name;
  final String email;
  final String phone;
  final Gender gender;
  final String? photoUrl;
  final EmergencyContact? emergencyContact;
  final double rating;
  final DateTime? createdAt;

  factory UserModel.fromJson(Map<String, dynamic> json) => UserModel(
        id: json['id'] as String,
        name: json['name'] as String,
        email: json['email'] as String,
        phone: json['phone'] as String,
        gender: Gender.fromName(json['gender'] as String?),
        photoUrl: json['photoUrl'] as String?,
        emergencyContact: json['emergencyContact'] == null
            ? null
            : EmergencyContact.fromJson(
                json['emergencyContact'] as Map<String, dynamic>),
        rating: (json['rating'] as num?)?.toDouble() ?? 5.0,
        createdAt: json['createdAt'] == null
            ? null
            : DateTime.tryParse(json['createdAt'] as String),
      );

  Map<String, dynamic> toJson() => <String, dynamic>{
        'id': id,
        'name': name,
        'email': email,
        'phone': phone,
        'gender': gender.name,
        'photoUrl': photoUrl,
        'emergencyContact': emergencyContact?.toJson(),
        'rating': rating,
        'createdAt': createdAt?.toIso8601String(),
      };

  UserModel copyWith({
    String? name,
    String? email,
    String? phone,
    Gender? gender,
    String? photoUrl,
    EmergencyContact? emergencyContact,
    double? rating,
  }) =>
      UserModel(
        id: id,
        name: name ?? this.name,
        email: email ?? this.email,
        phone: phone ?? this.phone,
        gender: gender ?? this.gender,
        photoUrl: photoUrl ?? this.photoUrl,
        emergencyContact: emergencyContact ?? this.emergencyContact,
        rating: rating ?? this.rating,
        createdAt: createdAt,
      );

  String get initials {
    final List<String> parts = name.trim().split(RegExp(r'\s+'));
    if (parts.isEmpty || parts.first.isEmpty) return '?';
    if (parts.length == 1) return parts.first[0].toUpperCase();
    return (parts.first[0] + parts.last[0]).toUpperCase();
  }

  @override
  List<Object?> get props =>
      <Object?>[id, name, email, phone, gender, photoUrl, emergencyContact, rating];
}
