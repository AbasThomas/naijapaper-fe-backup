import 'package:dio/dio.dart';
import '../network/dio_client.dart';

/// API service for dashboard data
class DashboardApiService {
  final DioClient _dioClient;

  DashboardApiService(this._dioClient);

  /// Get complete dashboard summary
  /// 
  /// Single API call that returns all dashboard data:
  /// - Streak info
  /// - Drill status
  /// - Weak topics
  /// - Leaderboard peek (top 3)
  /// - Recent mock exam
  /// - Upcoming exam deadline
  Future<DashboardSummary> getSummary() async {
    try {
      final response = await _dioClient.get('/dashboard/summary');
      return DashboardSummary.fromJson(response.data);
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  /// Get upcoming exam/scholarship deadlines
  /// 
  /// Returns next 5 deadlines sorted by date
  Future<List<ExamDeadline>> getUpcoming() async {
    try {
      final response = await _dioClient.get('/dashboard/upcoming');
      
      if (response.data is List) {
        return (response.data as List)
            .map((json) => ExamDeadline.fromJson(json))
            .toList();
      }
      
      return [];
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  Exception _handleError(DioException e) {
    return Exception(e.message ?? 'Failed to fetch dashboard data');
  }
}

/// Dashboard summary model
class DashboardSummary {
  final StreakData streak;
  final DrillStatus drill;
  final List<WeakTopic> weakTopics;
  final LeaderboardPeek leaderboard;
  final RecentMock? recentMock;
  final ExamDeadline? upcomingDeadline;

  DashboardSummary({
    required this.streak,
    required this.drill,
    required this.weakTopics,
    required this.leaderboard,
    this.recentMock,
    this.upcomingDeadline,
  });

  factory DashboardSummary.fromJson(Map<String, dynamic> json) {
    return DashboardSummary(
      streak: StreakData.fromJson(json['streak']),
      drill: DrillStatus.fromJson(json['drill']),
      weakTopics: (json['weakTopics'] as List)
          .map((t) => WeakTopic.fromJson(t))
          .toList(),
      leaderboard: LeaderboardPeek.fromJson(json['leaderboard']),
      recentMock: json['recentMock'] != null
          ? RecentMock.fromJson(json['recentMock'])
          : null,
      upcomingDeadline: json['upcomingDeadline'] != null
          ? ExamDeadline.fromJson(json['upcomingDeadline'])
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'streak': streak.toJson(),
      'drill': drill.toJson(),
      'weakTopics': weakTopics.map((t) => t.toJson()).toList(),
      'leaderboard': leaderboard.toJson(),
      if (recentMock != null) 'recentMock': recentMock!.toJson(),
      if (upcomingDeadline != null)
        'upcomingDeadline': upcomingDeadline!.toJson(),
    };
  }
}

/// Streak data model
class StreakData {
  final int currentStreak;
  final int longestStreak;
  final bool completedToday;

  StreakData({
    required this.currentStreak,
    required this.longestStreak,
    required this.completedToday,
  });

  factory StreakData.fromJson(Map<String, dynamic> json) {
    return StreakData(
      currentStreak: json['currentStreak'] as int,
      longestStreak: json['longestStreak'] as int,
      completedToday: json['completedToday'] as bool,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'currentStreak': currentStreak,
      'longestStreak': longestStreak,
      'completedToday': completedToday,
    };
  }
}

/// Drill status model
class DrillStatus {
  final bool completedToday;
  final int questionsCompleted;
  final int totalQuestions;

  DrillStatus({
    required this.completedToday,
    required this.questionsCompleted,
    required this.totalQuestions,
  });

  factory DrillStatus.fromJson(Map<String, dynamic> json) {
    return DrillStatus(
      completedToday: json['completedToday'] as bool,
      questionsCompleted: json['questionsCompleted'] as int? ?? 0,
      totalQuestions: json['totalQuestions'] as int? ?? 5,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'completedToday': completedToday,
      'questionsCompleted': questionsCompleted,
      'totalQuestions': totalQuestions,
    };
  }

  double get progress => questionsCompleted / totalQuestions;
}

/// Weak topic model
class WeakTopic {
  final String topicId;
  final String topicName;
  final String subjectName;
  final double accuracy;
  final int questionsAttempted;

  WeakTopic({
    required this.topicId,
    required this.topicName,
    required this.subjectName,
    required this.accuracy,
    required this.questionsAttempted,
  });

  factory WeakTopic.fromJson(Map<String, dynamic> json) {
    return WeakTopic(
      topicId: json['topicId'] as String,
      topicName: json['topicName'] as String,
      subjectName: json['subjectName'] as String,
      accuracy: (json['accuracy'] as num).toDouble(),
      questionsAttempted: json['questionsAttempted'] as int,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'topicId': topicId,
      'topicName': topicName,
      'subjectName': subjectName,
      'accuracy': accuracy,
      'questionsAttempted': questionsAttempted,
    };
  }
}

/// Leaderboard peek model (top 3 users)
class LeaderboardPeek {
  final List<LeaderboardEntry> topUsers;
  final LeaderboardEntry? currentUser;

  LeaderboardPeek({
    required this.topUsers,
    this.currentUser,
  });

  factory LeaderboardPeek.fromJson(Map<String, dynamic> json) {
    return LeaderboardPeek(
      topUsers: (json['topUsers'] as List)
          .map((u) => LeaderboardEntry.fromJson(u))
          .toList(),
      currentUser: json['currentUser'] != null
          ? LeaderboardEntry.fromJson(json['currentUser'])
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'topUsers': topUsers.map((u) => u.toJson()).toList(),
      if (currentUser != null) 'currentUser': currentUser!.toJson(),
    };
  }
}

/// Leaderboard entry model
class LeaderboardEntry {
  final String userId;
  final String name;
  final String? avatarUrl;
  final int xp;
  final int rank;

  LeaderboardEntry({
    required this.userId,
    required this.name,
    this.avatarUrl,
    required this.xp,
    required this.rank,
  });

  factory LeaderboardEntry.fromJson(Map<String, dynamic> json) {
    return LeaderboardEntry(
      userId: json['userId'] as String,
      name: json['name'] as String,
      avatarUrl: json['avatarUrl'] as String?,
      xp: json['xp'] as int,
      rank: json['rank'] as int,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'userId': userId,
      'name': name,
      if (avatarUrl != null) 'avatarUrl': avatarUrl,
      'xp': xp,
      'rank': rank,
    };
  }
}

/// Recent mock exam model
class RecentMock {
  final String sessionId;
  final String examType;
  final int score;
  final int totalQuestions;
  final double percentile;
  final DateTime completedAt;

  RecentMock({
    required this.sessionId,
    required this.examType,
    required this.score,
    required this.totalQuestions,
    required this.percentile,
    required this.completedAt,
  });

  factory RecentMock.fromJson(Map<String, dynamic> json) {
    return RecentMock(
      sessionId: json['sessionId'] as String,
      examType: json['examType'] as String,
      score: json['score'] as int,
      totalQuestions: json['totalQuestions'] as int,
      percentile: (json['percentile'] as num).toDouble(),
      completedAt: DateTime.parse(json['completedAt'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'sessionId': sessionId,
      'examType': examType,
      'score': score,
      'totalQuestions': totalQuestions,
      'percentile': percentile,
      'completedAt': completedAt.toIso8601String(),
    };
  }

  double get percentage => (score / totalQuestions) * 100;
}

/// Exam deadline model
class ExamDeadline {
  final String id;
  final String name;
  final String type; // EXAM or SCHOLARSHIP
  final DateTime deadline;
  final String? registrationUrl;
  final String? description;

  ExamDeadline({
    required this.id,
    required this.name,
    required this.type,
    required this.deadline,
    this.registrationUrl,
    this.description,
  });

  factory ExamDeadline.fromJson(Map<String, dynamic> json) {
    return ExamDeadline(
      id: json['id'] as String,
      name: json['name'] as String,
      type: json['type'] as String,
      deadline: DateTime.parse(json['deadline'] as String),
      registrationUrl: json['registrationUrl'] as String?,
      description: json['description'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'type': type,
      'deadline': deadline.toIso8601String(),
      if (registrationUrl != null) 'registrationUrl': registrationUrl,
      if (description != null) 'description': description,
    };
  }

  Duration get timeUntilDeadline => deadline.difference(DateTime.now());
  int get daysUntilDeadline => timeUntilDeadline.inDays;
}
