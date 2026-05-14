import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hugeicons/hugeicons.dart';
import 'dart:async';
import '../../core/theme/app_colors.dart';
import '../../core/services/socket_service.dart';
import '../../core/services/socket_provider.dart';
import 'models/chat_message.dart';
import 'widgets/chat_message_bubble.dart';
import 'widgets/chat_input_bar.dart';
import 'widgets/chat_app_bar.dart';
import 'widgets/typing_indicator.dart';

class StudyGroupScreen extends ConsumerStatefulWidget {
  final String groupId;
  const StudyGroupScreen({super.key, required this.groupId});

  @override
  ConsumerState<StudyGroupScreen> createState() => _StudyGroupScreenState();
}

class _StudyGroupScreenState extends ConsumerState<StudyGroupScreen> with TickerProviderStateMixin {
  final TextEditingController _messageController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  final FocusNode _messageFocusNode = FocusNode();
  
  List<ChatMessage> _messages = [];
  List<TypingUser> _typingUsers = [];
  ChatMessage? _replyingTo;
  bool _showScrollToBottom = false;
  
  StreamSubscription<GroupMessage>? _messageSubscription;
  StreamSubscription<TypingEvent>? _typingSubscription;
  Timer? _typingTimer;
  
  @override
  void initState() {
    super.initState();
    _initializeMessages();
    _scrollController.addListener(_onScroll);
    _initializeWebSocket();
  }

  @override
  void dispose() {
    _messageController.dispose();
    _scrollController.dispose();
    _messageFocusNode.dispose();
    _messageSubscription?.cancel();
    _typingSubscription?.cancel();
    _typingTimer?.cancel();
    
    // Leave room on dispose
    final socketService = ref.read(socketServiceProvider);
    socketService.leaveRoom(widget.groupId);
    
    super.dispose();
  }

  /// Initialize WebSocket connection and listeners
  void _initializeWebSocket() {
    final socketService = ref.read(socketServiceProvider);
    
    // Connect to WebSocket if not already connected
    if (!socketService.isConnected) {
      socketService.connect();
    }
    
    // Join the group room
    Future.delayed(const Duration(milliseconds: 500), () {
      socketService.joinRoom(widget.groupId);
    });
    
    // Listen for incoming messages
    _messageSubscription = socketService.messageStream
        .where((message) => message.groupId == widget.groupId)
        .listen((groupMessage) {
      _handleIncomingMessage(groupMessage);
    });
    
    // Listen for typing events
    _typingSubscription = socketService.typingStream.listen((event) {
      _handleTypingEvent(event);
    });
  }

  /// Handle incoming WebSocket message
  void _handleIncomingMessage(GroupMessage groupMessage) {
    if (!mounted) return;
    
    final chatMessage = ChatMessage(
      id: groupMessage.id,
      senderId: groupMessage.sender.id,
      senderName: groupMessage.sender.name,
      senderAvatar: groupMessage.sender.avatarUrl ?? '👤',
      text: groupMessage.content,
      timestamp: groupMessage.createdAt,
      isBot: groupMessage.isAiMessage,
      type: _mapMessageType(groupMessage.type),
      isMe: false, // Will be updated based on current user
    );
    
    setState(() {
      _messages.add(chatMessage);
    });
    
    // Auto scroll to bottom if near bottom
    if (_scrollController.hasClients) {
      final isNearBottom = _scrollController.offset >= 
          _scrollController.position.maxScrollExtent - 100;
      if (isNearBottom) {
        Future.delayed(const Duration(milliseconds: 100), _scrollToBottom);
      }
    }
  }

  /// Handle typing event
  void _handleTypingEvent(TypingEvent event) {
    if (!mounted) return;
    
    setState(() {
      // Remove existing typing indicator for this user
      _typingUsers.removeWhere((u) => u.userId == event.userId);
      
      // Add new typing indicator
      _typingUsers.add(TypingUser(
        userId: event.userId,
        userName: 'User', // You can fetch user name from cache
        startedAt: DateTime.now(),
      ));
    });
    
    // Remove typing indicator after 3 seconds
    Future.delayed(const Duration(seconds: 3), () {
      if (mounted) {
        setState(() {
          _typingUsers.removeWhere((u) => u.userId == event.userId);
        });
      }
    });
  }

