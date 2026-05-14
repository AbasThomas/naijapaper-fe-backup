import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'app_shell.dart';

// Auth screens
import '../../features/auth/presentation/splash_screen.dart';
import '../../features/auth/presentation/welcome_screen.dart';
import '../../features/auth/presentation/signup_screen.dart';
import '../../features/auth/presentation/otp_screen.dart';
import '../../features/auth/presentation/login_screen.dart';
import '../../features/auth/presentation/identity_selection_screen.dart';

// Onboarding screens
import '../../features/onboarding/profile_setup_screen.dart';
import '../../features/onboarding/subject_selection_screen.dart';
import '../../features/onboarding/notification_permission_screen.dart';

// Dashboard screens
import '../../features/dashboard/dashboard_screen.dart';
import '../../features/dashboard/heatmap_screen.dart';
import '../../features/dashboard/study_plan_screen.dart';
import '../../features/dashboard/notifications_screen.dart';

// Practice screens
import '../../features/practice/practice_hub_screen.dart';
import '../../features/practice/mock_setup_screen.dart';
import '../../features/practice/active_mock_screen.dart';
import '../../features/practice/mock_results_screen.dart';
import '../../features/practice/answer_review_screen.dart';
import '../../features/practice/question_bank_screen.dart';
import '../../features/practice/flashcard_screen.dart';
import '../../features/practice/daily_drill_screen.dart';
import '../../features/practice/bookmarks_screen.dart';
import '../../features/practice/practice_history_screen.dart';

// AI Tutor screens
import '../../features/ai_tutor/ai_tutor_home_screen.dart';
import '../../features/ai_tutor/ai_chat_screen.dart';
import '../../features/ai_tutor/ai_proctor_results_screen.dart';

// Community screens
import '../../features/community/community_hub_screen.dart';
import '../../features/community/study_group_screen.dart';
import '../../features/community/forum_screen.dart';
import '../../features/community/forum_question_screen.dart';
import '../../features/community/live_room_screen.dart';

// Profile screens
import '../../features/profile/profile_screen.dart';
import '../../features/profile/edit_profile_screen.dart';
import '../../features/profile/settings_screen.dart';
import '../../features/profile/offline_manager_screen.dart';
import '../../features/profile/parent_dashboard_screen.dart';
import '../../features/profile/subscription_screen.dart';
import '../../features/profile/leaderboard_screen.dart';

// Gamification screens
import '../../features/gamification/achievements_screen.dart';
import '../../features/gamification/challenges_screen.dart';

// Tracker screens
import '../../features/tracker/tracker_screen.dart';
import '../../features/tracker/tracker_detail_screen.dart';

// Admin screens
import '../../features/admin/admin_dashboard_screen.dart';
import '../../features/admin/admin_student_detail_screen.dart';
import '../../features/admin/admin_setup_screen.dart';

