import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/network/dio_client.dart';
import '../../../core/constants/api_constants.dart';
import '../domain/question.dart';
import '../domain/daily_drill.dart';

// Repository provider
final questionsRepositoryProvider = Provider<QuestionsRepository>((ref) {
  return QuestionsRepository();
});

/// QuestionsRepository — Handles question fetching and daily drills
class QuestionsRepository {
  final DioClient _dioClient;

  QuestionsRepository({DioClient? dioClient})
      : _dioClient = dioClient ?? DioClient.instance;

  /// Get questions with filters
  Future<QuestionsResponse> getQuestions({
    List<String>? subjectIds,
    List<String>? topicIds,
    String? difficulty,
    int? yearFrom,
    int? yearTo,
    int page = 1,
    int limit = 50,
  }) async {
    final response = await _dioClient.get(
      ApiConstants.questions,
      queryParameters: {
        if (subjectIds != null && subjectIds.isNotEmpty)
          'subjectIds': subjectIds.join(','),
        if (topicIds != null && topicIds.isNotEmpty)
          'topicIds': topicIds.join(','),
        if (difficulty != null) 'difficulty': difficulty,
        if (yearFrom != null) 'yearFrom': yearFrom,
        if (yearTo != null) 'yearTo': yearTo,
        'page': page,
        'limit': limit,
      },
    );

    return QuestionsResponse.fromJson(response.data);
  }

  /// Get a specific question by ID
  Future<Question> getQuestion(String questionId) async {
    final response = await _dioClient.get('${ApiConstants.questions}/$questionId');
    return Question.fromJson(response.data);
  }

  /// Get today's daily drill
  Future<DailyDrill> getTodaysDrill() async {
    final response = await _dioClient.get(ApiConstants.drillsToday);
    return DailyDrill.fromJson(response.data);
  }

  /// Complete daily drill
  Future<DrillResult> completeDrill({
    required String drillId,
    required Map<String, String> answers,
  }) async {
    final response = await _dioClient.post(
      ApiConstants.drillsComplete,
      data: {
        'drillId': drillId,
        'answers': answers,
      },
    );

    return DrillResult.fromJson(response.data);
  }

  /// Get questions by topic for practice
  Future<List<Question>> getQuestionsByTopic({
    required String topicId,
    int limit = 20,
  }) async {
    final response = await _dioClient.get(
      ApiConstants.questions,
      queryParameters: {
        'topicIds': topicId,
        'limit': limit,
      },
    );

    return (response.data['questions'] as List)
        .map((json) => Question.fromJson(json))
        .toList();
  }

  /// Get random questions for quick practice
  Future<List<Question>> getRandomQuestions({
    required List<String> subjectIds,
    int count = 10,
  }) async {
    final response = await _dioClient.get(
      ApiConstants.questions,
      queryParameters: {
        'subjectIds': subjectIds.join(','),
        'random': true,
        'limit': count,
      },
    );

    return (response.data['questions'] as List)
        .map((json) => Question.fromJson(json))
        .toList();
  }

  /// Bookmark a question
  Future<void> bookmarkQuestion(String questionId) async {
    await _dioClient.post(
      ApiConstants.bookmarks,
      data: {'questionId': questionId},
    );
  }

  /// Remove bookmark
  Future<void> removeBookmark(String questionId) async {
    await _dioClient.delete('${ApiConstants.bookmarks}/$questionId');
  }

  /// Get bookmarked questions
  Future<List<Question>> getBookmarkedQuestions({
    int page = 1,
    int limit = 20,
  }) async {
    final response = await _dioClient.get(
      ApiConstants.bookmarks,
      queryParameters: {
        'page': page,
        'limit': limit,
      },
    );

    return (response.data['questions'] as List)
        .map((json) => Question.fromJson(json))
        .toList();
  }

  /// Report a question issue
  Future<void> reportQuestion({
    required String questionId,
    required String reason,
    String? details,
  }) async {
    await _dioClient.post(
      '${ApiConstants.questions}/$questionId/report',
      data: {
        'reason': reason,
        if (details != null) 'details': details,
      },
    );
  }
}

// ─── Response Models ──────────────────────────────────────────────────────

/// Questions response with pagination
class QuestionsResponse {
  final List<Question> questions;
  final int total;
  final int page;
  final int totalPages;

  QuestionsResponse({
    required this.questions,
    required this.total,
    required this.page,
    required this.totalPages,
  });

  factory QuestionsResponse.fromJson(Map<String, dynamic> json) {
    return QuestionsResponse(
      questions: (json['questions'] as List)
          .map((q) => Question.fromJson(q))
          .toList(),
      total: json['total'] as int,
      page: json['page'] as int,
      totalPages: json['totalPages'] as int,
    );
  }

  bool get hasMore => page < totalPages;
}

/// Drill result after completion
class DrillResult {
  final int correctCount;
  final int totalQuestions;
  final int xpEarned;
  final bool streakMaintained;
  final List<QuestionResult> results;

  DrillResult({
    required this.correctCount,
    required this.totalQuestions,
    required this.xpEarned,
    required this.streakMaintained,
    required this.results,
  });

  factory DrillResult.fromJson(Map<String, dynamic> json) {
    return DrillResult(
      correctCount: json['correctCount'] as int,
      totalQuestions: json['totalQuestions'] as int,
      xpEarned: json['xpEarned'] as int,
      streakMaintained: json['streakMaintained'] as bool? ?? false,
      results: (json['results'] as List)
          .map((r) => QuestionResult.fromJson(r))
          .toList(),
    );
  }

  double get accuracy => totalQuestions > 0 
      ? (correctCount / totalQuestions) * 100 
      : 0;
}

/// Individual question result
class QuestionResult {
  final String questionId;
  final bool isCorrect;
  final String userAnswer;
  final String correctAnswer;
  final String? explanation;

  QuestionResult({
    required this.questionId,
    required this.isCorrect,
    required this.userAnswer,
    required this.correctAnswer,
    this.explanation,
  });

  factory QuestionResult.fromJson(Map<String, dynamic> json) {
    return QuestionResult(
      questionId: json['questionId'] as String,
      isCorrect: json['isCorrect'] as bool,
      userAnswer: json['userAnswer'] as String,
      correctAnswer: json['correctAnswer'] as String,
      explanation: json['explanation'] as String?,
    );
  }
}
