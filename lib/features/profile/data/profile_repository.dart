import 'dart:io';
import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/network/dio_client.dart';
import '../../../core/constants/api_constants.dart';
import '../../auth/domain/auth_user.dart';

// Repository provider
final profileRepositoryProvider = Provider<ProfileRepository>((ref) {
  return ProfileRepository();
});

/// ProfileRepository — Handles user profile operations
class ProfileRepository {
  final DioClient _dioClient;

  ProfileRepository({DioClient? dioClient})
      : _dioClient = dioClient ?? DioClient.instance;

  /// Get current user profile
  Future<AuthUser> getProfile() async {
    final response = await _dioClient.get(ApiConstants.userMe);
    return AuthUser.fromJson(response.data);
  }

  /// Update user profile
  Future<AuthUser> updateProfile({
    String? firstName,
    String? lastName,
    String? email,
    String? schoolName,
    String? targetExam,
    int? targetYear,
    List<String>? subjectIds,
  }) async {
    final response = await _dioClient.patch(
      ApiConstants.userMe,
      data: {
        if (firstName != null) 'firstName': firstName,
        if (lastName != null) 'lastName': lastName,
        if (email != null) 'email': email,
        if (schoolName != null) 'schoolName': schoolName,
        if (targetExam != null) 'targetExam': targetExam,
        if (targetYear != null) 'targetYear': targetYear,
        if (subjectIds != null) 'subjectIds': subjectIds,
      },
    );

    return AuthUser.fromJson(response.data);
  }

  /// Upload profile avatar
  Future<String> uploadAvatar(File imageFile) async {
    // Step 1: Get presigned URL
    final presignResponse = await _dioClient.post(
      ApiConstants.userAvatarPresign,
      data: {
        'fileName': imageFile.path.split('/').last,
        'contentType': 'image/jpeg',
      },
    );

    final presignedUrl = presignResponse.data['url'] as String;
    final avatarUrl = presignResponse.data['avatarUrl'] as String;

    // Step 2: Upload to R2/S3 using presigned URL
    final uploadDio = Dio();
    await uploadDio.put(
      presignedUrl,
      data: imageFile.openRead(),
      options: Options(
        headers: {
          'Content-Type': 'image/jpeg',
          'Content-Length': await imageFile.length(),
        },
      ),
    );

    // Step 3: Update user profile with new avatar URL
    await _dioClient.patch(
      ApiConstants.userMe,
      data: {'avatarUrl': avatarUrl},
    );

    return avatarUrl;
  }

  /// Update user subjects
  Future<void> updateSubjects(List<String> subjectIds) async {
    await _dioClient.patch(
      ApiConstants.userSubjects,
      data: {'subjectIds': subjectIds},
    );
  }

  /// Get leaderboard
  Future<LeaderboardResponse> getLeaderboard({
    String scope = 'global', // global, friends, school
    String period = 'weekly', // daily, weekly, monthly, allTime
    int page = 1,
    int limit = 50,
  }) async {
    final response = await _dioClient.get(
      ApiConstants.leaderboard,
      queryParameters: {
        'scope': scope,
        'period': period,
        'page': page,
        'limit': limit,
      },
    );

    return LeaderboardResponse.fromJson(response.data);
  }

  /// Get current user's leaderboard position
  Future<LeaderboardEntry> getMyLeaderboardPosition({
    String scope = 'global',
    String period = 'weekly',
  }) async {
    final response = await _dioClient.get(
      ApiConstants.leaderboardMe,
      queryParameters: {
        'scope': scope,
        'period': period,
      },
    );

    return LeaderboardEntry.fromJson(response.data);
  }

  /// Get user achievements
  Future<List<Achievement>> getAchievements() async {
    final response = await _dioClient.get(ApiConstants.achievements);
    
    return (response.data['achievements'] as List)
        .map((json) => Achievement.fromJson(json))
        .toList();
  }

  /// Get achievement progress
  Future<List<AchievementProgress>> getAchievementProgress() async {
    final response = await _dioClient.get(ApiConstants.achievementsProgress);
    
    return (response.data['progress'] as List)
        .map((json) => AchievementProgress.fromJson(json))
        .toList();
  }

  /// Update FCM token for push notifications
  Future<void> updateFcmToken(String fcmToken) async {
    await _dioClient.post(
      ApiConstants.userFcmToken,
      data: {'fcmToken': fcmToken},
    );
  }

  /// Update notification preferences
  Future<void> updateNotificationPreferences({
    bool? dailyReminders,
    bool? weeklyReports,
    bool? achievementAlerts,
    bool? communityUpdates,
    bool? examReminders,
  }) async {
    await _dioClient.patch(
      '${ApiConstants.userMe}/notifications',
      data: {
        if (dailyReminders != null) 'dailyReminders': dailyReminders,
        if (weeklyReports != null) 'weeklyReports': weeklyReports,
        if (achievementAlerts != null) 'achievementAlerts': achievementAlerts,
        if (communityUpdates != null) 'communityUpdates': communityUpdates,
        if (examReminders != null) 'examReminders': examReminders,
      },
    );
  }

  /// Get user statistics
  Future<UserStatistics> getStatistics() async {
    final response = await _dioClient.get(ApiConstants.progressStats);
    return UserStatistics.fromJson(response.data);
  }

  /// Generate parent report
  Future<String> generateParentReport({
    required DateTime startDate,
    required DateTime endDate,
  }) async {
    final response = await _dioClient.post(
      ApiConstants.reportsGenerate,
      data: {
        'startDate': startDate.toIso8601String(),
        'endDate': endDate.toIso8601String(),
        'format': 'pdf',
      },
    );

    return response.data['reportUrl'] as String;
  }

