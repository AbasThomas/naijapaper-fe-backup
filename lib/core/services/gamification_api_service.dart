import 'package:dio/dio.dart';
import '../network/dio_client.dart';

/// API service for gamification features (achievements, challenges)
/// Note: Leaderboard is in leaderboard_api_service.dart
class GamificationApiService {
  final DioClient _dioClient;

  GamificationApiService(this._dioClient);

  /// Get all 24 achievements with earned/locked status
  /// 
  /// Returns achievements with:
  /// - id, name, description, icon
  /// - category (XP, LEVEL, QUESTIONS, MOCKS, STREAK, SOCIAL)
  /// - requirement (e.g., "Reach Level 10")
  /// - earned: boolean
  /// - earnedAt: timestamp if earned
  Future<List<Achievement>> getAchievements() async {
    try {
      final response = await _dioClient.get('/achievements');
      
      if (response.data is List) {
        return (response.data as List)
            .map((json) => Achievement.fromJson(json))
            .toList();
      }
      
      return [];
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  /// Get progress towards locked achievements
  /// 
  /// Returns:
  /// - XP and level info
  /// - Question/mock/streak counts
  /// - Next milestones for each category
  Future<AchievementProgress> getProgress() async {
    try {
      final response = await _dioClient.get('/achievements/progress');
      return AchievementProgress.fromJson(response.data);
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  /// Get currently active weekly challenges
  Future<List<Challenge>> getActiveChallenges() async {
    try {
      final response = await _dioClient.get('/challenges/active');
      
      if (response.data is List) {
        return (response.data as List)
            .map((json) => Challenge.fromJson(json))
            .toList();
      }
      
      return [];
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  /// Join a challenge
  Future<void> joinChallenge(String challengeId) async {
    try {
      await _dioClient.post('/challenges/$challengeId/join');
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  /// Get top participants in a challenge
  Future<List<ChallengeParticipant>> getChallengeLeaderboard(
    String challengeId, {
    int limit = 10,
  }) async {
    try {
      final response = await _dioClient.get(
        '/challenges/$challengeId/leaderboard',
        queryParameters: {'limit': limit},
      );
      
      if (response.data is List) {
        return (response.data as List)
            .map((json) => ChallengeParticipant.fromJson(json))
            .toList();
      }
      
      return [];
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  Exception _handleError(DioException e) {
    if (e.response?.statusCode == 404) {
      return Exception('Resource not found');
    }
    return Exception(e.message ?? 'Gamification service error');
  }
}

/// Achievement model
class Achievement {
  final String id;
  final String name;
  final String description;
  final String icon;
  final String category;
  final String requirement;
  final bool earned;
  final DateTime? earnedAt;

  Achievement({
    required this.id,
    required this.name,
    required this.description,
    required this.icon,
    required this.category,
    required this.requirement,
    required this.earned,
    this.earnedAt,
  });

  factory Achievement.fromJson(Map<String, dynamic> json) {
    return Achievement(
      id: json['id'] as String,
      name: json['name'] as String,
      description: json['description'] as String,
      icon: json['icon'] as String,
      category: json['category'] as String,
      requirement: json['requirement'] as String,
      earned: json['earned'] as bool,
      earnedAt: json['earnedAt'] != null
          ? DateTime.parse(json['earnedAt'] as String)
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'icon': icon,
      'category': category,
      'requirement': requirement,
      'earned': earned,
      if (earnedAt != null) 'earnedAt': earnedAt!.toIso8601String(),
    };
  }
}

/// Achievement progress model
class AchievementProgress {
  final int currentXp;
  final int currentLevel;
  final int xpToNextLevel;
  final int questionsAnswered;
  final int mocksCompleted;
  final int currentStreak;
  final int longestStreak;
  final Map<String, int> nextMilestones;

  AchievementProgress({
    required this.currentXp,
    required this.currentLevel,
    required this.xpToNextLevel,
    required this.questionsAnswered,
    required this.mocksCompleted,
    required this.currentStreak,
    required this.longestStreak,
    required this.nextMilestones,
  });

  factory AchievementProgress.fromJson(Map<String, dynamic> json) {
    return AchievementProgress(
      currentXp: json['currentXp'] as int,
      currentLevel: json['currentLevel'] as int,
      xpToNextLevel: json['xpToNextLevel'] as int,
      questionsAnswered: json['questionsAnswered'] as int,
      mocksCompleted: json['mocksCompleted'] as int,
      currentStreak: json['currentStreak'] as int,
      longestStreak: json['longestStreak'] as int,
      nextMilestones: Map<String, int>.from(json['nextMilestones'] ?? {}),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'currentXp': currentXp,
      'currentLevel': currentLevel,
      'xpToNextLevel': xpToNextLevel,
      'questionsAnswered': questionsAnswered,
      'mocksCompleted': mocksCompleted,
      'currentStreak': currentStreak,
      'longestStreak': longestStreak,
      'nextMilestones': nextMilestones,
    };
  }

  double get levelProgress => currentXp / (currentXp + xpToNextLevel);
}

/// Challenge model
class Challenge {
  final String id;
  final String name;
  final String description;
  final String type; // QUESTIONS, MOCKS, STREAK, XP
  final int target;
  final int reward; // XP reward
  final DateTime startDate;
  final DateTime endDate;
  final bool joined;
  final int? currentProgress;

  Challenge({
    required this.id,
    required this.name,
    required this.description,
    required this.type,
    required this.target,
    required this.reward,
    required this.startDate,
    required this.endDate,
    required this.joined,
    this.currentProgress,
  });

  factory Challenge.fromJson(Map<String, dynamic> json) {
    return Challenge(
      id: json['id'] as String,
      name: json['name'] as String,
      description: json['description'] as String,
      type: json['type'] as String,
      target: json['target'] as int,
      reward: json['reward'] as int,
      startDate: DateTime.parse(json['startDate'] as String),
      endDate: DateTime.parse(json['endDate'] as String),
      joined: json['joined'] as bool? ?? false,
      currentProgress: json['currentProgress'] as int?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'type': type,
      'target': target,
      'reward': reward,
      'startDate': startDate.toIso8601String(),
      'endDate': endDate.toIso8601String(),
      'joined': joined,
      if (currentProgress != null) 'currentProgress': currentProgress,
    };
  }

  bool get isActive {
    final now = DateTime.now();
    return now.isAfter(startDate) && now.isBefore(endDate);
  }

  Duration get timeRemaining => endDate.difference(DateTime.now());

  double get progress {
    if (currentProgress == null) return 0.0;
    return (currentProgress! / target).clamp(0.0, 1.0);
  }

  bool get isCompleted => currentProgress != null && currentProgress! >= target;
}

/// Challenge participant model
class ChallengeParticipant {
  final String userId;
  final String name;
  final String? avatarUrl;
  final int progress;
  final int rank;
  final bool completed;

  ChallengeParticipant({
    required this.userId,
    required this.name,
    this.avatarUrl,
    required this.progress,
    required this.rank,
    required this.completed,
  });

  factory ChallengeParticipant.fromJson(Map<String, dynamic> json) {
    return ChallengeParticipant(
      userId: json['userId'] as String,
      name: json['name'] as String,
      avatarUrl: json['avatarUrl'] as String?,
      progress: json['progress'] as int,
      rank: json['rank'] as int,
      completed: json['completed'] as bool? ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'userId': userId,
      'name': name,
      if (avatarUrl != null) 'avatarUrl': avatarUrl,
      'progress': progress,
      'rank': rank,
      'completed': completed,
    };
  }
}
