# 🚀 Quick Reference - Community Features

## Navigation Paths

### From Community Hub
```dart
// Study Groups
context.go('/community/groups/${groupId}')

// Forum
context.go('/community/forum')
context.go('/community/forum/${questionId}')
context.go('/community/forum/new')

// Live Rooms
context.go('/community/live/${roomId}')
```

---

## File Locations

### Main Screens
```
lib/features/community/
├── community_hub_screen.dart      # Main hub with tabs
├── study_group_screen.dart        # Chat interface
├── forum_screen.dart              # Forum Q&A
└── live_room_screen.dart          # Live audio rooms
```

### Models
```
lib/features/community/models/
├── chat_message.dart              # Chat models
├── forum_models.dart              # Forum models
└── live_room_models.dart          # Live room models
```

### Widgets
```
lib/features/community/widgets/
├── chat_app_bar.dart              # Chat app bar
├── chat_message_bubble.dart       # Message UI
├── chat_input_bar.dart            # Input bar
├── typing_indicator.dart          # Typing animation
├── forum_question_card.dart       # Question card
├── ask_question_sheet.dart        # Ask question modal
├── participant_avatar.dart        # Participant UI
├── pomodoro_timer_widget.dart     # Timer widget
└── room_chat_message.dart         # Room chat message
```

---

## Key Models

### ChatMessage
```dart
ChatMessage(
  id: String,
  senderId: String,
  senderName: String,
  senderAvatar: String,
  text: String,
  timestamp: DateTime,
  isMe: bool,
  isBot: bool,
  isPinned: bool,
  type: MessageType,
  status: MessageStatus,
  replyTo: ChatMessage?,
  reactions: List<MessageReaction>,
)
```

### ForumQuestion
```dart
ForumQuestion(
  id: String,
  title: String,
  body: String,
  authorId: String,
  authorName: String,
  authorAvatar: String,
  createdAt: DateTime,
  tags: List<String>,
  votes: int,
  views: int,
  answerCount: int,
  isAiVerified: bool,
  hasAcceptedAnswer: bool,
  isPinned: bool,
  isBookmarked: bool,
)
```

### LiveRoom
```dart
LiveRoom(
  id: String,
  title: String,
  description: String,
  hostId: String,
  hostName: String,
  hostAvatar: String,
  scheduledTime: DateTime,
  startedAt: DateTime?,
  status: RoomStatus,
  participantCount: int,
  maxParticipants: int,
  category: RoomCategory,
  tags: List<String>,
  isRecording: bool,
  timer: PomodoroTimer?,
  participants: List<RoomParticipant>,
)
```

---

## Enums

### MessageType
```dart
enum MessageType {
  text,
  announcement,
  system,
}
```

### MessageStatus
```dart
enum MessageStatus {
  sending,
  sent,
  read,
  failed,
}
```

### RoomStatus
```dart
enum RoomStatus {
  scheduled,
  live,
  ended,
}
```

### ParticipantRole
```dart
enum ParticipantRole {
  host,
  speaker,
  listener,
}
```

---

## Common Actions

### Send Message
```dart
final message = ChatMessage(
  id: DateTime.now().millisecondsSinceEpoch.toString(),
  senderId: 'current_user',
  senderName: 'You',
  senderAvatar: '👤',
  text: messageText,
  timestamp: DateTime.now(),
  isMe: true,
  status: MessageStatus.sending,
);

setState(() {
  _messages.add(message);
});
```

### Add Reaction
```dart
void _handleReaction(ChatMessage message, String emoji) {
  final existingReactions = List<MessageReaction>.from(message.reactions);
  // Toggle logic here
  setState(() {
    _messages[index] = message.copyWith(reactions: existingReactions);
  });
}
```

### Filter Forum Questions
```dart
List<ForumQuestion> get _filteredQuestions {
  var filtered = List<ForumQuestion>.from(_questions);
  
  // Apply filter
  if (_currentFilter == ForumFilter.unanswered) {
    filtered = filtered.where((q) => q.answerCount == 0).toList();
  }
  
  // Apply sort
  if (_currentSort == ForumSort.newest) {
    filtered.sort((a, b) => b.createdAt.compareTo(a.createdAt));
  }
  
  return filtered;
}
```

### Toggle Timer
```dart
void _toggleTimer() {
  if (_room.timer != null) {
    setState(() {
      _room = _room.copyWith(
        timer: _room.timer!.copyWith(
          isRunning: !_room.timer!.isRunning
        ),
      );
    });
  }
}
```

---

## Styling

### Category Colors
```dart
Color examColor(String category) {
  switch (category) {
    case 'JAMB': return Color(0xFF2196F3);
    case 'WAEC': return Color(0xFF4CAF50);
    case 'NECO': return Color(0xFFFF9800);
    default: return Color(0xFF9C27B0);
  }
}
```

### Card Shadow
```dart
BoxShadow(
  color: Colors.black.withOpacity(0.06),
  blurRadius: 12,
  offset: const Offset(0, 4),
)
```

### Gradient Background
```dart
gradient: LinearGradient(
  colors: [
    AppColors.primary.withOpacity(0.1),
    AppColors.primaryLight.withOpacity(0.05),
  ],
)
```