/// AppRouter — GoRouter configuration with all 42 routes
final goRouterProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    initialLocation: '/splash',
    debugLogDiagnostics: true,
    routes: [
      // ─── Auth Routes ────────────────────────────────────────────────────
      GoRoute(
        path: '/splash',
        name: 'splash',
        builder: (context, state) => const SplashScreen(),
      ),
      GoRoute(
        path: '/onboarding/welcome',
        name: 'welcome',
        builder: (context, state) => const WelcomeScreen(),
      ),
      GoRoute(
        path: '/auth/signup',
        name: 'signup',
        builder: (context, state) => const SignupScreen(),
      ),
      GoRoute(
        path: '/auth/verify-otp',
        name: 'verify-otp',
        builder: (context, state) {
          final data = state.extra as Map<String, dynamic>?;
          return OtpScreen(data: data ?? {});
        },
      ),
      GoRoute(
        path: '/auth/login',
        name: 'login',
        builder: (context, state) => const LoginScreen(),
      ),
      GoRoute(
        path: '/auth/identity-selection',
        name: 'identity-selection',
        builder: (context, state) => const IdentitySelectionScreen(),
      ),

      // ─── Onboarding Routes ──────────────────────────────────────────────
      GoRoute(
        path: '/onboarding/profile',
        name: 'profile-setup',
        builder: (context, state) => const ProfileSetupScreen(),
      ),
      GoRoute(
        path: '/onboarding/subjects',
        name: 'subject-selection',
        builder: (context, state) => const SubjectSelectionScreen(),
      ),
      GoRoute(
        path: '/onboarding/notifications',
        name: 'notification-permission',
        builder: (context, state) => const NotificationPermissionScreen(),
      ),

      // ─── Main App Shell with Bottom Navigation ──────────────────────────
      ShellRoute(
        builder: (context, state, child) {
          // Determine current index based on location
          int currentIndex = 0;
          final location = state.uri.path;
          
          if (location.startsWith('/practice')) {
            currentIndex = 1;
          } else if (location.startsWith('/ai-tutor')) {
            currentIndex = 2;
          } else if (location.startsWith('/community')) {
            currentIndex = 3;
          } else if (location.startsWith('/profile') || 
                     location.startsWith('/settings') ||
                     location.startsWith('/leaderboard') ||
                     location.startsWith('/achievements') ||
                     location.startsWith('/challenges')) {
            currentIndex = 4;
          }

          return AppShell(
            currentIndex: currentIndex,
            child: child,
          );
        },
        routes: [
          // Dashboard routes
          GoRoute(
            path: '/dashboard',
            name: 'dashboard',
            pageBuilder: (context, state) => NoTransitionPage(
              child: const DashboardScreen(),
            ),
            routes: [
              GoRoute(
                path: 'heatmap',
                name: 'heatmap',
                builder: (context, state) => const HeatmapScreen(),
              ),
              GoRoute(
                path: 'study-plan',
                name: 'study-plan',
                builder: (context, state) => const StudyPlanScreen(),
              ),
            ],
          ),

          // Practice routes
          GoRoute(
            path: '/practice',
            name: 'practice',
            pageBuilder: (context, state) => NoTransitionPage(
              child: const PracticeHubScreen(),
            ),
            routes: [
              GoRoute(
                path: 'mock/setup',
                name: 'mock-setup',
                builder: (context, state) => const MockSetupScreen(),
              ),
              GoRoute(
                path: 'mock/active/:sessionId',
                name: 'active-mock',
                builder: (context, state) {
                  final sessionId = state.pathParameters['sessionId']!;
                  return ActiveMockScreen(sessionId: sessionId);
                },
              ),
              GoRoute(
                path: 'mock/results/:sessionId',
                name: 'mock-results',
                builder: (context, state) {
                  final sessionId = state.pathParameters['sessionId']!;
                  return MockResultsScreen(sessionId: sessionId);
                },
              ),
              GoRoute(
                path: 'mock/review/:sessionId',
                name: 'answer-review',
                builder: (context, state) {
                  final sessionId = state.pathParameters['sessionId']!;
                  return AnswerReviewScreen(sessionId: sessionId);
                },
              ),
              GoRoute(
                path: 'questions',
                name: 'question-bank',
                builder: (context, state) => const QuestionBankScreen(),
              ),
              GoRoute(
                path: 'flashcards',
                name: 'flashcards',
                builder: (context, state) => const FlashcardScreen(),
              ),
              GoRoute(
                path: 'drill',
                name: 'daily-drill',
                builder: (context, state) => const DailyDrillScreen(),
              ),
              GoRoute(
                path: 'bookmarks',
                name: 'bookmarks',
                builder: (context, state) => const BookmarksScreen(),
              ),
              GoRoute(
                path: 'history',
                name: 'practice-history',
                builder: (context, state) => const PracticeHistoryScreen(),
              ),
            ],
          ),

          // AI Tutor routes
          GoRoute(
            path: '/ai-tutor',
            name: 'ai-tutor',
            pageBuilder: (context, state) => NoTransitionPage(
              child: const AITutorHomeScreen(),
            ),
            routes: [
              GoRoute(
                path: 'chat',
                name: 'ai-chat',
                builder: (context, state) => const AIChatScreen(),
              ),
              GoRoute(
                path: 'proctor-results/:sessionId',
                name: 'ai-proctor-results',
                builder: (context, state) {
                  final sessionId = state.pathParameters['sessionId']!;
                  return AiProctorResultsScreen(sessionId: sessionId);
                },
              ),
            ],
          ),

          // Community routes
          GoRoute(
            path: '/community',
            name: 'community',
            pageBuilder: (context, state) => NoTransitionPage(
              child: const CommunityHubScreen(),
            ),
            routes: [
              GoRoute(
                path: 'groups/:groupId',
                name: 'study-group',
                builder: (context, state) {
                  final groupId = state.pathParameters['groupId']!;
                  return StudyGroupScreen(groupId: groupId);
                },
              ),
              GoRoute(
                path: 'forum',
                name: 'forum',
                builder: (context, state) => const ForumScreen(),
              ),
              GoRoute(
                path: 'forum/:questionId',
                name: 'forum-question',
                builder: (context, state) {
                  final questionId = state.pathParameters['questionId']!;
                  return ForumQuestionScreen(questionId: questionId);
                },
              ),
              GoRoute(
                path: 'live/:roomId',
                name: 'live-room',
                builder: (context, state) {
                  final roomId = state.pathParameters['roomId']!;
                  return LiveRoomScreen(roomId: roomId);
                },
              ),
            ],
          ),

          // Profile routes
          GoRoute(
            path: '/profile',
            name: 'profile',
            pageBuilder: (context, state) => NoTransitionPage(
              child: const ProfileScreen(),
            ),
            routes: [
              GoRoute(
                path: 'edit',
                name: 'edit-profile',
                builder: (context, state) => const EditProfileScreen(),
              ),
            ],
          ),

          // Settings (under profile tab)
          GoRoute(
            path: '/settings',
            name: 'settings',
            builder: (context, state) => const SettingsScreen(),
            routes: [
              GoRoute(
                path: 'offline',
                name: 'offline-manager',
                builder: (context, state) => const OfflineManagerScreen(),
              ),
            ],
          ),

          // Leaderboard (under profile tab)
          GoRoute(
            path: '/leaderboard',
            name: 'leaderboard',
            builder: (context, state) => const LeaderboardScreen(),
          ),

          // Gamification (under profile tab)
          GoRoute(
            path: '/achievements',
            name: 'achievements',
            builder: (context, state) => const AchievementsScreen(),
          ),
          GoRoute(
            path: '/challenges',
            name: 'challenges',
            builder: (context, state) => const ChallengesScreen(),
          ),

          // Tracker (under profile tab)
          GoRoute(
            path: '/tracker',
            name: 'tracker',
            builder: (context, state) => const TrackerScreen(),
            routes: [
              GoRoute(
                path: ':type/:itemId',
                name: 'tracker-detail',
                builder: (context, state) {
                  final type = state.pathParameters['type']!;
                  final itemId = state.pathParameters['itemId']!;
                  return TrackerDetailScreen(type: type, itemId: itemId);
                },
              ),
            ],
          ),

          // Subscription (under profile tab)
          GoRoute(
            path: '/subscription',
            name: 'subscription',
            builder: (context, state) => const SubscriptionScreen(),
          ),

          // Notifications (accessible from dashboard)
          GoRoute(
            path: '/notifications',
            name: 'notifications',
            builder: (context, state) => const NotificationsScreen(),
          ),

          // Parent dashboard (separate access)
          GoRoute(
            path: '/parent/:studentId',
            name: 'parent-dashboard',
            builder: (context, state) {
              final studentId = state.pathParameters['studentId']!;
              return ParentDashboardScreen(studentId: studentId);
            },
          ),

          // Institution Admin (separate access)
          GoRoute(
            path: '/admin',
            name: 'admin-dashboard',
            builder: (context, state) => const AdminDashboardScreen(),
            routes: [
              GoRoute(
                path: 'students/:studentId',
                name: 'admin-student-detail',
                builder: (context, state) {
                  final studentId = state.pathParameters['studentId']!;
                  return AdminStudentDetailScreen(studentId: studentId);
                },
              ),
              GoRoute(
                path: 'setup',
                name: 'admin-setup',
                builder: (context, state) => const AdminSetupScreen(),
              ),
            ],
          ),
        ],
      ),
    ],
  );
});
