import 'package:hugeicons/hugeicons.dart';

/// Maps string keys to HugeIcons.
class IconMapper {
  // Private constructor to prevent instantiation
  IconMapper._();

  /// Get icon data for common use cases
  static const Map<String, List<List<dynamic>>> iconMap = {
    // Admin & Settings
    'settings_01': HugeIcons.strokeRoundedSettings01,
    'settings': HugeIcons.strokeRoundedSettings01,
    'user_add_01': HugeIcons.strokeRoundedUserAdd01,
    'user_01': HugeIcons.strokeRoundedUser,
    'user_remove_01': HugeIcons.strokeRoundedUserRemove01,
    'id_card_01': HugeIcons.strokeRoundedUser,
    'building_01': HugeIcons.strokeRoundedBuilding01,
    'megaphone_01': HugeIcons.strokeRoundedMegaphone01,
    'file_pdf_01': HugeIcons.strokeRoundedFiles01,

    // Analytics & Data
    'analytics_01': HugeIcons.strokeRoundedAnalytics01,
    'analytics_down_01': HugeIcons.strokeRoundedAnalytics01,
    'fire_01': HugeIcons.strokeRoundedFire,
    'fire_02': HugeIcons.strokeRoundedFire02,
    'alert_01': HugeIcons.strokeRoundedAlert01,

    // Calendar & Time
    'calendar_01': HugeIcons.strokeRoundedCalendar01,
    'calendar_02': HugeIcons.strokeRoundedCalendar02,
    'calendar_03': HugeIcons.strokeRoundedCalendar03,
    'calendar_add_01': HugeIcons.strokeRoundedCalendarAdd01,
    'calendar_edit_01': HugeIcons.strokeRoundedCalendar01,
    'timer_02': HugeIcons.strokeRoundedTimer02,
    'time_02': HugeIcons.strokeRoundedTime02,

    // Actions & Navigation
    'arrow_right_01': HugeIcons.strokeRoundedArrowRight01,
    'link_01': HugeIcons.strokeRoundedLink01,
    'link_chain_02': HugeIcons.strokeRoundedLink01,
    'share_01': HugeIcons.strokeRoundedShare01,
    'refresh_01': HugeIcons.strokeRoundedRefresh01,

    // UI Elements
    'checkmark_circle_01': HugeIcons.strokeRoundedCheckmarkCircle01,
    'bolt_01': HugeIcons.strokeRoundedZap,
    'stars': HugeIcons.strokeRoundedStars,
    'lock_01': HugeIcons.strokeRoundedLock,
    'pin_01': HugeIcons.strokeRoundedPin,
    'help_circle_font': HugeIcons.strokeRoundedHelpCircle,
    'circle': HugeIcons.strokeRoundedCircle,

    // Study & Learning
    'quill_write_01': HugeIcons.strokeRoundedQuillWrite01,
    'task_01': HugeIcons.strokeRoundedTask01,
    'quiz_01': HugeIcons.strokeRoundedQuiz01,
    'course_01': HugeIcons.strokeRoundedCourse,
    'view_main_01': HugeIcons.strokeRoundedAnalytics01,
    'yoga_01': HugeIcons.strokeRoundedYoga01,
    'delete_02': HugeIcons.strokeRoundedDelete02,

    // People & Groups
    'user_group_dot_it_01': HugeIcons.strokeRoundedUserGroup02,
    'user_group_02': HugeIcons.strokeRoundedUserGroup02,
    'family_group': HugeIcons.strokeRoundedUserGroup02,
    'factory_01': HugeIcons.strokeRoundedFactory01,
    'people_group': HugeIcons.strokeRoundedUserGroup02,
    'thumbs_up_01': HugeIcons.strokeRoundedThumbsUp,

    // Nature & Time
    'sun_01': HugeIcons.strokeRoundedSun01,
    'moon_01': HugeIcons.strokeRoundedMoon01,

    // Other
    'notification_01': HugeIcons.strokeRoundedNotification01,
    'notification_02': HugeIcons.strokeRoundedNotification02,
    'filter_horizontal': HugeIcons.strokeRoundedFilterHorizontal,
    'cloud_offline': HugeIcons.strokeRoundedCloudOff,
    'cloud_download_01': HugeIcons.strokeRoundedCloudDownload,
    'blockchain_01': HugeIcons.strokeRoundedBlockchain01,
    'ai_tutor': HugeIcons.strokeRoundedAiLearning,
    'ranking_01': HugeIcons.strokeRoundedRanking,
    'mail_01': HugeIcons.strokeRoundedMail01,
    'files_01': HugeIcons.strokeRoundedFiles01,
  };

  /// Safely get icon for a given key.
  static List<List<dynamic>> getIcon(
    String key, {
    List<List<dynamic>> fallback = HugeIcons.strokeRoundedHelpCircle,
  }) {
    return iconMap[key] ?? fallback;
  }
}

