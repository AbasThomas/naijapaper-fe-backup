import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/network/dio_client.dart';
import '../../../core/constants/api_constants.dart';
import '../domain/dashboard_summary.dart';

// Repository provider
final dashboardRepositoryProvider = Provider<DashboardRepository>((ref) {
  return DashboardRepository();
});

// Dashboard summary provider
final dashboardSummaryProvider = FutureProvider<DashboardSummary>((ref) async {
  final repository = ref.read(dashboardRepositoryProvider);
  return await repository.getDashboardSummary();
});

class DashboardRepository {
  final DioClient _dioClient;

  DashboardRepository({DioClient? dioClient})
      : _dioClient = dioClient ?? DioClient.instance;

  /// Get dashboard summary
  Future<DashboardSummary> getDashboardSummary() async {
    try {
      final response = await _dioClient.get(ApiConstants.dashboardSummary);
      return DashboardSummary.fromJson(response.data);
    } catch (e) {
      // Return mock data when API fails
      print('[DIO] USE MOCK DATA - API call failed: $e');
      return _getMockDashboardSummary();
    }
  }

  /// Mock dashboard summary for testing UI
  DashboardSummary _getMockDashboardSummary() {
    return DashboardSummary(
      level: 12,
      currentXp: 2450,
      xpToNextLevel: 3000,
      currentStreak: 7,
      longestStreak: 21,
      todayQuestionsAnswered: 23,
      todayTimeSpentMinutes: 45,
      todayXpEarned: 180,
      dailyDrillCompleted: false,
      userRank: 156,
      showOfflineBanner: true,
      aiCoachMessage: "Great progress! You've improved your Mathematics accuracy by 15% this week. Keep focusing on Algebra to maintain momentum! 🎯",
      upcomingDeadline: UpcomingDeadline(
        title: 'JAMB 2026',
        date: DateTime.now().add(const Duration(days: 45)),
        type: 'exam',
      ),
      lastMockScore: RecentMockScore(
        score: 78.5,
        grade: 'B+',
        subject: 'Mathematics',
        date: DateTime.now().subtract(const Duration(days: 2)),
      ),
      weakTopics: [
        WeakTopic(
          topicId: '1',
          topicName: 'Quadratic Equations',
          accuracy: 0.45,
          questionsAttempted: 28,
        ),
        WeakTopic(
          topicId: '2',
          topicName: 'Chemical Bonding',
          accuracy: 0.52,
          questionsAttempted: 19,
        ),
        WeakTopic(
          topicId: '3',
          topicName: 'Photosynthesis',
          accuracy: 0.58,
          questionsAttempted: 15,
        ),
      ],
      recentActivity: [
        ActivityItem(
          type: 'exam',
          title: 'Completed Mock Exam',
          description: 'Mathematics - Scored 78.5%',
          timestamp: DateTime.now().subtract(const Duration(hours: 2)),
        ),
        ActivityItem(
          type: 'achievement',
          title: 'Achievement Unlocked',
          description: 'Week Warrior - 7 day streak!',
          timestamp: DateTime.now().subtract(const Duration(hours: 5)),
        ),
        ActivityItem(
          type: 'drill',
          title: 'Daily Drill Completed',
          description: 'Answered 5/5 questions correctly',
          timestamp: DateTime.now().subtract(const Duration(days: 1)),
        ),
        ActivityItem(
          type: 'study',
          title: 'Study Session',
          description: 'Physics - 30 minutes',
          timestamp: DateTime.now().subtract(const Duration(days: 1, hours: 3)),
        ),
        ActivityItem(
          type: 'rank',
          title: 'Rank Improved',
          description: 'Moved up to #156 on leaderboard',
          timestamp: DateTime.now().subtract(const Duration(days: 2)),
        ),
      ],
    );
  }

  /// Get progress heatmap data
  Future<Map<DateTime, int>> getProgressHeatmap({
    DateTime? startDate,
    DateTime? endDate,
  }) async {
    final response = await _dioClient.get(
      ApiConstants.progressHeatmap,
      queryParameters: {
        if (startDate != null) 'startDate': startDate.toIso8601String(),
        if (endDate != null) 'endDate': endDate.toIso8601String(),
      },
    );

    final heatmapData = <DateTime, int>{};
    final data = response.data['heatmap'] as Map<String, dynamic>;
    
    data.forEach((dateStr, value) {
      final date = DateTime.parse(dateStr);
      heatmapData[date] = value as int;
    });

    return heatmapData;
  }

  /// Get upcoming deadlines
  Future<List<UpcomingDeadline>> getUpcomingDeadlines({int limit = 5}) async {
    final response = await _dioClient.get(
      ApiConstants.dashboardUpcoming,
      queryParameters: {'limit': limit},
    );

    return (response.data['deadlines'] as List)
        .map((json) => UpcomingDeadline.fromJson(json))
        .toList();
  }
}
