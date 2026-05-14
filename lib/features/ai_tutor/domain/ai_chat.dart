import 'ai_message.dart';

/// AiChat — Represents an AI chat session
class AiChat {
  final String id;
  final String title;
  final String? context;
  final List<AiMessage> messages;
  final DateTime createdAt;
  final DateTime updatedAt;

  AiChat({
    required this.id,
    required this.title,
    this.context,
    required this.messages,
    required this.createdAt,
    required this.updatedAt,
  });

  factory AiChat.fromJson(Map<String, dynamic> json) {
    return AiChat(
      id: json['id'] as String,
      title: json['title'] as String,
      context: json['context'] as String?,
      messages: (json['messages'] as List?)
              ?.map((m) => AiMessage.fromJson(m))
              .toList() ??
          [],
      createdAt: DateTime.parse(json['createdAt'] as String),
      updatedAt: DateTime.parse(json['updatedAt'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'context': context,
      'messages': messages.map((m) => m.toJson()).toList(),
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
    };
  }

  int get messageCount => messages.length;
  AiMessage? get lastMessage => messages.isNotEmpty ? messages.last : null;
}
