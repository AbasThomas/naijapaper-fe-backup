import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:intl/intl.dart';
import '../../core/theme/app_theme.dart';

// Notification model
class AppNotification {
  final String id;
  final String title;
  final String body;
  final String type; // 'streak', 'exam', 'leaderboard', 'community', 'subscription'
  final DateTime timestamp;
  final bool isRead;
  final String? actionLabel;
  final String? actionRoute;

  AppNotification({
    required this.id,
    required this.title,
    required this.body,
    required this.type,
    required this.timestamp,
    this.isRead = false,
    this.actionLabel,
    this.actionRoute,
  });
}

// Mock provider for notifications
final notificationsProvider = StateProvider<List<AppNotification>>((ref) {
  return [
    AppNotification(
      id: '1',
      title: '🔥 7-Day Streak!',
      body: 'Amazing! You\'ve practiced for 7 days straight. Keep the momentum going!',
      type: 'streak',
      timestamp: DateTime.now().subtract(const Duration(minutes: 5)),
      isRead: false,
      actionLabel: 'View Progress',
      actionRoute: '/progress',
    ),
    AppNotification(
      id: '2',
      title: 'Exam Reminder',
      body: 'JAMB UTME 2026 is in 45 days. Time to focus on your weak topics.',
      type: 'exam',
      timestamp: DateTime.now().subtract(const Duration(hours: 2)),
      isRead: false,
      actionLabel: 'Practice Now',
      actionRoute: '/practice',
    ),
    AppNotification(
      id: '3',
      title: 'Leaderboard Update',
      body: 'You just climbed to #42 in Lagos State! Can you reach the Top 10?',
      type: 'leaderboard',
      timestamp: DateTime.now().subtract(const Duration(hours: 5)),
      isRead: false,
      actionLabel: 'View Ranking',
      actionRoute: '/leaderboard',
    ),
    AppNotification(
      id: '4',
      title: 'Community Reply',
      body: 'Tunde replied to your question in the Physics Study Group.',
      type: 'community',
      timestamp: DateTime.now().subtract(const Duration(days: 1)),
      isRead: true,
      actionLabel: 'View Reply',
      actionRoute: '/community',
    ),
    AppNotification(
      id: '5',
      title: 'New Achievement Unlocked',
      body: 'You\'ve completed 100 practice questions! Keep up the great work.',
      type: 'streak',
      timestamp: DateTime.now().subtract(const Duration(days: 1, hours: 3)),
      isRead: true,
    ),
    AppNotification(
      id: '6',
      title: 'Weekly Report Ready',
      body: 'Your weekly performance report is now available. Check your progress!',
      type: 'exam',
      timestamp: DateTime.now().subtract(const Duration(days: 2)),
      isRead: true,
      actionLabel: 'View Report',
      actionRoute: '/reports',
    ),
  ];
});

// Filter state
final notificationFilterProvider = StateProvider<String>((ref) => 'all');

class NotificationsScreen extends ConsumerWidget {
  const NotificationsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final allNotifications = ref.watch(notificationsProvider);
    final filter = ref.watch(notificationFilterProvider);
    
    // Filter notifications
    final notifications = filter == 'all' 
        ? allNotifications 
        : allNotifications.where((n) => !n.isRead).toList();
    
    final unreadCount = allNotifications.where((n) => !n.isRead).length;
    
