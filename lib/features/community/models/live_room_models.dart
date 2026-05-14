/// Enhanced live room models for audio rooms and study sessions

class LiveRoom {
  final String id;
  final String title;
  final String description;
  final String hostId;
  final String hostName;
  final String hostAvatar;
  final DateTime scheduledTime;
  final DateTime? startedAt;
  final DateTime? endedAt;
  final RoomStatus status;
  final int participantCount;
  final int maxParticipants;
  final List<RoomParticipant> participants;
  final RoomCategory category;
  final List<String> tags;
  final bool isRecording;
  final PomodoroTimer? timer;

  const LiveRoom({
    required this.id,
    required this.title,
    required this.description,
    required this.hostId,
    required this.hostName,
    required this.hostAvatar,
    required this.scheduledTime,
    this.startedAt,
    this.endedAt,
    this.status = RoomStatus.scheduled,
    this.participantCount = 0,
    this.maxParticipants = 50,
    this.participants = const [],
    this.category = RoomCategory.study,
    this.tags = const [],
    this.isRecording = false,
    this.timer,
  });

  bool get isLive => status == RoomStatus.live;
  bool get isScheduled => status == RoomStatus.scheduled;
  bool get isEnded => status == RoomStatus.ended;

  LiveRoom copyWith({
    String? id,
    String? title,
    String? description,
    String? hostId,
    String? hostName,
    String? hostAvatar,
    DateTime? scheduledTime,
    DateTime? startedAt,
    DateTime? endedAt,
    RoomStatus? status,
    int? participantCount,
    int? maxParticipants,
    List<RoomParticipant>? participants,
    RoomCategory? category,
    List<String>? tags,
    bool? isRecording,
    PomodoroTimer? timer,
  }) {
    return LiveRoom(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      hostId: hostId ?? this.hostId,
      hostName: hostName ?? this.hostName,
      hostAvatar: hostAvatar ?? this.hostAvatar,
      scheduledTime: scheduledTime ?? this.scheduledTime,
      startedAt: startedAt ?? this.startedAt,
      endedAt: endedAt ?? this.endedAt,
      status: status ?? this.status,
      participantCount: participantCount ?? this.participantCount,
      maxParticipants: maxParticipants ?? this.maxParticipants,
      participants: participants ?? this.participants,
      category: category ?? this.category,
      tags: tags ?? this.tags,
      isRecording: isRecording ?? this.isRecording,
      timer: timer ?? this.timer,
    );
  }
}

class RoomParticipant {
  final String userId;
  final String userName;
  final String userAvatar;
  final ParticipantRole role;
  final bool isMuted;
  final bool isSpeaking;
  final bool isHandRaised;
  final DateTime joinedAt;

  const RoomParticipant({
    required this.userId,
    required this.userName,
    required this.userAvatar,
    this.role = ParticipantRole.listener,
    this.isMuted = false,
    this.isSpeaking = false,
    this.isHandRaised = false,
    required this.joinedAt,
  });

  RoomParticipant copyWith({
    String? userId,
    String? userName,
    String? userAvatar,
    ParticipantRole? role,
    bool? isMuted,
    bool? isSpeaking,
    bool? isHandRaised,
    DateTime? joinedAt,
  }) {
    return RoomParticipant(
      userId: userId ?? this.userId,
      userName: userName ?? this.userName,
      userAvatar: userAvatar ?? this.userAvatar,
      role: role ?? this.role,
      isMuted: isMuted ?? this.isMuted,
      isSpeaking: isSpeaking ?? this.isSpeaking,
      isHandRaised: isHandRaised ?? this.isHandRaised,
      joinedAt: joinedAt ?? this.joinedAt,
    );
  }
}

class PomodoroTimer {
  final int totalSeconds;
  final int remainingSeconds;
  final bool isRunning;
  final bool isBreak;
  final int completedSessions;

  const PomodoroTimer({
    required this.totalSeconds,
    required this.remainingSeconds,
    this.isRunning = false,
    this.isBreak = false,
    this.completedSessions = 0,
  });

  String get formattedTime {
    final minutes = (remainingSeconds ~/ 60).toString().padLeft(2, '0');
    final seconds = (remainingSeconds % 60).toString().padLeft(2, '0');
    return '$minutes:$seconds';
  }

  double get progress => remainingSeconds / totalSeconds;

  PomodoroTimer copyWith({
    int? totalSeconds,
    int? remainingSeconds,
    bool? isRunning,
    bool? isBreak,
    int? completedSessions,
  }) {
    return PomodoroTimer(
      totalSeconds: totalSeconds ?? this.totalSeconds,
      remainingSeconds: remainingSeconds ?? this.remainingSeconds,
      isRunning: isRunning ?? this.isRunning,
      isBreak: isBreak ?? this.isBreak,
      completedSessions: completedSessions ?? this.completedSessions,
    );
  }
}

class RoomMessage {
  final String id;
  final String roomId;
  final String senderId;
  final String senderName;
  final String senderAvatar;
  final String text;
  final DateTime timestamp;
  final MessageType type;

  const RoomMessage({
    required this.id,
    required this.roomId,
    required this.senderId,
    required this.senderName,
    required this.senderAvatar,
    required this.text,
    required this.timestamp,
    this.type = MessageType.text,
  });
}

enum RoomStatus {
  scheduled,
  live,
  ended,
  cancelled,
}

enum RoomCategory {
  study,
  qAndA,
  revision,
  motivation,
  discussion,
}

enum ParticipantRole {
  host,
  coHost,
  speaker,
  listener,
}

enum MessageType {
  text,
  system,
  question,
  poll,
}
