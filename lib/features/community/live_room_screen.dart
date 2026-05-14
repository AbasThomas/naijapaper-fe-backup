import 'dart:async';
import 'package:flutter/material.dart';
import 'package:hugeicons/hugeicons.dart';
import '../../core/theme/app_colors.dart';
import 'models/live_room_models.dart';
import 'widgets/participant_avatar.dart';
import 'widgets/pomodoro_timer_widget.dart';
import 'widgets/room_chat_message.dart';

class LiveRoomScreen extends StatefulWidget {
  final String roomId;
  const LiveRoomScreen({super.key, required this.roomId});

  @override
  State<LiveRoomScreen> createState() => _LiveRoomScreenState();
}

class _LiveRoomScreenState extends State<LiveRoomScreen> with TickerProviderStateMixin {
  late LiveRoom _room;
  late AnimationController _pulseController;
  final TextEditingController _messageController = TextEditingController();
  final ScrollController _chatScrollController = ScrollController();
  
  bool _isMuted = true;
  bool _isSpeakerOn = true;
  bool _isHandRaised = false;
  bool _showChat = true;
  Timer? _timerTick;

  @override
  void initState() {
    super.initState();
    _initializeRoom();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    )..repeat();
    _startTimerTick();
  }

  @override
  void dispose() {
    _pulseController.dispose();
    _messageController.dispose();
    _chatScrollController.dispose();
    _timerTick?.cancel();
    super.dispose();
  }

  void _initializeRoom() {
    _room = LiveRoom(
      id: widget.roomId,
      title: 'JAMB Mathematics Marathon',
      description: 'Let\'s solve past questions together and prepare for JAMB!',
      hostId: 'host_1',
      hostName: 'Prof. Okafor',
      hostAvatar: '👨🏿‍🏫',
      scheduledTime: DateTime.now().subtract(const Duration(minutes: 30)),
      startedAt: DateTime.now().subtract(const Duration(minutes: 30)),
      status: RoomStatus.live,
      participantCount: 156,
      maxParticipants: 200,
      category: RoomCategory.study,
      tags: ['Mathematics', 'JAMB', 'Past Questions'],
      isRecording: true,
      timer: PomodoroTimer(
        totalSeconds: 25 * 60,
        remainingSeconds: 18 * 60 + 45,
        isRunning: true,
        isBreak: false,
        completedSessions: 2,
      ),
      participants: [
        RoomParticipant(
          userId: 'host_1',
          userName: 'Prof. Okafor',
          userAvatar: '👨🏿‍🏫',
          role: ParticipantRole.host,
          isSpeaking: true,
          joinedAt: DateTime.now().subtract(const Duration(minutes: 30)),
        ),
        RoomParticipant(
          userId: 'user_1',
          userName: 'Chika',
          userAvatar: '👩🏾',
          role: ParticipantRole.speaker,
          isSpeaking: false,
          joinedAt: DateTime.now().subtract(const Duration(minutes: 25)),
        ),
        RoomParticipant(
          userId: 'user_2',
          userName: 'Tunde',
          userAvatar: '👨🏿',
          role: ParticipantRole.speaker,
          isSpeaking: false,
          joinedAt: DateTime.now().subtract(const Duration(minutes: 20)),
        ),
        ...List.generate(
          8,
          (i) => RoomParticipant(
            userId: 'user_${i + 3}',
            userName: 'Student ${i + 1}',
            userAvatar: ['👨🏾', '👩🏽', '👨🏿', '👩🏾'][i % 4],
            role: ParticipantRole.listener,
            isHandRaised: i == 2,
            joinedAt: DateTime.now().subtract(Duration(minutes: 15 - i)),
          ),
        ),
      ],
    );
  }

  void _startTimerTick() {
    _timerTick = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_room.timer != null && _room.timer!.isRunning) {
        setState(() {
          final newRemaining = _room.timer!.remainingSeconds - 1;
          if (newRemaining <= 0) {
            // Timer completed
            _room = _room.copyWith(
              timer: _room.timer!.copyWith(
                isRunning: false,
                remainingSeconds: 0,
              ),
            );
            _showTimerCompleteDialog();
          } else {
            _room = _room.copyWith(
              timer: _room.timer!.copyWith(remainingSeconds: newRemaining),
            );
          }
        });
      }
    });
  }

  void _showTimerCompleteDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('⏰ Timer Complete!'),
        content: Text(
          _room.timer!.isBreak
              ? 'Break time is over. Ready to continue studying?'
              : 'Great work! Time for a 5-minute break.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: _buildAppBar(),
      body: Column(
        children: [
          // Live indicator banner
          _buildLiveBanner(),

          // Scrollable content area
          Expanded(
            child: SingleChildScrollView(
              child: Column(
                children: [
                  // Pomodoro Timer
                  if (_room.timer != null)
                    PomodoroTimerWidget(
                      timer: _room.timer!,
                      isHost: _isHost,
                      onStartPause: _toggleTimer,
                      onReset: _resetTimer,
                    ),

                  // Participants grid
                  _buildParticipantsSection(),

                  // Chat/Content area
                  SizedBox(
                    height: MediaQuery.of(context).size.height * 0.4,
                    child: _showChat ? _buildChatSection() : _buildContentSection(),
                  ),
                ],
              ),
            ),
          ),

          // Bottom controls
          _buildBottomControls(),
        ],
      ),
    );
  }

  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      elevation: 0,
      backgroundColor: AppColors.surface,
      title: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            _room.title,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 2),
          Row(
            children: [
              const HugeIcon(
                icon: HugeIcons.strokeRoundedUser,
                color: AppColors.textSecondary,
                size: 14,
              ),
              const SizedBox(width: 4),
              Text(
                '${_room.participantCount} listening',
                style: const TextStyle(
                  fontSize: 12,
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
        ],
      ),
      actions: [
        if (_room.isRecording)
          Container(
            margin: const EdgeInsets.only(right: 8),
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              color: AppColors.error.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                HugeIcon(
                  icon: HugeIcons.strokeRoundedRadio,
                  color: AppColors.error,
                  size: 14,
                ),
                SizedBox(width: 4),
                Text(
                  'REC',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                    color: AppColors.error,
                  ),
                ),
              ],
            ),
          ),
        PopupMenuButton<String>(
          icon: const HugeIcon(
            icon: HugeIcons.strokeRoundedMoreVertical,
            color: AppColors.textSecondary,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          onSelected: _handleMenuAction,
          itemBuilder: (context) => [
            const PopupMenuItem(
              value: 'participants',
              child: Row(
                children: [
                  HugeIcon(
                    icon: HugeIcons.strokeRoundedUserGroup,
                    color: AppColors.textPrimary,
                    size: 20,
                  ),
                  SizedBox(width: 12),
                  Text('View All Participants'),
                ],
              ),
            ),
            const PopupMenuItem(
              value: 'share',
              child: Row(
                children: [
                  HugeIcon(
                    icon: HugeIcons.strokeRoundedShare01,
                    color: AppColors.textPrimary,
                    size: 20,
                  ),
                  SizedBox(width: 12),
                  Text('Share Room'),
                ],
              ),
            ),
            const PopupMenuItem(
              value: 'report',
              child: Row(
                children: [
                  HugeIcon(
                    icon: HugeIcons.strokeRoundedAlert01,
                    color: AppColors.error,
                    size: 20,
                  ),
                  SizedBox(width: 12),
                  Text(
                    'Report Room',
                    style: TextStyle(color: AppColors.error),
                  ),
                ],
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildLiveBanner() {
    return AnimatedBuilder(
      animation: _pulseController,
      builder: (context, child) {
        return Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                AppColors.error.withOpacity(0.1 + _pulseController.value * 0.05),
                AppColors.error.withOpacity(0.05),
              ],
            ),
            border: Border(
              bottom: BorderSide(
                color: AppColors.error.withOpacity(0.3),
                width: 1,
              ),
            ),
          ),
          child: Row(
            children: [
              Container(
                width: 8,
                height: 8,
                decoration: const BoxDecoration(
                  color: AppColors.error,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 10),
              const Text(
                'LIVE NOW',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.bold,
                  color: AppColors.error,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  'Hosted by ${_room.hostName}',
                  style: const TextStyle(
                    fontSize: 13,
                    color: AppColors.textSecondary,
                  ),
                ),
              ),
              if (_isHost)
                TextButton.icon(
                  onPressed: _endRoom,
                  icon: const HugeIcon(
                    icon: HugeIcons.strokeRoundedStop,
                    color: AppColors.error,
                    size: 16,
                  ),
                  label: const Text(
                    'End',
                    style: TextStyle(color: AppColors.error),
                  ),
                  style: TextButton.styleFrom(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildParticipantsSection() {
    final speakers = _room.participants
        .where((p) => p.role == ParticipantRole.host || p.role == ParticipantRole.speaker)
        .toList();
    
    final listeners = _room.participants
        .where((p) => p.role == ParticipantRole.listener)
        .toList();

    return Container(
      padding: const EdgeInsets.symmetric(vertical: 16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        border: Border(
          bottom: BorderSide(
            color: AppColors.border,
            width: 1,
          ),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Speakers
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 16),
            child: Text(
              'Speaking',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: AppColors.textSecondary,
              ),
            ),
          ),
          const SizedBox(height: 12),
          SizedBox(
            height: 80,
            child: ListView.separated(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              scrollDirection: Axis.horizontal,
              itemCount: speakers.length,
              separatorBuilder: (_, __) => const SizedBox(width: 12),
              itemBuilder: (context, index) {
                return ParticipantAvatar(
                  participant: speakers[index],
                  size: 64,
                );
              },
            ),
          ),

          // Listeners preview
          if (listeners.isNotEmpty) ...[
            const SizedBox(height: 16),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                children: [
                  Text(
                    'Listeners (${listeners.length})',
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textSecondary,
                    ),
                  ),
                  const Spacer(),
                  TextButton(
                    onPressed: () => _showAllParticipants(),
                    child: const Text('View All'),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 8),
            SizedBox(
              height: 50,
              child: ListView.separated(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                scrollDirection: Axis.horizontal,
                itemCount: listeners.take(10).length,
                separatorBuilder: (_, __) => const SizedBox(width: 8),
                itemBuilder: (context, index) {
                  return ParticipantAvatar(
                    participant: listeners[index],
                    size: 40,
                    showName: false,
                  );
                },
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildChatSection() {
    // Sample chat messages
    final messages = [
      RoomMessage(
        id: '1',
        roomId: _room.id,
        senderId: 'system',
        senderName: 'System',
        senderAvatar: '🤖',
        text: 'Welcome to the study session! Please be respectful.',
        timestamp: DateTime.now().subtract(const Duration(minutes: 25)),
        type: MessageType.system,
      ),
      RoomMessage(
        id: '2',
        roomId: _room.id,
        senderId: 'user_1',
        senderName: 'Chika',
        senderAvatar: '👩🏾',
        text: 'Thanks for hosting this session!',
        timestamp: DateTime.now().subtract(const Duration(minutes: 20)),
      ),
      RoomMessage(
        id: '3',
        roomId: _room.id,
        senderId: 'user_2',
        senderName: 'Tunde',
        senderAvatar: '👨🏿',
        text: 'Can we focus on quadratic equations?',
        timestamp: DateTime.now().subtract(const Duration(minutes: 15)),
      ),
      RoomMessage(
        id: '4',
        roomId: _room.id,
        senderId: 'host_1',
        senderName: 'Prof. Okafor',
        senderAvatar: '👨🏿‍🏫',
        text: 'Sure! Let\'s start with past questions on quadratics.',
        timestamp: DateTime.now().subtract(const Duration(minutes: 14)),
      ),
    ];

    return Column(
      children: [
        // Chat header
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
            color: AppColors.surface,
            border: Border(
              bottom: BorderSide(
                color: AppColors.border,
                width: 1,
              ),
            ),
          ),
          child: Row(
            children: [
              const Text(
                'Chat',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary,
                ),
              ),
              const Spacer(),
              TextButton(
                onPressed: () => setState(() => _showChat = false),
                child: const Text('Show Content'),
              ),
            ],
          ),
        ),

        // Messages
        Expanded(
          child: ListView.builder(
            controller: _chatScrollController,
            padding: const EdgeInsets.all(16),
            itemCount: messages.length,
            itemBuilder: (context, index) {
              return RoomChatMessage(message: messages[index]);
            },
          ),
        ),

        // Message input
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: AppColors.surface,
            border: Border(
              top: BorderSide(
                color: AppColors.border,
                width: 1,
              ),
            ),
          ),
          child: SafeArea(
            top: false,
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _messageController,
                    decoration: InputDecoration(
                      hintText: 'Type a message...',
                      filled: true,
                      fillColor: AppColors.surfaceVariant,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(20),
                        borderSide: BorderSide.none,
                      ),
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 10,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                IconButton(
                  icon: const HugeIcon(
                    icon: HugeIcons.strokeRoundedSent,
                    color: AppColors.primary,
                  ),
                  onPressed: _sendMessage,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildContentSection() {
    return Column(
      children: [
        // Content header
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
            color: AppColors.surface,
            border: Border(
              bottom: BorderSide(
                color: AppColors.border,
                width: 1,
              ),
            ),
          ),
          child: Row(
            children: [
              const Text(
                'Shared Content',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary,
                ),
              ),
              const Spacer(),
              TextButton(
                onPressed: () => setState(() => _showChat = true),
                child: const Text('Show Chat'),
              ),
            ],
          ),
        ),

        // Content list
        Expanded(
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              _buildContentCard(
                icon: HugeIcons.strokeRoundedQuiz01,
                title: 'Past Question #1',
                subtitle: 'Solve for x: x² + 5x + 6 = 0',
                onTap: () {},
              ),
              _buildContentCard(
                icon: HugeIcons.strokeRoundedFile02,
                title: 'Study Notes',
                subtitle: 'Quadratic equations formulas',
                onTap: () {},
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildContentCard({
    required dynamic icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        leading: Container(
          width: 48,
          height: 48,
          decoration: BoxDecoration(
            color: AppColors.primary.withOpacity(0.1),
            borderRadius: BorderRadius.circular(12),
          ),
          child: HugeIcon(
            icon: icon,
            color: AppColors.primary,
            size: 24,
          ),
        ),
        title: Text(
          title,
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
        subtitle: Text(subtitle),
        trailing: const HugeIcon(
          icon: HugeIcons.strokeRoundedArrowRight01,
          color: AppColors.textSecondary,
        ),
        onTap: onTap,
      ),
    );
  }

  Widget _buildBottomControls() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            // Mute button
            _buildControlButton(
              icon: _isMuted
                  ? HugeIcons.strokeRoundedMicOff01
                  : HugeIcons.strokeRoundedMic01,
              label: _isMuted ? 'Unmute' : 'Mute',
              color: _isMuted ? AppColors.error : AppColors.success,
              onPressed: () => setState(() => _isMuted = !_isMuted),
            ),

            // Raise hand button
            _buildControlButton(
              icon: HugeIcons.strokeRoundedTouchInteraction02,
              label: _isHandRaised ? 'Lower' : 'Raise Hand',
              color: _isHandRaised ? AppColors.secondary : AppColors.textSecondary,
              onPressed: () => setState(() => _isHandRaised = !_isHandRaised),
            ),

            // Speaker button
            _buildControlButton(
              icon: _isSpeakerOn
                  ? HugeIcons.strokeRoundedVolumeHigh
                  : HugeIcons.strokeRoundedVolumeOff,
              label: 'Speaker',
              color: AppColors.textSecondary,
              onPressed: () => setState(() => _isSpeakerOn = !_isSpeakerOn),
            ),

            // Leave button
            _buildControlButton(
              icon: HugeIcons.strokeRoundedLogout01,
              label: 'Leave',
              color: AppColors.error,
              onPressed: _leaveRoom,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildControlButton({
    required dynamic icon,
    required String label,
    required Color color,
    required VoidCallback onPressed,
  }) {
    return InkWell(
      onTap: onPressed,
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.all(8),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 56,
              height: 56,
              decoration: BoxDecoration(
                color: color.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Center(
                child: HugeIcon(
                  icon: icon,
                  color: color,
                  size: 28,
                ),
              ),
            ),
            const SizedBox(height: 6),
            Text(
              label,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: color,
              ),
            ),
          ],
        ),
      ),
    );
  }

  bool get _isHost => _room.hostId == 'current_user';

  void _toggleTimer() {
    if (_room.timer != null) {
      setState(() {
        _room = _room.copyWith(
          timer: _room.timer!.copyWith(isRunning: !_room.timer!.isRunning),
        );
      });
    }
  }

  void _resetTimer() {
    if (_room.timer != null) {
      setState(() {
        _room = _room.copyWith(
          timer: _room.timer!.copyWith(
            remainingSeconds: _room.timer!.totalSeconds,
            isRunning: false,
          ),
        );
      });
    }
  }

  void _sendMessage() {
    final text = _messageController.text.trim();
    if (text.isEmpty) return;
    
    _messageController.clear();
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Message sent')),
    );
  }

  void _showAllParticipants() {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.surface,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => DraggableScrollableSheet(
        initialChildSize: 0.7,
        minChildSize: 0.5,
        maxChildSize: 0.95,
        expand: false,
        builder: (context, scrollController) => SafeArea(
          child: Column(
            children: [
              // Header
              Padding(
                padding: const EdgeInsets.all(20),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Participants',
                            style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                              color: AppColors.textPrimary,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '${_room.participantCount} in room',
                            style: const TextStyle(
                              fontSize: 14,
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      icon: const HugeIcon(
                        icon: HugeIcons.strokeRoundedCancel01,
                        color: AppColors.textSecondary,
                      ),
                      onPressed: () => Navigator.pop(context),
                    ),
                  ],
                ),
              ),
              const Divider(height: 1),
              
              // Participants list
              Expanded(
                child: ListView(
                  controller: scrollController,
                  padding: const EdgeInsets.all(16),
                  children: [
                    // Host section
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 8),
                      child: Text(
                        'HOST',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          color: AppColors.textSecondary,
                          letterSpacing: 0.5,
                        ),
                      ),
                    ),
                    ..._room.participants
                        .where((p) => p.role == ParticipantRole.host)
                        .map((p) => _buildParticipantListItem(p)),
                    
                    // Speakers section
                    if (_room.participants.any((p) => p.role == ParticipantRole.speaker)) ...[
                      const SizedBox(height: 16),
                      const Padding(
                        padding: EdgeInsets.symmetric(vertical: 8),
                        child: Text(
                          'SPEAKERS',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            color: AppColors.textSecondary,
                            letterSpacing: 0.5,
                          ),
                        ),
                      ),
                      ..._room.participants
                          .where((p) => p.role == ParticipantRole.speaker)
                          .map((p) => _buildParticipantListItem(p)),
                    ],
                    
                    // Listeners section
                    if (_room.participants.any((p) => p.role == ParticipantRole.listener)) ...[
                      const SizedBox(height: 16),
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 8),
                        child: Text(
                          'LISTENERS (${_room.participants.where((p) => p.role == ParticipantRole.listener).length})',
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            color: AppColors.textSecondary,
                            letterSpacing: 0.5,
                          ),
                        ),
                      ),
                      ..._room.participants
                          .where((p) => p.role == ParticipantRole.listener)
                          .map((p) => _buildParticipantListItem(p)),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildParticipantListItem(RoomParticipant participant) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: participant.isSpeaking
            ? AppColors.primary.withOpacity(0.05)
            : Colors.transparent,
        borderRadius: BorderRadius.circular(12),
        border: participant.isSpeaking
            ? Border.all(color: AppColors.primary.withOpacity(0.2))
            : null,
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
        leading: Stack(
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: AppColors.primaryLight.withOpacity(0.2),
                shape: BoxShape.circle,
              ),
              child: Center(
                child: Text(
                  participant.userAvatar,
                  style: const TextStyle(fontSize: 24),
                ),
              ),
            ),
            if (participant.isSpeaking)
              Positioned(
                right: 0,
                bottom: 0,
                child: Container(
                  padding: const EdgeInsets.all(4),
                  decoration: const BoxDecoration(
                    color: AppColors.primary,
                    shape: BoxShape.circle,
                  ),
                  child: const HugeIcon(
                    icon: HugeIcons.strokeRoundedMic01,
                    color: Colors.white,
                    size: 12,
                  ),
                ),
              ),
            if (participant.isHandRaised)
              Positioned(
                right: 0,
                bottom: 0,
                child: Container(
                  padding: const EdgeInsets.all(4),
                  decoration: const BoxDecoration(
                    color: AppColors.secondary,
                    shape: BoxShape.circle,
                  ),
                  child: const Text(
                    '✋',
                    style: TextStyle(fontSize: 12),
                  ),
                ),
              ),
          ],
        ),
        title: Row(
          children: [
            Expanded(
              child: Text(
                participant.userName,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary,
                ),
              ),
            ),
            if (participant.role == ParticipantRole.host)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: AppColors.secondary.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    HugeIcon(
                      icon: HugeIcons.strokeRoundedCrown,
                      color: AppColors.secondary,
                      size: 12,
                    ),
                    SizedBox(width: 4),
                    Text(
                      'Host',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                        color: AppColors.secondary,
                      ),
                    ),
                  ],
                ),
              ),
            if (participant.role == ParticipantRole.speaker)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: AppColors.primary.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: const Text(
                  'Speaker',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                    color: AppColors.primary,
                  ),
                ),
              ),
          ],
        ),
        subtitle: Text(
          participant.isSpeaking
              ? 'Speaking now'
              : participant.isHandRaised
                  ? 'Hand raised'
                  : 'Listening',
          style: TextStyle(
            fontSize: 13,
            color: participant.isSpeaking
                ? AppColors.primary
                : AppColors.textSecondary,
            fontWeight: participant.isSpeaking ? FontWeight.w600 : FontWeight.normal,
          ),
        ),
        trailing: _isHost && participant.userId != 'current_user'
            ? PopupMenuButton<String>(
                icon: const HugeIcon(
                  icon: HugeIcons.strokeRoundedMoreVertical,
                  color: AppColors.textSecondary,
                  size: 20,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                onSelected: (action) => _handleParticipantAction(action, participant),
                itemBuilder: (context) => [
                  if (participant.role == ParticipantRole.listener)
                    const PopupMenuItem(
                      value: 'make_speaker',
                      child: Row(
                        children: [
                          HugeIcon(
                            icon: HugeIcons.strokeRoundedMic01,
                            color: AppColors.primary,
                            size: 18,
                          ),
                          SizedBox(width: 12),
                          Text('Make Speaker'),
                        ],
                      ),
                    ),
                  if (participant.role == ParticipantRole.speaker)
                    const PopupMenuItem(
                      value: 'remove_speaker',
                      child: Row(
                        children: [
                          HugeIcon(
                            icon: HugeIcons.strokeRoundedMicOff01,
                            color: AppColors.textPrimary,
                            size: 18,
                          ),
                          SizedBox(width: 12),
                          Text('Remove as Speaker'),
                        ],
                      ),
                    ),
                  const PopupMenuItem(
                    value: 'view_profile',
                    child: Row(
                      children: [
                        HugeIcon(
                          icon: HugeIcons.strokeRoundedUser,
                          color: AppColors.textPrimary,
                          size: 18,
                        ),
                        SizedBox(width: 12),
                        Text('View Profile'),
                      ],
                    ),
                  ),
                  const PopupMenuItem(
                    value: 'remove',
                    child: Row(
                      children: [
                        HugeIcon(
                          icon: HugeIcons.strokeRoundedUserRemove01,
                          color: AppColors.error,
                          size: 18,
                        ),
                        SizedBox(width: 12),
                        Text(
                          'Remove from Room',
                          style: TextStyle(color: AppColors.error),
                        ),
                      ],
                    ),
                  ),
                ],
              )
            : null,
      ),
    );
  }

  void _handleParticipantAction(String action, RoomParticipant participant) {
    Navigator.pop(context); // Close participants sheet
    
    switch (action) {
      case 'make_speaker':
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('${participant.userName} is now a speaker')),
        );
        break;
      case 'remove_speaker':
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('${participant.userName} removed as speaker')),
        );
        break;
      case 'view_profile':
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Viewing ${participant.userName}\'s profile')),
        );
        break;
      case 'remove':
        showDialog(
          context: context,
          builder: (context) => AlertDialog(
            title: const Text('Remove Participant?'),
            content: Text('Are you sure you want to remove ${participant.userName} from this room?'),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Cancel'),
              ),
              FilledButton(
                onPressed: () {
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('${participant.userName} removed from room')),
                  );
                },
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.error,
                ),
                child: const Text('Remove'),
              ),
            ],
          ),
        );
        break;
    }
  }

  void _handleMenuAction(String action) {
    switch (action) {
      case 'participants':
        _showAllParticipants();
        break;
      case 'share':
        _shareRoom();
        break;
      case 'report':
        _reportRoom();
        break;
    }
  }

  void _shareRoom() {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Expanded(
                    child: Text(
                      'Share Room',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ),
                  IconButton(
                    icon: const HugeIcon(
                      icon: HugeIcons.strokeRoundedCancel01,
                      color: AppColors.textSecondary,
                    ),
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                _room.title,
                style: const TextStyle(
                  fontSize: 14,
                  color: AppColors.textSecondary,
                ),
              ),
              const SizedBox(height: 24),
              
              // Share options
              _buildShareOption(
                icon: HugeIcons.strokeRoundedCopy01,
                title: 'Copy Link',
                subtitle: 'Share room link with others',
                onTap: () {
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Room link copied to clipboard')),
                  );
                },
              ),
              _buildShareOption(
                icon: HugeIcons.strokeRoundedWhatsapp,
                title: 'Share via WhatsApp',
                subtitle: 'Invite friends on WhatsApp',
                onTap: () {
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Opening WhatsApp...')),
                  );
                },
              ),
              _buildShareOption(
                icon: HugeIcons.strokeRoundedShare01,
                title: 'More Options',
                subtitle: 'Share via other apps',
                onTap: () {
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Opening share menu...')),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildShareOption({
    required dynamic icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 12),
          child: Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: AppColors.primary.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: HugeIcon(
                  icon: icon,
                  color: AppColors.primary,
                  size: 24,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      style: const TextStyle(
                        fontSize: 13,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              const HugeIcon(
                icon: HugeIcons.strokeRoundedArrowRight01,
                color: AppColors.textSecondary,
                size: 20,
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _reportRoom() {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Expanded(
                    child: Text(
                      'Report Room',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ),
                  IconButton(
                    icon: const HugeIcon(
                      icon: HugeIcons.strokeRoundedCancel01,
                      color: AppColors.textSecondary,
                    ),
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              const Text(
                'Why are you reporting this room?',
                style: TextStyle(
                  fontSize: 14,
                  color: AppColors.textSecondary,
                ),
              ),
              const SizedBox(height: 24),
              
              // Report reasons
              _buildReportOption(
                icon: HugeIcons.strokeRoundedSpam,
                title: 'Spam or Misleading',
                onTap: () => _submitReport('spam'),
              ),
              _buildReportOption(
                icon: HugeIcons.strokeRoundedUserBlock01,
                title: 'Harassment or Hate Speech',
                onTap: () => _submitReport('harassment'),
              ),
              _buildReportOption(
                icon: HugeIcons.strokeRoundedAlert01,
                title: 'Inappropriate Content',
                onTap: () => _submitReport('inappropriate'),
              ),
              _buildReportOption(
                icon: HugeIcons.strokeRoundedInformationCircle,
                title: 'False Information',
                onTap: () => _submitReport('false_info'),
              ),
              _buildReportOption(
                icon: HugeIcons.strokeRoundedMoreHorizontal,
                title: 'Other',
                onTap: () => _submitReport('other'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildReportOption({
    required dynamic icon,
    required String title,
    required VoidCallback onTap,
  }) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 12),
          child: Row(
            children: [
              HugeIcon(
                icon: icon,
                color: AppColors.error,
                size: 24,
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
              const HugeIcon(
                icon: HugeIcons.strokeRoundedArrowRight01,
                color: AppColors.textSecondary,
                size: 20,
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _submitReport(String reason) {
    Navigator.pop(context);
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Report Submitted'),
        content: const Text(
          'Thank you for your report. Our team will review this room and take appropriate action.',
        ),
        actions: [
          FilledButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  void _endRoom() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('End Room?'),
        content: const Text('Are you sure you want to end this live session?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () {
              Navigator.pop(context);
              Navigator.pop(context);
            },
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.error,
            ),
            child: const Text('End Room'),
          ),
        ],
      ),
    );
  }

  void _leaveRoom() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Leave Room?'),
        content: const Text('Are you sure you want to leave this session?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () {
              Navigator.pop(context);
              Navigator.pop(context);
            },
            child: const Text('Leave'),
          ),
        ],
      ),
    );
  }
}
