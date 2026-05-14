import '../../../core/network/dio_client.dart';
import '../../../core/constants/api_constants.dart';
import '../domain/exam_session.dart';
import '../domain/exam_result.dart';
import '../domain/exam_review.dart';
import '../domain/question.dart';

class ExamRepository {
  final DioClient _dioClient;

  ExamRepository({DioClient? dioClient})
      : _dioClient = dioClient ?? DioClient.instance;

  /// Create a new exam session
  Future<ExamSession> createExam({
    required String examType,
    required List<String> subjectIds,
    required int questionCount,
    required bool isTimed,
    bool aiProctorEnabled = false,
    int? yearFrom,
    int? yearTo,
  }) async {
    final response = await _dioClient.post(
      ApiConstants.examsCreate,
      data: {
        'examType': examType,
        'subjectIds': subjectIds,
        'questionCount': questionCount,
        'isTimed': isTimed,
        'aiProctorEnabled': aiProctorEnabled,
        if (yearFrom != null) 'yearFrom': yearFrom,
        if (yearTo != null) 'yearTo': yearTo,
      },
    );

    return ExamSession.fromJson(response.data);
  }

  /// Get exam session by ID
  Future<ExamSession> getExamSession(String sessionId) async {
    final response = await _dioClient.get('${ApiConstants.examsCreate}/$sessionId');
    return ExamSession.fromJson(response.data);
  }

  /// Submit exam answers
  Future<ExamResult> submitExam(
    String sessionId,
    Map<int, String> answers,
  ) async {
    final response = await _dioClient.post(
      '${ApiConstants.examsCreate}/$sessionId/submit',
      data: {
        'answers': answers.map((key, value) => MapEntry(key.toString(), value)),
      },
    );

    return ExamResult.fromJson(response.data);
  }

  /// Get exam results
  Future<ExamResult> getExamResults(String sessionId) async {
    final response = await _dioClient.get(
      '${ApiConstants.examsCreate}/$sessionId/results',
    );

    return ExamResult.fromJson(response.data);
  }

  /// Get exam review (questions with answers)
  Future<ExamReview> getExamReview(String sessionId) async {
    final response = await _dioClient.get(
      '${ApiConstants.examsCreate}/$sessionId/review',
    );

    return ExamReview.fromJson(response.data);
  }

  /// Get recent exams
  Future<List<ExamSession>> getRecentExams({int limit = 10}) async {
    try {
      final response = await _dioClient.get(
        ApiConstants.examsRecent,
        queryParameters: {'limit': limit},
      );

      return (response.data as List)
          .map((json) => ExamSession.fromJson(json))
          .toList();
    } catch (e) {
      // Return mock data when API fails
      print('[DIO] USE MOCK DATA - Recent exams API call failed: $e');
      return _getMockRecentExams(limit);
    }
  }

  /// Mock recent exams for testing UI
  List<ExamSession> _getMockRecentExams(int limit) {
    final now = DateTime.now();
    
    final mockExams = <ExamSession>[
      ExamSession(
        id: 'mock-1',
        examType: 'JAMB Mock',
        questions: _generateMockQuestions(180),
        durationMinutes: 180,
        isTimed: true,
        aiProctorEnabled: false,
        startedAt: now.subtract(const Duration(days: 2)),
        submittedAt: now.subtract(const Duration(days: 2, hours: 3)),
        status: ExamStatus.submitted,
      ),
      ExamSession(
        id: 'mock-2',
        examType: 'WAEC Practice',
        questions: _generateMockQuestions(50),
        durationMinutes: 60,
        isTimed: true,
        aiProctorEnabled: false,
        startedAt: now.subtract(const Duration(days: 5)),
        submittedAt: now.subtract(const Duration(days: 5, hours: 1)),
        status: ExamStatus.submitted,
      ),
      ExamSession(
        id: 'mock-3',
        examType: 'Mathematics Quiz',
        questions: _generateMockQuestions(30),
        durationMinutes: 30,
        isTimed: true,
        aiProctorEnabled: false,
        startedAt: now.subtract(const Duration(days: 7)),
        submittedAt: now.subtract(const Duration(days: 7, minutes: 30)),
        status: ExamStatus.submitted,
      ),
    ];
    
    return mockExams.take(limit).toList();
  }

  /// Generate minimal mock questions for display purposes
  List<Question> _generateMockQuestions(int count) {
    return List.generate(
      count,
      (index) => Question(
        id: 'mock-q-$index',
        subjectId: 'mock-subject',
        subjectName: 'Mathematics',
        topicId: 'mock-topic',
        topicName: 'Algebra',
        year: 2024,
        difficulty: 'medium',
        questionText: 'Mock question ${index + 1}',
        optionA: 'Option A',
        optionB: 'Option B',
        optionC: 'Option C',
        optionD: 'Option D',
        correctAnswer: 'A',
        type: 'MCQ',
        examType: 'JAMB',
      ),
    );
  }
}