  /// Map WebSocket message type to ChatMessage type
  MessageType _mapMessageType(String type) {
    switch (type) {
      case 'AI_FACT_CHECK':
        return MessageType.text; // Use text for now, or add aiCorrection to MessageType enum
      case 'QUESTION_CARD':
        return MessageType.text; // Use text for now, or add questionCard to MessageType enum
      default:
        return MessageType.text;
    }
  }

  void _initializeMessages() {
    // Sample messages with rich features
    _messages = [
      ChatMessage(
        id: '1',
        senderId: 'bot_1',
        senderName: 'AI Moderator',
        senderAvatar: '🤖',
        text: 'Welcome to JAMB Mathematics study group! Feel free to ask questions and help each other. Remember to keep discussions respectful and on-topic.',
        timestamp: DateTime.now().subtract(const Duration(hours: 2)),
        isBot: true,
        type: MessageType.announcement,
        isPinned: true,
      ),
      ChatMessage(
        id: '2',
        senderId: 'user_1',
        senderName: 'Chika',
        senderAvatar: '👩🏾',
        text: 'Abeg, who fit explain quadratic formula? I dey confused with the discriminant part 😭',
        timestamp: DateTime.now().subtract(const Duration(hours: 1, minutes: 45)),
        reactions: [
          const MessageReaction(
            emoji: '👍',
            userIds: ['user_2', 'user_3'],
            userNames: ['Tunde', 'Amina'],
          ),
          const MessageReaction(
            emoji: '❤️',
            userIds: ['user_4'],
            userNames: ['Emeka'],
          ),
        ],
      ),
      ChatMessage(
        id: '3',
        senderId: 'user_2',
        senderName: 'Tunde',
        senderAvatar: '👨🏿',
        text: 'The discriminant na b² - 4ac. If e positive, you go get 2 real roots. If e zero, na 1 root. If e negative, no real root.',
        timestamp: DateTime.now().subtract(const Duration(hours: 1, minutes: 40)),
        replyTo: ChatMessage(
          id: '2',
          senderId: 'user_1',
          senderName: 'Chika',
          senderAvatar: '👩🏾',
          text: 'Abeg, who fit explain quadratic formula?',
          timestamp: DateTime.now().subtract(const Duration(hours: 1, minutes: 45)),
        ),
        reactions: [
          const MessageReaction(
            emoji: '🔥',
            userIds: ['user_1', 'user_3', 'user_4', 'user_5'],
            userNames: ['Chika', 'Amina', 'Emeka', 'Blessing'],
          ),
        ],
      ),
      ChatMessage(
        id: '4',
        senderId: 'user_3',
        senderName: 'Amina',
        senderAvatar: '👩🏽',
        text: 'Make I add: For JAMB, dem like ask question about nature of roots. So memorize am well!',
        timestamp: DateTime.now().subtract(const Duration(hours: 1, minutes: 35)),
        reactions: [
          const MessageReaction(
            emoji: '💯',
            userIds: ['user_1', 'user_2'],
            userNames: ['Chika', 'Tunde'],
          ),
        ],
      ),
      ChatMessage(
        id: '5',
        senderId: 'user_1',
        senderName: 'Chika',
        senderAvatar: '👩🏾',
        text: 'Thank you! E clear now 🙏',
        timestamp: DateTime.now().subtract(const Duration(hours: 1, minutes: 30)),
        replyTo: ChatMessage(
          id: '3',
          senderId: 'user_2',
          senderName: 'Tunde',
          senderAvatar: '👨🏿',
          text: 'The discriminant na b² - 4ac...',
          timestamp: DateTime.now().subtract(const Duration(hours: 1, minutes: 40)),
        ),
      ),
      ChatMessage(
        id: '6',
        senderId: 'user_4',
        senderName: 'Emeka',
        senderAvatar: '👨🏾',
        text: 'Anyone get past questions on indices? I need practice',
        timestamp: DateTime.now().subtract(const Duration(minutes: 45)),
      ),
      ChatMessage(
        id: '7',
        senderId: 'bot_1',
        senderName: 'AI Moderator',
        senderAvatar: '🤖',
        text: 'I can help with that! Would you like me to generate some practice questions on indices?',
        timestamp: DateTime.now().subtract(const Duration(minutes: 44)),
        isBot: true,
      ),
    ];
    
    // Simulate typing users
    _typingUsers = [
      TypingUser(
        userId: 'user_5',
        userName: 'Blessing',
        startedAt: DateTime.now(),
      ),
    ];
  }