    // Group notifications by date
    final groupedNotifications = _groupNotificationsByDate(notifications);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        elevation: 0,
        backgroundColor: AppColors.surface,
        surfaceTintColor: Colors.transparent,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Notifications',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w800,
                color: AppColors.textPrimary,
                letterSpacing: -0.5,
              ),
            ),
            if (unreadCount > 0)
              Text(
                '$unreadCount unread',
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textSecondary,
                ),
              ),
          ],
        ),
        actions: [
          // Filter menu
          PopupMenuButton<String>(
            icon: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: filter != 'all' 
                    ? AppColors.primary.withOpacity(0.1) 
                    : Colors.transparent,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: filter != 'all' 
                      ? AppColors.primary 
                      : AppColors.border,
                  width: 1.5,
                ),
              ),
              child: HugeIcon(
                icon: HugeIcons.strokeRoundedFilterHorizontal,
                color: filter != 'all' 
                    ? AppColors.primary 
                    : AppColors.textSecondary,
                size: 18,
              ),
            ),
            offset: const Offset(0, 8),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            onSelected: (value) {
              ref.read(notificationFilterProvider.notifier).state = value;
            },
            itemBuilder: (context) => [
              PopupMenuItem(
                value: 'all',
                child: Row(
                  children: [
                    HugeIcon(
                      icon: HugeIcons.strokeRoundedNotification02,
                      size: 18,
                      color: filter == 'all' 
                          ? AppColors.primary 
                          : AppColors.textSecondary,
                    ),
                    const SizedBox(width: 12),
                    Text(
                      'All',
                      style: TextStyle(
                        fontWeight: filter == 'all' 
                            ? FontWeight.w700 
                            : FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
              PopupMenuItem(
                value: 'unread',
                child: Row(
                  children: [
                    HugeIcon(
                      icon: HugeIcons.strokeRoundedMailOpen01,
                      size: 18,
                      color: filter == 'unread' 
                          ? AppColors.primary 
                          : AppColors.textSecondary,
                    ),
                    const SizedBox(width: 12),
                    Text(
                      'Unread',
                      style: TextStyle(
                        fontWeight: filter == 'unread' 
                            ? FontWeight.w700 
                            : FontWeight.w500,
                      ),
                    ),
                    const SizedBox(width: 8),
                    if (unreadCount > 0)
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.primary,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(
                          '$unreadCount',
                          style: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w800,
                            color: Colors.white,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
          
          // Mark all as read
          if (unreadCount > 0)
            IconButton(
              onPressed: () {
                ref.read(notificationsProvider.notifier).state = 
                  allNotifications.map((n) => AppNotification(
                    id: n.id,
                    title: n.title,
                    body: n.body,
                    type: n.type,
                    timestamp: n.timestamp,
                    isRead: true,
                    actionLabel: n.actionLabel,
                    actionRoute: n.actionRoute,
                  )).toList();
                
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: const Text('All notifications marked as read'),
                    behavior: SnackBarBehavior.floating,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                );
              },
              icon: Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppColors.primary.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: AppColors.primary,
                    width: 1.5,
                  ),
                ),
                child: const HugeIcon(
                  icon: HugeIcons.strokeRoundedCheckmarkCircle02,
                  color: AppColors.primary,
                  size: 18,
                ),
              ),
              tooltip: 'Mark all as read',
            ),
          
          const SizedBox(width: 8),
        ],
      ),
      body: notifications.isEmpty
          ? _buildEmptyState(filter == 'unread')
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: groupedNotifications.length,
              itemBuilder: (context, index) {
                final group = groupedNotifications[index];
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Date header
                    Padding(
                      padding: EdgeInsets.only(
                        left: 4,
                        bottom: 12,
                        top: index == 0 ? 0 : 16,
                      ),
                      child: Text(
                        group['date'] as String,
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w800,
                          color: AppColors.textSecondary,
                          letterSpacing: 0.5,
                        ),
                      ),
                    ),
                    
                    // Notifications in this group
                    ...((group['notifications'] as List<AppNotification>)
                        .asMap()
                        .entries
                        .map((entry) {
                      final notification = entry.value;
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: _buildNotificationItem(context, ref, notification)
                            .animate()
                            .fadeIn(delay: (entry.key * 50).ms)
                            .slideX(begin: 0.03, end: 0, duration: 300.ms),
                      );
                    })),
                  ],
                );
              },
            ),
    );
  }

  List<Map<String, dynamic>> _groupNotificationsByDate(
    List<AppNotification> notifications,
  ) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final yesterday = today.subtract(const Duration(days: 1));
    
    final List<Map<String, dynamic>> groups = [];
    final Map<String, List<AppNotification>> tempGroups = {
      'TODAY': [],
      'YESTERDAY': [],
      'EARLIER': [],
    };
    
    for (final notification in notifications) {
      final notificationDate = DateTime(
        notification.timestamp.year,
        notification.timestamp.month,
        notification.timestamp.day,
      );
      
      if (notificationDate == today) {
        tempGroups['TODAY']!.add(notification);
      } else if (notificationDate == yesterday) {
        tempGroups['YESTERDAY']!.add(notification);
      } else {
        tempGroups['EARLIER']!.add(notification);
      }
    }
    
    // Add non-empty groups
    tempGroups.forEach((key, value) {
      if (value.isNotEmpty) {
        groups.add({
          'date': key,
          'notifications': value,
        });
      }
    });
    
    return groups;
  }

  Widget _buildNotificationItem(
    BuildContext context,
    WidgetRef ref,
    AppNotification notification,
  ) {
    final color = _getNotificationColor(notification.type);
    
    return Dismissible(
      key: Key(notification.id),
      direction: DismissDirection.endToStart,
      confirmDismiss: (direction) async {
        return await showDialog<bool>(
          context: context,
          builder: (context) => AlertDialog(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            title: const Text(
              'Delete notification?',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w800,
              ),
            ),
            content: const Text(
              'This action cannot be undone.',
              style: TextStyle(
                fontSize: 14,
                color: AppColors.textSecondary,
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(false),
                child: const Text('Cancel'),
              ),
              FilledButton(
                onPressed: () => Navigator.of(context).pop(true),
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.error,
                ),
                child: const Text('Delete'),
              ),
            ],
          ),
        ) ?? false;
      },
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.symmetric(horizontal: 20),
        decoration: BoxDecoration(
          color: AppColors.error,
          borderRadius: BorderRadius.circular(12),
        ),
        child: const Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            HugeIcon(
              icon: HugeIcons.strokeRoundedDelete02,
              color: Colors.white,
              size: 22,
            ),
            SizedBox(height: 4),
            Text(
              'Delete',
              style: TextStyle(
                color: Colors.white,
                fontSize: 11,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
      onDismissed: (_) {
        final deletedNotification = notification;
        ref.read(notificationsProvider.notifier).state = 
          ref.read(notificationsProvider).where((n) => n.id != notification.id).toList();
        
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text('Notification deleted'),
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
            action: SnackBarAction(
              label: 'Undo',
              onPressed: () {
                ref.read(notificationsProvider.notifier).state = 
                  [...ref.read(notificationsProvider), deletedNotification]
                    ..sort((a, b) => b.timestamp.compareTo(a.timestamp));
              },
            ),
          ),
        );
      },
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: notification.isRead 
                ? AppColors.border 
                : color,
            width: notification.isRead ? 1.5 : 2,
          ),
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: () {
              // Mark as read
              if (!notification.isRead) {
                ref.read(notificationsProvider.notifier).state = 
                  ref.read(notificationsProvider).map((n) => n.id == notification.id 
                    ? AppNotification(
                        id: n.id,
                        title: n.title,
                        body: n.body,
                        type: n.type,
                        timestamp: n.timestamp,
                        isRead: true,
                        actionLabel: n.actionLabel,
                        actionRoute: n.actionRoute,
                      )
                    : n).toList();
              }
              
              // Navigate based on type
              _handleNotificationTap(context, notification);
            },
            borderRadius: BorderRadius.circular(12),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Icon
                      Container(
                        width: 44,
                        height: 44,
                        decoration: BoxDecoration(
                          color: color.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(
                            color: color.withOpacity(0.3),
                            width: 1.5,
                          ),
                        ),
                        child: Center(
                          child: HugeIcon(
                            icon: _getNotificationIcon(notification.type),
                            color: color,
                            size: 20,
                          ),
                        ),
                      ),
                      
                      const SizedBox(width: 14),
                      
                      // Content
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    notification.title,
                                    style: TextStyle(
                                      fontWeight: notification.isRead 
                                          ? FontWeight.w600 
                                          : FontWeight.w800,
                                      fontSize: 15,
                                      color: AppColors.textPrimary,
                                      letterSpacing: -0.3,
                                    ),
                                  ),
                                ),
                                if (!notification.isRead)
                                  Container(
                                    width: 8,
                                    height: 8,
                                    decoration: BoxDecoration(
                                      color: color,
                                      shape: BoxShape.circle,
                                    ),
                                  ),
                              ],
                            ),
                            const SizedBox(height: 6),
                            Text(
                              notification.body,
                              style: const TextStyle(
                                color: AppColors.textSecondary,
                                fontSize: 13,
                                height: 1.4,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  
                  const SizedBox(height: 12),
                  
                  // Footer
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: color.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(6),
                          border: Border.all(
                            color: color.withOpacity(0.3),
                          ),
                        ),
                        child: Text(
                          _getTypeLabel(notification.type),
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: color,
                            letterSpacing: 0.2,
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      const HugeIcon(
                        icon: HugeIcons.strokeRoundedClock01,
                        color: AppColors.textSecondary,
                        size: 12,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        _formatTimestamp(notification.timestamp),
                        style: const TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      
                      const Spacer(),
                      
                      // Action button
                      if (notification.actionLabel != null)
                        TextButton(
                          onPressed: () {
                            _handleNotificationAction(context, notification);
                          },
                          style: TextButton.styleFrom(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 6,
                            ),
                            minimumSize: Size.zero,
                            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                            foregroundColor: color,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(6),
                              side: BorderSide(color: color, width: 1.5),
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                notification.actionLabel!,
                                style: const TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              const SizedBox(width: 4),
                              HugeIcon(
                                icon: HugeIcons.strokeRoundedArrowRight01,
                                color: color,
                                size: 14,
                              ),
                            ],
                          ),
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyState(bool isFilteredView) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(40),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(32),
              decoration: BoxDecoration(
                color: AppColors.primary.withOpacity(0.08),
                shape: BoxShape.circle,
                border: Border.all(
                  color: AppColors.primary.withOpacity(0.2),
                  width: 2,
                ),
              ),
              child: HugeIcon(
                icon: isFilteredView 
                    ? HugeIcons.strokeRoundedCheckmarkCircle02
                    : HugeIcons.strokeRoundedNotification02,
                size: 64,
                color: AppColors.primary,
              ),
            ),
            const SizedBox(height: 28),
            Text(
              isFilteredView 
                  ? 'All caught up!' 
                  : 'No notifications yet',
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w800,
                color: AppColors.textPrimary,
                letterSpacing: -0.4,
              ),
            ),
            const SizedBox(height: 10),
            Text(
              isFilteredView
                  ? 'You\'ve read all your notifications.\nGreat job staying on top of things!'
                  : 'We\'ll notify you about your progress,\nexam updates, and more.',
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: AppColors.textSecondary,
                fontSize: 14,
                height: 1.5,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _handleNotificationTap(BuildContext context, AppNotification notification) {
    if (notification.actionRoute != null) {
      // Navigate to the action route
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Opening ${notification.type}...'),
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
          duration: const Duration(seconds: 1),
        ),
      );
    }
  }

  void _handleNotificationAction(BuildContext context, AppNotification notification) {
    if (notification.actionRoute != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('${notification.actionLabel}...'),
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
          duration: const Duration(seconds: 1),
        ),
      );
    }
  }

  String _getTypeLabel(String type) {
    switch (type) {
      case 'streak':
        return 'STREAK';
      case 'exam':
        return 'EXAM';
      case 'leaderboard':
        return 'LEADERBOARD';
      case 'community':
        return 'COMMUNITY';
      case 'subscription':
        return 'PREMIUM';
      default:
        return 'UPDATE';
    }
  }

  List<List<dynamic>> _getNotificationIcon(String type) {
    switch (type) {
      case 'streak':
        return HugeIcons.strokeRoundedFire;
      case 'exam':
        return HugeIcons.strokeRoundedCalendar01;
      case 'leaderboard':
        return HugeIcons.strokeRoundedRanking;
      case 'community':
        return HugeIcons.strokeRoundedUserGroup;
      case 'subscription':
        return HugeIcons.strokeRoundedIdentityCard;
      default:
        return HugeIcons.strokeRoundedNotification01;
    }
  }

  Color _getNotificationColor(String type) {
    switch (type) {
      case 'streak':
        return AppColors.warning;
      case 'exam':
        return AppColors.error;
      case 'leaderboard':
        return AppColors.primary;
      case 'community':
        return AppColors.success;
      case 'subscription':
        return AppColors.info;
      default:
        return AppColors.primary;
    }
  }

  String _formatTimestamp(DateTime timestamp) {
    final now = DateTime.now();
    final difference = now.difference(timestamp);

    if (difference.inMinutes < 60) {
      return '${difference.inMinutes}m ago';
    } else if (difference.inHours < 24) {
      return '${difference.inHours}h ago';
    } else {
      return '${difference.inDays}d ago';
    }
  }
}
