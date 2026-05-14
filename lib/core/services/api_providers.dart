import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../network/dio_client.dart';
import 'questions_api_service.dart';
import 'flashcards_api_service.dart';
import 'bookmarks_api_service.dart';
import 'user_api_service.dart';
import 'leaderboard_api_service.dart';
import 'exams_api_service.dart';
import 'subjects_api_service.dart';
import 'drills_api_service.dart';
import 'dashboard_api_service.dart';
import 'ai_api_service.dart';
import 'gamification_api_service.dart';
import 'community_api_service.dart';
import 'auth_api_service.dart';

/// API Service Providers
/// These providers give access to API services throughout the app

// DioClient provider
final dioClientProvider = Provider<DioClient>((ref) {
  return DioClient.instance;
});

// Existing services
final questionsApiProvider = Provider<QuestionsApiService>((ref) {
  return QuestionsApiService();
});

final flashcardsApiProvider = Provider<FlashcardsApiService>((ref) {
  return FlashcardsApiService();
});

final bookmarksApiProvider = Provider<BookmarksApiService>((ref) {
  return BookmarksApiService();
});

final userApiProvider = Provider<UserApiService>((ref) {
  return UserApiService();
});

final leaderboardApiProvider = Provider<LeaderboardApiService>((ref) {
  return LeaderboardApiService();
});

final examsApiProvider = Provider<ExamsApiService>((ref) {
  return ExamsApiService();
});

// New services
final subjectsApiProvider = Provider<SubjectsApiService>((ref) {
  final dioClient = ref.watch(dioClientProvider);
  return SubjectsApiService(dioClient);
});

final drillsApiProvider = Provider<DrillsApiService>((ref) {
  final dioClient = ref.watch(dioClientProvider);
  return DrillsApiService(dioClient);
});

final dashboardApiProvider = Provider<DashboardApiService>((ref) {
  final dioClient = ref.watch(dioClientProvider);
  return DashboardApiService(dioClient);
});

final aiApiProvider = Provider<AiApiService>((ref) {
  final dioClient = ref.watch(dioClientProvider);
  return AiApiService(dioClient);
});

final gamificationApiProvider = Provider<GamificationApiService>((ref) {
  final dioClient = ref.watch(dioClientProvider);
  return GamificationApiService(dioClient);
});

final communityApiProvider = Provider<CommunityApiService>((ref) {
  final dioClient = ref.watch(dioClientProvider);
  return CommunityApiService(dioClient);
});

final authApiProvider = Provider<AuthApiService>((ref) {
  final dioClient = ref.watch(dioClientProvider);
  return AuthApiService(dioClient);
});
