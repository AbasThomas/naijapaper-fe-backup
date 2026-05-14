import 'package:flutter/material.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:intl/intl.dart';
import '../../../core/theme/app_colors.dart';
import '../models/chat_message.dart';

class ChatMessageBubble extends StatelessWidget {
  final ChatMessage message;
  final Function(String emoji) onReaction;
  final VoidCallback onReply;
  final VoidCallback onLongPress;

  const ChatMessageBubble({
    super.key,
    required this.message,
    required this.onReaction,
    required this.onReply,
    required this.onLongPress,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onLongPress: onLongPress,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Row(
          mainAxisAlignment:
              message.isMe ? MainAxisAlignment.end : MainAxisAlignment.start,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            if (!message.isMe) ...[
              _buildAvatar(),
              const SizedBox(width: 8),
            ],
            Flexible(
              child: Column(
                crossAxisAlignment: message.isMe
                    ? CrossAxisAlignment.end
                    : CrossAxisAlignment.start,
                children: [
                  _buildMessageContent(context),
                  if (message.reactions.isNotEmpty)
                    _buildReactions(),
                ],
              ),
            ),
            if (message.isMe) const SizedBox(width: 8),
          ],
        ),
      ),
    );
  }

  Widget _buildAvatar() {
    return Container(
      width: 36,
      height: 36,
      decoration: BoxDecoration(
        color: message.isBot
            ? AppColors.primary.withOpacity(0.1)
            : AppColors.primaryLight.withOpacity(0.2),
        shape: BoxShape.circle,
      ),
      child: Center(
        child: Text(
          message.senderAvatar,
          style: const TextStyle(fontSize: 18),
        ),
      ),
    );
  }

  Widget _buildMessageContent(BuildContext context) {
    Color bubbleColor;
    Color textColor;
    Color? borderColor;

    if (message.isBot) {
      bubbleColor = AppColors.primary.withOpacity(0.08);
      textColor = AppColors.textPrimary;
      borderColor = AppColors.primary.withOpacity(0.25);
    } else if (message.isMe) {
      bubbleColor = AppColors.primary;
      textColor = AppColors.textOnPrimary;
      borderColor = null;
    } else {
      bubbleColor = AppColors.surface;
      textColor = AppColors.textPrimary;
      borderColor = AppColors.border;
    }

    return Container(
      constraints: BoxConstraints(
        maxWidth: MediaQuery.of(context).size.width * 0.75,
      ),
      decoration: BoxDecoration(
        color: bubbleColor,
        borderRadius: BorderRadius.only(
          topLeft: const Radius.circular(16),
          topRight: const Radius.circular(16),
          bottomLeft: Radius.circular(message.isMe ? 16 : 4),
          bottomRight: Radius.circular(message.isMe ? 4 : 16),
        ),
        border: borderColor != null ? Border.all(color: borderColor) : null,
        boxShadow: message.isMe
            ? null
            : [
                BoxShadow(
                  color: Colors.black.withOpacity(0.04),
                  blurRadius: 4,
                  offset: const Offset(0, 2),
                ),
              ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 10, 12, 8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Sender name (for non-me messages)
                if (!message.isMe)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 4),
                    child: Row(
                      children: [
                        Text(
                          message.senderName,
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.bold,
                            color: message.isBot
                                ? AppColors.primary
                                : AppColors.primaryDark,
                          ),
                        ),
                        if (message.isBot) ...[
                          const SizedBox(width: 4),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 6,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.primary.withOpacity(0.15),
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: const Text(
                              'BOT',
                              style: TextStyle(
                                fontSize: 9,
                                fontWeight: FontWeight.bold,
                                color: AppColors.primary,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),

                // Reply preview
                if (message.replyTo != null)
                  _buildReplyPreview(message.replyTo!),

                // Message text
                Text(
                  message.text,
                  style: TextStyle(
                    fontSize: 15,
                    color: textColor,
                    height: 1.4,
                  ),
                ),

                // Timestamp and status
                const SizedBox(height: 4),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      _formatTime(message.timestamp),
                      style: TextStyle(
                        fontSize: 11,
                        color: message.isMe
                            ? AppColors.textOnPrimary.withOpacity(0.7)
                            : AppColors.textSecondary,
                      ),
                    ),
                    if (message.isEdited) ...[
                      const SizedBox(width: 4),
                      Text(
                        '• edited',
                        style: TextStyle(
                          fontSize: 11,
                          color: message.isMe
                              ? AppColors.textOnPrimary.withOpacity(0.7)
                              : AppColors.textSecondary,
                        ),
                      ),
                    ],
                    if (message.isMe) ...[
                      const SizedBox(width: 4),
                      _buildStatusIcon(),
                    ],
                  ],
                ),
              ],
            ),
          ),

          // Bot action buttons
          if (message.isBot && message.type == MessageType.announcement)
            _buildBotActions(),
        ],
      ),
    );
  }

  Widget _buildReplyPreview(ChatMessage replyTo) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: message.isMe
            ? Colors.white.withOpacity(0.2)
            : AppColors.surfaceVariant,
        borderRadius: BorderRadius.circular(8),
        border: Border(
          left: BorderSide(
            color: message.isMe
                ? AppColors.textOnPrimary
                : AppColors.primary,
            width: 3,
          ),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            replyTo.senderName,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.bold,
              color: message.isMe
                  ? AppColors.textOnPrimary
                  : AppColors.primary,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            replyTo.text,
            style: TextStyle(
              fontSize: 13,
              color: message.isMe
                  ? AppColors.textOnPrimary.withOpacity(0.8)
                  : AppColors.textSecondary,
            ),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }

  Widget _buildBotActions() {
    return Container(
      padding: const EdgeInsets.fromLTRB(12, 0, 12, 10),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              color: AppColors.primary.withOpacity(0.15),
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                HugeIcon(
                  icon: HugeIcons.strokeRoundedCheckmarkCircle02,
                  color: AppColors.primary,
                  size: 14,
                ),
                SizedBox(width: 4),
                Text(
                  'Fact Check',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: AppColors.primary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatusIcon() {
    dynamic iconData;
    Color color = AppColors.textOnPrimary.withOpacity(0.7);

    switch (message.status) {
      case MessageStatus.sending:
        iconData = HugeIcons.strokeRoundedClock01;
        break;
      case MessageStatus.sent:
        iconData = HugeIcons.strokeRoundedCheckmarkCircle02;
        break;
      case MessageStatus.delivered:
        iconData = HugeIcons.strokeRoundedCheckmarkCircle02;
        break;
      case MessageStatus.read:
        iconData = HugeIcons.strokeRoundedCheckmarkCircle02;
        color = AppColors.success;
        break;
      case MessageStatus.failed:
        iconData = HugeIcons.strokeRoundedAlert01;
        color = AppColors.error;
        break;
    }

    return HugeIcon(
      icon: iconData,
      color: color,
      size: 14,
    );
  }

  Widget _buildReactions() {
    return Padding(
      padding: const EdgeInsets.only(top: 4),
      child: Wrap(
        spacing: 4,
        runSpacing: 4,
        children: message.reactions.map((reaction) {
          final hasReacted = reaction.userIds.contains('current_user');
          return GestureDetector(
            onTap: () => onReaction(reaction.emoji),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: hasReacted
                    ? AppColors.primary.withOpacity(0.15)
                    : AppColors.surfaceVariant,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: hasReacted
                      ? AppColors.primary.withOpacity(0.3)
                      : AppColors.border,
                  width: 1,
                ),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    reaction.emoji,
                    style: const TextStyle(fontSize: 14),
                  ),
                  if (reaction.count > 1) ...[
                    const SizedBox(width: 4),
                    Text(
                      '${reaction.count}',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: hasReacted
                            ? AppColors.primary
                            : AppColors.textSecondary,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  String _formatTime(DateTime timestamp) {
    final now = DateTime.now();
    final difference = now.difference(timestamp);

    if (difference.inMinutes < 1) {
      return 'Just now';
    } else if (difference.inHours < 1) {
      return '${difference.inMinutes}m ago';
    } else if (difference.inHours < 24) {
      return '${difference.inHours}h ago';
    } else {
      return DateFormat('HH:mm').format(timestamp);
    }
  }
}
