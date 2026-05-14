import '../network/dio_client.dart';
import '../constants/api_constants.dart';
import '../../features/practice/domain/question_models.dart';

/// Questions API Service
/// Handles all question-related API calls
class QuestionsApiService {
  final DioClient _client = DioClient.instance;

  /// Get questions with filters
  Future<QuestionsResponse> getQuestions({
    String? subjectId,
    String? topicId,
    int? year,
    String? difficulty,
    String? type,
    String? searchQuery,
    int page = 1,
    int limit = 20,
  }) async {
    final queryParams = <String, dynamic>{
      if (subjectId != null) 'subject': subjectId,
      if (topicId != null) 'topic': topicId,
      if (year != null) 'year': year,
      if (difficulty != null) 'difficulty': difficulty,
      if (type != null) 'type': type,
      if (searchQuery != null) 'q': searchQuery,
      'page': page,
      'limit': limit,
    };

    final response = await _client.get(
      ApiConstants.questions,
      queryParameters: queryParams,
    );

    return QuestionsResponse.fromJson(response.data);
  }

  /// Get a single question by ID
  Future<Question> getQuestionById(String id) async {
    final response = await _client.get('${ApiConstants.questions}/$id');
    return Question.fromJson(response.data);
  }

  /// Get subjects list
  Future<List<Subject>> getSubjects() async {
    final response = await _client.get(ApiConstants.subjects);
    final List<dynamic> data = response.data;
    return data.map((json) => Subject.fromJson(json)).toList();
  }

  /// Get topics for a subject
  Future<List<Topic>> getTopicsBySubject(String subjectId) async {
    final response = await _client.get(
      '${ApiConstants.subjects}/$subjectId/topics',
    );
    final List<dynamic> data = response.data;
    return data.map((json) => Topic.fromJson(json)).toList();
  }
}
