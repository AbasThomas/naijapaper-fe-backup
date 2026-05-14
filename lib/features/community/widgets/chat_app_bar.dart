import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:hugeicons/hugeicons.dart';
import '../../../core/theme/app_colors.dart';

class ChatAppBar extends StatelessWidget implements PreferredSizeWidget {
  final String groupId;
  final String groupName;
  final int memberCount;
  final int activeCount;
  final bool isConnected;
  final VoidCallback onMembersPressed;
  final VoidCallback onSearchPressed;

  const ChatAppBar({
    super.key,
    required this.groupId,
    required this.groupName,
    required this.memberCount,
    required this.activeCount,
    this.isConnected = true,
    required this.onMembersPressed,
    required this.onSearchPressed,
  });

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight + 10);

  @override
  Widget build(BuildContext context) {
    return AppBar(
      elevation: 0,
      backgroundColor: AppColors.surface,
      leading: IconButton(
        icon: const HugeIcon(
          icon: HugeIcons.strokeRoundedArrowLeft01,
          color: AppColors.textPrimary,
        ),
        onPressed: () => context.pop(),
      ),
      title: InkWell(
        onTap: onMembersPressed,
        borderRadius: BorderRadius.circular(8),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    groupName,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(width: 4),
                  const HugeIcon(
                    icon: HugeIcons.strokeRoundedArrowDown01,
                    color: AppColors.textSecondary,
                    size: 16,
                  ),
                ],
              ),
              const SizedBox(height: 2),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 8,
                    height: 8,
                    decoration: BoxDecoration(
                      color: isConnected ? AppColors.success : AppColors.textSecondary,
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 6),
                  Text(
                    isConnected 
                        ? '$activeCount active • $memberCount members'
                        : 'Connecting...',
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppColors.textSecondary,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
      actions: [
        IconButton(
          icon: const HugeIcon(
            icon: HugeIcons.strokeRoundedSearch01,
            color: AppColors.textSecondary,
          ),
          onPressed: onSearchPressed,
          tooltip: 'Search messages',
        ),
        IconButton(
          icon: const HugeIcon(
            icon: HugeIcons.strokeRoundedAiLearning,
            color: AppColors.primary,
          ),
          onPressed: () => context.go('/ai-tutor/chat'),
          tooltip: 'Ask AI Tutor',
        ),
        PopupMenuButton<String>(
          icon: const HugeIcon(
            icon: HugeIcons.strokeRoundedMoreVertical,
            color: AppColors.textSecondary,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          onSelected: (value) {
            // Handle menu actions
          },
          itemBuilder: (context) => [
            const PopupMenuItem(
              value: 'view_members',
              child: Row(
                children: [
                  HugeIcon(
                    icon: HugeIcons.strokeRoundedUserGroup,
                    color: AppColors.textPrimary,
                    size: 20,
                  ),
                  SizedBox(width: 12),
                  Text('View Members'),
                ],
              ),
            ),
            const PopupMenuItem(
              value: 'pinned_messages',
              child: Row(
                children: [
                  HugeIcon(
                    icon: HugeIcons.strokeRoundedPin,
                    color: AppColors.textPrimary,
                    size: 20,
                  ),
                  SizedBox(width: 12),
                  Text('Pinned Messages'),
                ],
              ),
            ),
            const PopupMenuItem(
              value: 'mute',
              child: Row(
                children: [
                  HugeIcon(
                    icon: HugeIcons.strokeRoundedNotificationOff02,
                    color: AppColors.textPrimary,
                    size: 20,
                  ),
                  SizedBox(width: 12),
                  Text('Mute Notifications'),
                ],
              ),
            ),
            const PopupMenuDivider(),
            const PopupMenuItem(
              value: 'report',
              child: Row(
                children: [
                  HugeIcon(
                    icon: HugeIcons.strokeRoundedAlert01,
                    color: AppColors.error,
                    size: 20,
                  ),
                  SizedBox(width: 12),
                  Text(
                    'Report Group',
                    style: TextStyle(color: AppColors.error),
                  ),
                ],
              ),
            ),
            const PopupMenuItem(
              value: 'leave',
              child: Row(
                children: [
                  HugeIcon(
                    icon: HugeIcons.strokeRoundedLogout01,
                    color: AppColors.error,
                    size: 20,
                  ),
                  SizedBox(width: 12),
                  Text(
                    'Leave Group',
                    style: TextStyle(color: AppColors.error),
                  ),
                ],
              ),
            ),
          ],
        ),
      ],
      bottom: PreferredSize(
        preferredSize: const Size.fromHeight(1),
        child: Container(
          height: 1,
          color: AppColors.border,
        ),
      ),
    );
  }
}