  /// Invite parent
  Future<void> inviteParent(String parentEmail) async {
    await _dioClient.post(
      ApiConstants.parentsInvite,
      data: {'email': parentEmail},
    );
  }

  /// Apply referral code
  Future<ReferralResult> applyReferralCode(String code) async {
    final response = await _dioClient.post(
      ApiConstants.referralsApply,
      data: {'code': code},
    );

    return ReferralResult.fromJson(response.data);
  }
}

// ─── Response Models ──────────────────────────────────────────────────────

/// Leaderboard response with pagination
class LeaderboardResponse {
  final List<LeaderboardEntry> entries;
  final int total;
  final int page;
  final LeaderboardEntry? myPosition;

  LeaderboardResponse({
    required this.entries,
    required this.total,
    required this.page,
    this.myPosition,
  });

  factory LeaderboardResponse.fromJson(Map<String, dynamic> json) {
    return LeaderboardResponse(
      entries: (json['entries'] as List)
          .map((e) => LeaderboardEntry.fromJson(e))
          .toList(),
      total: json['total'] as int,
      page: json['page'] as int,
      myPosition: json['myPosition'] != null
          ? LeaderboardEntry.fromJson(json['myPosition'])
          : null,
    );
  }
}

/// Leaderboard entry
class LeaderboardEntry {
  final String userId;
  final String userName;
  final String? avatarUrl;
  final int rank;
  final int xp;
  final int streak;
  final String? schoolName;

  LeaderboardEntry({
    required this.userId,
    required this.userName,
    this.avatarUrl,
    required this.rank,
    required this.xp,
    required this.streak,
    this.schoolName,
  });

  factory LeaderboardEntry.fromJson(Map<String, dynamic> json) {
    return LeaderboardEntry(
      userId: json['userId'] as String,
      userName: json['userName'] as String,
      avatarUrl: json['avatarUrl'] as String?,
      rank: json['rank'] as int,
      xp: json['xp'] as int,
      streak: json['streak'] as int,
      schoolName: json['schoolName'] as String?,
    );
  }
}

/// Achievement model
class Achievement {
  final String id;
  final String title;
  final String description;
  final String iconUrl;
  final int xpReward;
  final bool isUnlocked;
  final DateTime? unlockedAt;

  Achievement({
    required this.id,
    required this.title,
    required this.description,
    required this.iconUrl,
    required this.xpReward,
    required this.isUnlocked,
    this.unlockedAt,
  });

  factory Achievement.fromJson(Map<String, dynamic> json) {
    return Achievement(
      id: json['id'] as String,
      title: json['title'] as String,
      description: json['description'] as String,
      iconUrl: json['iconUrl'] as String,
      xpReward: json['xpReward'] as int,
      isUnlocked: json['isUnlocked'] as bool,
      unlockedAt: json['unlockedAt'] != null
          ? DateTime.parse(json['unlockedAt'] as String)
          : null,
    );
  }
}

/// Achievement progress
class AchievementProgress {
  final String achievementId;
  final int current;
  final int target;
  final double percentage;

  AchievementProgress({
    required this.achievementId,
    required this.current,
    required this.target,
    required this.percentage,
  });

  factory AchievementProgress.fromJson(Map<String, dynamic> json) {
    return AchievementProgress(
      achievementId: json['achievementId'] as String,
      current: json['current'] as int,
      target: json['target'] as int,
      percentage: (json['percentage'] as num).toDouble(),
    );
  }
}

/// User statistics
class UserStatistics {
  final int totalQuestionsAnswered;
  final int totalTimeSpentMinutes;
  final double overallAccuracy;
  final int totalExamsTaken;
  final int totalXpEarned;
  final Map<String, SubjectStats> subjectStats;

  UserStatistics({
    required this.totalQuestionsAnswered,
    required this.totalTimeSpentMinutes,
    required this.overallAccuracy,
    required this.totalExamsTaken,
    required this.totalXpEarned,
    required this.subjectStats,
  });

  factory UserStatistics.fromJson(Map<String, dynamic> json) {
    final subjectStatsMap = <String, SubjectStats>{};
    final subjectsJson = json['subjectStats'] as Map<String, dynamic>?;
    
    if (subjectsJson != null) {
      subjectsJson.forEach((key, value) {
        subjectStatsMap[key] = SubjectStats.fromJson(value);
      });
    }

    return UserStatistics(
      totalQuestionsAnswered: json['totalQuestionsAnswered'] as int,
      totalTimeSpentMinutes: json['totalTimeSpentMinutes'] as int,
      overallAccuracy: (json['overallAccuracy'] as num).toDouble(),
      totalExamsTaken: json['totalExamsTaken'] as int,
      totalXpEarned: json['totalXpEarned'] as int,
      subjectStats: subjectStatsMap,
    );
  }
}

/// Subject-specific statistics
class SubjectStats {
  final int questionsAnswered;
  final double accuracy;
  final int timeSpentMinutes;

  SubjectStats({
    required this.questionsAnswered,
    required this.accuracy,
    required this.timeSpentMinutes,
  });

  factory SubjectStats.fromJson(Map<String, dynamic> json) {
    return SubjectStats(
      questionsAnswered: json['questionsAnswered'] as int,
      accuracy: (json['accuracy'] as num).toDouble(),
      timeSpentMinutes: json['timeSpentMinutes'] as int,
    );
  }
}

/// Referral result
class ReferralResult {
  final bool success;
  final String message;
  final int? xpEarned;

  ReferralResult({
    required this.success,
    required this.message,
    this.xpEarned,
  });

  factory ReferralResult.fromJson(Map<String, dynamic> json) {
    return ReferralResult(
      success: json['success'] as bool,
      message: json['message'] as String,
      xpEarned: json['xpEarned'] as int?,
    );
  }
}
