import '../network/dio_client.dart';
import '../constants/api_constants.dart';
import '../../features/practice/domain/question_models.dart';

/// Exams API Service
/// Handles all exam session-related API calls
class ExamsApiService {
  final DioClient _client = DioClient.instance;

  /// Create a new exam session
  Future<ExamSession> createExam({
    required String examType,
    required List<String> subjectIds,
    required int questionCount,
    bool isTimed = true,
    int? durationMinutes,
    bool aiProctorEnabled = false,
    int? yearFrom,
    int? yearTo,
    String? difficulty,
  }) async {
    final response = await _client.post(
      ApiConstants.examsCreate,
      data: {
        'examType': examType,
        'subjectIds': subjectIds,
        'questionCount': questionCount,
        'isTimed': isTimed,
        if (durationMinutes != null) 'durationMinutes': durationMinutes,
        'aiProctorEnabled': aiProctorEnabled,
        if (yearFrom != null) 'yearFrom': yearFrom,
        if (yearTo != null) 'yearTo': yearTo,
        if (difficulty != null) 'difficulty': difficulty,
      },
    );

    return ExamSession.fromJson(response.data);
  }

  /// Get an exam session by ID
  Future<ExamSession> getExamSession(String sessionId) async {
    final response = await _client.get('/exams/$sessionId');
    return ExamSession.fromJson(response.data);
  }

  /// Submit an exam session
  Future<ExamSession> submitExam(
    String sessionId,
    Map<String, String> answers,
  ) async {
    final response = await _client.post(
      '/exams/$sessionId/submit',
      data: {'answers': answers},
    );
    return ExamSession.fromJson(response.data);
  }

  /// Get recent exam sessions
  Future<List<ExamSession>> getRecentExams({
    int page = 1,
    int limit = 10,
  }) async {
    final response = await _client.get(
      ApiConstants.examsRecent,
      queryParameters: {'page': page, 'limit': limit},
    );

    final List<dynamic> data = response.data;
    return data.map((json) => ExamSession.fromJson(json)).toList();
  }

  /// Abandon an exam session
  Future<void> abandonExam(String sessionId) async {
    await _client.post('/exams/$sessionId/abandon');
  }
}
