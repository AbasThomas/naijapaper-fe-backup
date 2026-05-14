/// Enhanced chat message model with support for reactions, replies, and rich content
class ChatMessage {
  final String id;
  final String senderId;
  final String senderName;
  final String senderAvatar;
  final String text;
  final DateTime timestamp;
  final MessageType type;
  final bool isBot;
  final bool isMe;
  
  // Rich features
  final List<MessageReaction> reactions;
  final ChatMessage? replyTo;
  final MessageAttachment? attachment;
  final bool isPinned;
  final bool isEdited;
  final MessageStatus status;
  
  const ChatMessage({
    required this.id,
    required this.senderId,
    required this.senderName,
    required this.senderAvatar,
    required this.text,
    required this.timestamp,
    this.type = MessageType.text,
    this.isBot = false,
    this.isMe = false,
    this.reactions = const [],
    this.replyTo,
    this.attachment,
    this.isPinned = false,
    this.isEdited = false,
    this.status = MessageStatus.sent,
  });

  ChatMessage copyWith({
    String? id,
    String? senderId,
    String? senderName,
    String? senderAvatar,
    String? text,
    DateTime? timestamp,
    MessageType? type,
    bool? isBot,
    bool? isMe,
    List<MessageReaction>? reactions,
    ChatMessage? replyTo,
    MessageAttachment? attachment,
    bool? isPinned,
    bool? isEdited,
    MessageStatus? status,
  }) {
    return ChatMessage(
      id: id ?? this.id,
      senderId: senderId ?? this.senderId,
      senderName: senderName ?? this.senderName,
      senderAvatar: senderAvatar ?? this.senderAvatar,
      text: text ?? this.text,
      timestamp: timestamp ?? this.timestamp,
      type: type ?? this.type,
      isBot: isBot ?? this.isBot,
      isMe: isMe ?? this.isMe,
      reactions: reactions ?? this.reactions,
      replyTo: replyTo ?? this.replyTo,
      attachment: attachment ?? this.attachment,
      isPinned: isPinned ?? this.isPinned,
      isEdited: isEdited ?? this.isEdited,
      status: status ?? this.status,
    );
  }
}

enum MessageType {
  text,
  image,
  file,
  poll,
  question,
  announcement,
}

enum MessageStatus {
  sending,
  sent,
  delivered,
  read,
  failed,
}

class MessageReaction {
  final String emoji;
  final List<String> userIds;
  final List<String> userNames;

  const MessageReaction({
    required this.emoji,
    required this.userIds,
    required this.userNames,
  });

  int get count => userIds.length;
}

class MessageAttachment {
  final String url;
  final String fileName;
  final AttachmentType type;
  final int? fileSize;
  final String? thumbnailUrl;

  const MessageAttachment({
    required this.url,
    required this.fileName,
    required this.type,
    this.fileSize,
    this.thumbnailUrl,
  });
}

enum AttachmentType {
  image,
  document,
  audio,
  video,
}

/// User typing indicator
class TypingUser {
  final String userId;
  final String userName;
  final DateTime startedAt;

  const TypingUser({
    required this.userId,
    required this.userName,
    required this.startedAt,
  });
}
