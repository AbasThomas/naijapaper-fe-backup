import '../network/dio_client.dart';
import '../constants/api_constants.dart';
import '../../features/practice/domain/question_models.dart';

/// Leaderboard API Service
/// Handles all leaderboard-related API calls
class LeaderboardApiService {
  final DioClient _client = DioClient.instance;

  /// Get leaderboard entries
  Future<LeaderboardResponse> getLeaderboard({
    String? scope, // 'global', 'school', 'state'
    int page = 1,
    int limit = 50,
  }) async {
    final queryParams = <String, dynamic>{
      if (scope != null) 'scope': scope,
      'page': page,
      'limit': limit,
    };

    final response = await _client.get(
      ApiConstants.leaderboard,
      queryParameters: queryParams,
    );

    return LeaderboardResponse.fromJson(response.data);
  }

  /// Get current user's leaderboard position
  Future<LeaderboardEntry> getMyLeaderboardPosition() async {
    final response = await _client.get(ApiConstants.leaderboardMe);
    return LeaderboardEntry.fromJson(response.data);
  }

  /// Search leaderboard by name
  Future<List<LeaderboardEntry>> searchLeaderboard(String query) async {
    final response = await _client.get(
      ApiConstants.leaderboard,
      queryParameters: {'q': query},
    );

    final List<dynamic> data = response.data['entries'];
    return data.map((json) => LeaderboardEntry.fromJson(json)).toList();
  }
}
