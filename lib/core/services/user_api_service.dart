import '../network/dio_client.dart';
import '../constants/api_constants.dart';
import '../../features/practice/domain/question_models.dart';

/// User API Service
/// Handles all user-related API calls
class UserApiService {
  final DioClient _client = DioClient.instance;

  /// Update user profile
  Future<Map<String, dynamic>> updateProfile(
    UpdateUserProfileRequest request,
  ) async {
    final response = await _client.patch(
      ApiConstants.userMe,
      data: request.toJson(),
    );
    return response.data;
  }

  /// Get current user profile
  Future<Map<String, dynamic>> getCurrentUser() async {
    final response = await _client.get(ApiConstants.userMe);
    return response.data;
  }

  /// Update user avatar
  Future<String> updateAvatar(String filePath) async {
    // First, get presigned URL
    final presignResponse = await _client.get(ApiConstants.userAvatarPresign);
    final uploadUrl = presignResponse.data['uploadUrl'] as String;
    final avatarUrl = presignResponse.data['avatarUrl'] as String;

    // Upload file to presigned URL (R2/S3)
    // Note: This would typically use a separate HTTP client for the upload
    // For now, we'll return the avatar URL
    // TODO: Implement actual file upload to presigned URL

    return avatarUrl;
  }

  /// Get user's AI quota
  Future<Map<String, dynamic>> getAiQuota() async {
    final response = await _client.get(ApiConstants.userAiQuota);
    return response.data;
  }

  /// Get user's selected subjects
  Future<List<Subject>> getUserSubjects() async {
    final response = await _client.get(ApiConstants.userSubjects);
    final List<dynamic> data = response.data;
    return data.map((json) => Subject.fromJson(json)).toList();
  }

  /// Update user's selected subjects
  Future<void> updateUserSubjects(List<String> subjectIds) async {
    await _client.post(
      ApiConstants.userSubjects,
      data: {'subjectIds': subjectIds},
    );
  }

  /// Update FCM token for push notifications
  Future<void> updateFcmToken(String fcmToken) async {
    await _client.post(
      ApiConstants.userFcmToken,
      data: {'fcmToken': fcmToken},
    );
  }
}
