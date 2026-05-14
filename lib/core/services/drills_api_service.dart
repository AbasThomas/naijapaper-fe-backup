import 'package:dio/dio.dart';
import '../network/dio_client.dart';
import '../../features/practice/domain/question_models.dart';

/// API service for daily drills
class DrillsApiService {
  final DioClient _dioClient;

  DrillsApiService(this._dioClient);

  /// Get today's 5 personalized drill questions
  /// 
  /// Returns adaptive questions from weakest topics (accuracy < 70%)
  /// Questions are cached per day - same questions returned for the day
  Future<DailyDrill> getTodayDrill() async {
    try {
      final response = await _dioClient.get('/drills/today');
      return DailyDrill.fromJson(response.data);
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  /// Submit drill answers
  /// 
  /// Parameters:
  /// - answers: Map of questionId -> selectedAnswer (e.g., {'uuid1': 'A', 'uuid2': 'B'})
  /// 
  /// Returns:
  /// - score: Number of correct answers
  /// - xpEarned: XP awarded (10 per correct answer)
  /// - streak: Updated streak info
  /// - correctAnswers: Map of questionId -> correct answer
  Future<DrillResult> completeDrill(Map<String, String> answers) async {
    try {
      final response = await _dioClient.post(
        '/drills/complete',
        data: {'answers': answers},
      );
      return DrillResult.fromJson(response.data);
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  Exception _handleError(DioException e) {
    if (e.response?.statusCode == 404) {
      return Exception('No drill available for today');
    }
    return Exception(e.message ?? 'Failed to fetch drill');
  }
}

/// Daily drill model
class DailyDrill {
  final String id;
  final List<Question> questions;
  final DateTime date;
  final bool completed;

  DailyDrill({
    required this.id,
    required this.questions,
    required this.date,
    required this.completed,
  });

  factory DailyDrill.fromJson(Map<String, dynamic> json) {
    return DailyDrill(
      id: json['id'] as String,
      questions: (json['questions'] as List)
          .map((q) => Question.fromJson(q))
          .toList(),
      date: DateTime.parse(json['date'] as String),
      completed: json['completed'] as bool? ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'questions': questions.map((q) => q.toJson()).toList(),
      'date': date.toIso8601String(),
      'completed': completed,
    };
  }
}

/// Drill result model
class DrillResult {
  final int score;
  final int total;
  final int xpEarned;
  final StreakInfo streak;
  final Map<String, String> correctAnswers;
  final List<String> correctQuestionIds;

  DrillResult({
    required this.score,
    required this.total,
    required this.xpEarned,
    required this.streak,
    required this.correctAnswers,
    required this.correctQuestionIds,
  });

  factory DrillResult.fromJson(Map<String, dynamic> json) {
    return DrillResult(
      score: json['score'] as int,
      total: json['total'] as int? ?? 5,
      xpEarned: json['xpEarned'] as int,
      streak: StreakInfo.fromJson(json['streak']),
      correctAnswers: Map<String, String>.from(json['correctAnswers'] ?? {}),
      correctQuestionIds: (json['correctQuestionIds'] as List?)?.cast<String>() ?? [],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'score': score,
      'total': total,
      'xpEarned': xpEarned,
      'streak': streak.toJson(),
      'correctAnswers': correctAnswers,
      'correctQuestionIds': correctQuestionIds,
    };
  }

  double get percentage => (score / total) * 100;
}

/// Streak info model
class StreakInfo {
  final int currentStreak;
  final int longestStreak;
  final DateTime? lastActivityDate;
  final bool streakMaintained;

  StreakInfo({
    required this.currentStreak,
    required this.longestStreak,
    this.lastActivityDate,
    required this.streakMaintained,
  });

  factory StreakInfo.fromJson(Map<String, dynamic> json) {
    return StreakInfo(
      currentStreak: json['currentStreak'] as int,
      longestStreak: json['longestStreak'] as int,
      lastActivityDate: json['lastActivityDate'] != null
          ? DateTime.parse(json['lastActivityDate'] as String)
          : null,
      streakMaintained: json['streakMaintained'] as bool? ?? true,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'currentStreak': currentStreak,
      'longestStreak': longestStreak,
      if (lastActivityDate != null)
        'lastActivityDate': lastActivityDate!.toIso8601String(),
      'streakMaintained': streakMaintained,
    };
  }
}
