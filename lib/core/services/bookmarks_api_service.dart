import '../network/dio_client.dart';
import '../constants/api_constants.dart';
import '../../features/practice/domain/question_models.dart';

/// Bookmarks API Service
/// Handles all bookmark-related API calls
class BookmarksApiService {
  final DioClient _client = DioClient.instance;

  /// Get all bookmarked questions
  Future<List<Question>> getBookmarks({
    int page = 1,
    int limit = 20,
  }) async {
    final response = await _client.get(
      ApiConstants.bookmarks,
      queryParameters: {'page': page, 'limit': limit},
    );

    final List<dynamic> data = response.data;
    return data.map((json) => Question.fromJson(json)).toList();
  }

  /// Add a question to bookmarks
  Future<void> addBookmark(String questionId) async {
    await _client.post(
      ApiConstants.bookmarks,
      data: {'questionId': questionId},
    );
  }

  /// Remove a question from bookmarks
  Future<void> removeBookmark(String questionId) async {
    await _client.delete('${ApiConstants.bookmarks}/$questionId');
  }

  /// Check if a question is bookmarked
  Future<bool> isBookmarked(String questionId) async {
    try {
      final response = await _client.get(
        '${ApiConstants.bookmarks}/$questionId/check',
      );
      return response.data['isBookmarked'] as bool;
    } catch (e) {
      return false;
    }
  }
}
