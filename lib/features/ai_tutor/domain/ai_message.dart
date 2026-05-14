/// AiMessage — Represents a single message in an AI chat
class AiMessage {
  final String id;
  final String chatId;
  final String role; // 'user' or 'assistant'
  final String content;
  final DateTime createdAt;

  AiMessage({
    required this.id,
    required this.chatId,
    required this.role,
    required this.content,
    required this.createdAt,
  });

  factory AiMessage.fromJson(Map<String, dynamic> json) {
    return AiMessage(
      id: json['id'] as String,
      chatId: json['chatId'] as String,
      role: json['role'] as String,
      content: json['content'] as String,
      createdAt: DateTime.parse(json['createdAt'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'chatId': chatId,
      'role': role,
      'content': content,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  /// Factory for creating a user message
  factory AiMessage.user(String content, {String? chatId}) {
    return AiMessage(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      chatId: chatId ?? '',
      role: 'user',
      content: content,
      createdAt: DateTime.now(),
    );
  }

  /// Factory for creating an assistant message
  factory AiMessage.assistant(String content, {String? chatId}) {
    return AiMessage(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      chatId: chatId ?? '',
      role: 'assistant',
      content: content,
      createdAt: DateTime.now(),
    );
  }

  bool get isUser => role == 'user';
  bool get isAssistant => role == 'assistant';
}