---

## Animations

### Pulsing Indicator
```dart
AnimationController _pulseController = AnimationController(
  vsync: this,
  duration: const Duration(milliseconds: 1500),
)..repeat();

// In build:
AnimatedBuilder(
  animation: _pulseController,
  builder: (context, child) {
    return Opacity(
      opacity: 0.8 + _pulseController.value * 0.2,
      child: child,
    );
  },
)
```

### Typing Indicator
```dart
class TypingIndicatorWidget extends StatefulWidget {
  final List<TypingUser> users;
  // Animation logic in state
}
```

---

## Sample Data

### Create Sample Messages
```dart
final messages = [
  ChatMessage(
    id: '1',
    senderId: 'bot_1',
    senderName: 'AI Moderator',
    senderAvatar: '🤖',
    text: 'Welcome to the group!',
    timestamp: DateTime.now(),
    isBot: true,
    type: MessageType.announcement,
    isPinned: true,
  ),
  // More messages...
];
```

### Create Sample Questions
```dart
final questions = [
  ForumQuestion(
    id: 'q_1',
    title: 'How do I solve quadratic equations?',
    body: 'I need help with the formula...',
    authorId: 'user_1',
    authorName: 'Chika',
    authorAvatar: '👩🏾',
    createdAt: DateTime.now(),
    tags: ['Mathematics', 'JAMB'],
    votes: 124,
    views: 1520,
    answerCount: 18,
    isAiVerified: true,
    hasAcceptedAnswer: true,
  ),
  // More questions...
];
```

---

## Utility Functions

### Format Number
```dart
String _formatNumber(int number) {
  if (number >= 1000) {
    return '${(number / 1000).toStringAsFixed(1)}k';
  }
  return number.toString();
}
```

### Check Same Day
```dart
bool _isSameDay(DateTime date1, DateTime date2) {
  return date1.year == date2.year &&
      date1.month == date2.month &&
      date1.day == date2.day;
}
```

### Format Time Ago
```dart
String _formatTimeAgo(DateTime timestamp) {
  final now = DateTime.now();
  final difference = now.difference(timestamp);
  
  if (difference.inMinutes < 60) {
    return '${difference.inMinutes}m ago';
  } else if (difference.inHours < 24) {
    return '${difference.inHours}h ago';
  } else {
    return '${difference.inDays}d ago';
  }
}
```

---

## Bottom Sheets

### Message Actions
```dart
showModalBottomSheet(
  context: context,
  backgroundColor: AppColors.surface,
  shape: const RoundedRectangleBorder(
    borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
  ),
  builder: (context) => _buildMessageActionsSheet(message),
);
```

### Ask Question
```dart
showModalBottomSheet(
  context: context,
  isScrollControlled: true,
  backgroundColor: Colors.transparent,
  builder: (context) => const AskQuestionSheet(),
);
```

---

## Dialogs

### Confirmation Dialog
```dart
showDialog(
  context: context,
  builder: (context) => AlertDialog(
    title: const Text('Leave Room?'),
    content: const Text('Are you sure?'),
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: const Text('Cancel'),
      ),
      FilledButton(
        onPressed: () {
          Navigator.pop(context);
          // Leave action
        },
        child: const Text('Leave'),
      ),
    ],
  ),
);
```

---

## Snackbars

### Show Feedback
```dart
ScaffoldMessenger.of(context).showSnackBar(
  const SnackBar(
    content: Text('Message sent'),
    duration: Duration(seconds: 2),
  ),
);
```

---

## Testing

### Check Compilation
```bash
flutter analyze lib/features/community/
```

### Run App
```bash
flutter run
```

### Hot Reload
```bash
r  # Hot reload
R  # Hot restart
```

---

## Common Issues & Solutions

### Issue: Icon not found
**Solution**: Check HugeIcons documentation for correct icon name
```dart
// Wrong
HugeIcons.strokeRoundedQuestionMark

// Correct
HugeIcons.strokeRoundedHelpCircle
```

### Issue: State not updating
**Solution**: Ensure setState is called
```dart
setState(() {
  _messages.add(newMessage);
});
```

### Issue: Navigation not working
**Solution**: Check GoRouter configuration
```dart
context.go('/community/groups/${groupId}')
```

---

## Performance Tips

1. **Use const constructors** where possible
2. **Implement ListView.builder** for long lists
3. **Cache images** with CachedNetworkImage
4. **Debounce search** input
5. **Lazy load** data
6. **Dispose controllers** in dispose()

---

## Accessibility

1. **Semantic labels** for icons
2. **Contrast ratios** meet WCAG standards
3. **Touch targets** minimum 48x48
4. **Screen reader** support
5. **Keyboard navigation** support

---

## Next Steps

1. **Backend Integration**: Connect to API
2. **Real-time Updates**: WebSocket/Firebase
3. **File Uploads**: Image/document sharing
4. **Push Notifications**: FCM integration
5. **Analytics**: Track user engagement

---

*Quick Reference Guide*
*Last Updated: May 7, 2026*
