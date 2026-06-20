import 'package:equatable/equatable.dart';

import 'enums.dart';

/// A frequently-asked-question entry.
class FaqItem extends Equatable {
  const FaqItem({required this.question, required this.answer});

  final String question;
  final String answer;

  factory FaqItem.fromJson(Map<String, dynamic> json) => FaqItem(
        question: json['question'] as String,
        answer: json['answer'] as String,
      );

  Map<String, dynamic> toJson() =>
      <String, dynamic>{'question': question, 'answer': answer};

  @override
  List<Object?> get props => <Object?>[question, answer];
}

/// A user-raised support ticket.
class SupportTicket extends Equatable {
  const SupportTicket({
    required this.id,
    required this.subject,
    required this.description,
    required this.status,
    required this.createdAt,
  });

  final String id;
  final String subject;
  final String description;
  final SupportTicketStatus status;
  final DateTime createdAt;

  factory SupportTicket.fromJson(Map<String, dynamic> json) => SupportTicket(
        id: json['id'] as String,
        subject: json['subject'] as String,
        description: json['description'] as String,
        status: SupportTicketStatus.fromName(json['status'] as String?),
        createdAt: DateTime.parse(json['createdAt'] as String),
      );

  Map<String, dynamic> toJson() => <String, dynamic>{
        'id': id,
        'subject': subject,
        'description': description,
        'status': status.name,
        'createdAt': createdAt.toIso8601String(),
      };

  @override
  List<Object?> get props =>
      <Object?>[id, subject, description, status, createdAt];
}