  void _onScroll() {
    if (_scrollController.hasClients) {
      final showButton = _scrollController.offset > 200;
      if (showButton != _showScrollToBottom) {
        setState(() => _showScrollToBottom = showButton);
      }
    }
  }

  void _scrollToBottom() {
    if (_scrollController.hasClients) {
      _scrollController.animateTo(
        _scrollController.position.maxScrollExtent,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOut,
      );
    }
  }

  void _sendMessage() {
    final text = _messageController.text.trim();
    if (text.isEmpty) return;

    final socketService = ref.read(socketServiceProvider);
    
    // Check if connected
    if (!socketService.isConnected) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Not connected. Please check your internet connection.'),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }

    final tempId = DateTime.now().millisecondsSinceEpoch.toString();
    final newMessage = ChatMessage(
      id: tempId,
      senderId: 'current_user',
      senderName: 'You',
      senderAvatar: '👤',
      text: text,
      timestamp: DateTime.now(),
      isMe: true,
      replyTo: _replyingTo,
      status: MessageStatus.sending,
    );

    setState(() {
      _messages.add(newMessage);
      _replyingTo = null;
    });

    _messageController.clear();
    
    // Send via WebSocket
    try {
      socketService.sendMessage(
        groupId: widget.groupId,
        text: text,
      );
      
      // Update status to sent
      Future.delayed(const Duration(milliseconds: 300), () {
        if (mounted) {
          setState(() {
            final index = _messages.indexWhere((m) => m.id == tempId);
            if (index != -1) {
              _messages[index] = newMessage.copyWith(status: MessageStatus.sent);
            }
          });
        }
      });
    } catch (e) {
      // Update status to failed
      if (mounted) {
        setState(() {
          final index = _messages.indexWhere((m) => m.id == tempId);
          if (index != -1) {
            _messages[index] = newMessage.copyWith(status: MessageStatus.failed);
          }
        });
        
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to send message: $e'),
            backgroundColor: AppColors.error,
            action: SnackBarAction(
              label: 'Retry',
              onPressed: () {
                // Retry sending
                _messageController.text = text;
                _sendMessage();
              },
            ),
          ),
        );
      }
    }

    // Auto scroll to bottom
    Future.delayed(const Duration(milliseconds: 100), _scrollToBottom);
  }

  /// Send typing indicator
  void _onTyping() {
    final socketService = ref.read(socketServiceProvider);
    if (!socketService.isConnected) return;
    
    // Cancel previous timer
    _typingTimer?.cancel();
    
    // Send typing event
    socketService.sendTyping(widget.groupId);
    
    // Set timer to stop sending after 3 seconds
    _typingTimer = Timer(const Duration(seconds: 3), () {
      // Typing stopped
    });
  }

  void _handleReaction(ChatMessage message, String emoji) {
    setState(() {
      final index = _messages.indexWhere((m) => m.id == message.id);
      if (index == -1) return;

      final existingReactions = List<MessageReaction>.from(message.reactions);
      final reactionIndex = existingReactions.indexWhere((r) => r.emoji == emoji);

      if (reactionIndex != -1) {
        // Toggle reaction
        final reaction = existingReactions[reactionIndex];
        final userIds = List<String>.from(reaction.userIds);
        final userNames = List<String>.from(reaction.userNames);

        if (userIds.contains('current_user')) {
          userIds.remove('current_user');
          userNames.remove('You');
        } else {
          userIds.add('current_user');
          userNames.add('You');
        }

        if (userIds.isEmpty) {
          existingReactions.removeAt(reactionIndex);
        } else {
          existingReactions[reactionIndex] = MessageReaction(
            emoji: emoji,
            userIds: userIds,
            userNames: userNames,
          );
        }
      } else {
        // Add new reaction
        existingReactions.add(MessageReaction(
          emoji: emoji,
          userIds: ['current_user'],
          userNames: ['You'],
        ));
      }

      _messages[index] = message.copyWith(reactions: existingReactions);
    });
  }

  void _handleReply(ChatMessage message) {
    setState(() => _replyingTo = message);
    _messageFocusNode.requestFocus();
  }

  void _cancelReply() {
    setState(() => _replyingTo = null);
  }

  void _handleMessageLongPress(ChatMessage message) {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => _buildMessageActionsSheet(message),
    );
  }

  Widget _buildMessageActionsSheet(ChatMessage message) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Quick reactions
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: ['👍', '❤️', '😂', '🔥', '💯', '🤔'].map((emoji) {
                  return InkWell(
                    onTap: () {
                      Navigator.pop(context);
                      _handleReaction(message, emoji);
                    },
                    child: Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: AppColors.surfaceVariant,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(emoji, style: const TextStyle(fontSize: 24)),
                    ),
                  );
                }).toList(),
              ),
            ),
            const Divider(height: 20),
            
            // Actions
            _buildActionTile(
              icon: HugeIcons.strokeRoundedArrowTurnBackward,
              title: 'Reply',
              onTap: () {
                Navigator.pop(context);
                _handleReply(message);
              },
            ),
            if (!message.isMe)
              _buildActionTile(
                icon: HugeIcons.strokeRoundedUserStar01,
                title: 'View Profile',
                onTap: () {
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('View ${message.senderName}\'s profile')),
                  );
                },
              ),
            _buildActionTile(
              icon: HugeIcons.strokeRoundedCopy01,
              title: 'Copy Text',
              onTap: () {
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Message copied')),
                );
              },
            ),
            if (message.isMe)
              _buildActionTile(
                icon: HugeIcons.strokeRoundedDelete02,
                title: 'Delete Message',
                color: AppColors.error,
                onTap: () {
                  Navigator.pop(context);
                  setState(() => _messages.removeWhere((m) => m.id == message.id));
                },
              ),
            if (!message.isMe && !message.isBot)
              _buildActionTile(
                icon: HugeIcons.strokeRoundedAlert01,
                title: 'Report Message',
                color: AppColors.error,
                onTap: () {
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Message reported')),
                  );
                },
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildActionTile({
    required dynamic icon,
    required String title,
    required VoidCallback onTap,
    Color? color,
  }) {
    return ListTile(
      leading: HugeIcon(
        icon: icon,
        color: color ?? AppColors.textPrimary,
        size: 22,
      ),
      title: Text(
        title,
        style: TextStyle(
          color: color ?? AppColors.textPrimary,
          fontWeight: FontWeight.w500,
        ),
      ),
      onTap: onTap,
    );
  }

  @override
  Widget build(BuildContext context) {
    // Watch connection state
    final connectionState = ref.watch(socketConnectionProvider);
    final isConnected = connectionState.when(
      data: (state) => state == SocketConnectionState.connected,
      loading: () => false,
      error: (_, __) => false,
    );

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: ChatAppBar(
        groupId: widget.groupId,
        groupName: 'JAMB Mathematics',
        memberCount: 1340,
        activeCount: 45,
        isConnected: isConnected,
        onMembersPressed: () {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('View members - coming soon')),
          );
        },
        onSearchPressed: () {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Search messages - coming soon')),
          );
        },
      ),
      body: Column(
        children: [
          // Pinned message banner
          if (_messages.any((m) => m.isPinned))
            _buildPinnedMessageBanner(),
          
          // Messages list
          Expanded(
            child: Stack(
              children: [
                ListView.builder(
                  controller: _scrollController,
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 16),
                  itemCount: _messages.length + (_typingUsers.isNotEmpty ? 1 : 0),
                  itemBuilder: (context, index) {
                    if (index == _messages.length) {
                      return TypingIndicatorWidget(users: _typingUsers);
                    }
                    
                    final message = _messages[index];
                    final showDateHeader = index == 0 || 
                        !_isSameDay(_messages[index - 1].timestamp, message.timestamp);
                    
                    return Column(
                      children: [
                        if (showDateHeader)
                          _buildDateHeader(message.timestamp),
                        ChatMessageBubble(
                          message: message,
                          onReaction: (emoji) => _handleReaction(message, emoji),
                          onReply: () => _handleReply(message),
                          onLongPress: () => _handleMessageLongPress(message),
                        ),
                      ],
                    );
                  },
                ),
                
                // Scroll to bottom button
                if (_showScrollToBottom)
                  Positioned(
                    right: 16,
                    bottom: 16,
                    child: FloatingActionButton.small(
                      onPressed: _scrollToBottom,
                      backgroundColor: AppColors.primary,
                      child: const HugeIcon(
                        icon: HugeIcons.strokeRoundedArrowDown01,
                        color: AppColors.textOnPrimary,
                        size: 20,
                      ),
                    ),
                  ),
              ],
            ),
          ),
          
          // Connection status banner
          if (!isConnected)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 8),
              color: AppColors.warning.withOpacity(0.2),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const SizedBox(
                    width: 12,
                    height: 12,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      valueColor: AlwaysStoppedAnimation(AppColors.warning),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    connectionState.when(
                      data: (state) {
                        switch (state) {
                          case SocketConnectionState.reconnecting:
                            return 'Reconnecting...';
                          case SocketConnectionState.error:
                            return 'Connection error';
                          default:
                            return 'Connecting...';
                        }
                      },
                      loading: () => 'Connecting...',
                      error: (_, __) => 'Connection error',
                    ),
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppColors.warning,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          
          // Input bar
          ChatInputBar(
            controller: _messageController,
            focusNode: _messageFocusNode,
            replyingTo: _replyingTo,
            onSend: _sendMessage,
            onCancelReply: _cancelReply,
            onTyping: _onTyping,
            onAttachmentPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Attachments - coming soon')),
              );
            },
            onQuestionPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Share question - coming soon')),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildPinnedMessageBanner() {
    final pinnedMessage = _messages.firstWhere((m) => m.isPinned);
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: AppColors.primary.withOpacity(0.08),
        border: Border(
          bottom: BorderSide(
            color: AppColors.primary.withOpacity(0.2),
            width: 1,
          ),
        ),
      ),
      child: Row(
        children: [
          const HugeIcon(
            icon: HugeIcons.strokeRoundedPin,
            color: AppColors.primary,
            size: 18,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Pinned Message',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: AppColors.primary,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  pinnedMessage.text,
                  style: const TextStyle(
                    fontSize: 13,
                    color: AppColors.textPrimary,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          IconButton(
            icon: const HugeIcon(
              icon: HugeIcons.strokeRoundedCancel01,
              color: AppColors.textSecondary,
              size: 18,
            ),
            onPressed: () {
              setState(() {
                final index = _messages.indexWhere((m) => m.id == pinnedMessage.id);
                if (index != -1) {
                  _messages[index] = pinnedMessage.copyWith(isPinned: false);
                }
              });
            },
          ),
        ],
      ),
    );
  }

  Widget _buildDateHeader(DateTime date) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final yesterday = today.subtract(const Duration(days: 1));
    final messageDate = DateTime(date.year, date.month, date.day);

    String dateText;
    if (messageDate == today) {
      dateText = 'Today';
    } else if (messageDate == yesterday) {
      dateText = 'Yesterday';
    } else {
      dateText = '${date.day}/${date.month}/${date.year}';
    }

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 16),
      child: Center(
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
          decoration: BoxDecoration(
            color: AppColors.surfaceVariant,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Text(
            dateText,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: AppColors.textSecondary,
            ),
          ),
        ),
      ),
    );
  }

  bool _isSameDay(DateTime date1, DateTime date2) {
    return date1.year == date2.year &&
        date1.month == date2.month &&
        date1.day == date2.day;
  }
}
