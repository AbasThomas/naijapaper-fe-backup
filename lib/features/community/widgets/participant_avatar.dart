import 'package:flutter/material.dart';
import 'package:hugeicons/hugeicons.dart';
import '../../../core/theme/app_colors.dart';
import '../models/live_room_models.dart';

class ParticipantAvatar extends StatelessWidget {
  final RoomParticipant participant;
  final double size;
  final bool showName;

  const ParticipantAvatar({
    super.key,
    required this.participant,
    this.size = 64,
    this.showName = true,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Stack(
          children: [
            // Avatar
            Container(
              width: size,
              height: size,
              decoration: BoxDecoration(
                color: _getRoleColor().withOpacity(0.1),
                shape: BoxShape.circle,
                border: Border.all(
                  color: participant.isSpeaking
                      ? AppColors.success
                      : _getRoleColor().withOpacity(0.3),
                  width: participant.isSpeaking ? 3 : 2,
                ),
              ),
              child: Center(
                child: Text(
                  participant.userAvatar,
                  style: TextStyle(fontSize: size * 0.5),
                ),
              ),
            ),

            // Role badge
            if (participant.role == ParticipantRole.host ||
                participant.role == ParticipantRole.coHost)
              Positioned(
                top: 0,
                right: 0,
                child: Container(
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    color: _getRoleColor(),
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: AppColors.surface,
                      width: 2,
                    ),
                  ),
                  child: HugeIcon(
                    icon: participant.role == ParticipantRole.host
                        ? HugeIcons.strokeRoundedCrown
                        : HugeIcons.strokeRoundedStar,
                    color: AppColors.textOnPrimary,
                    size: size * 0.2,
                  ),
                ),
              ),

            // Muted indicator
            if (participant.isMuted &&
                (participant.role == ParticipantRole.speaker ||
                    participant.role == ParticipantRole.host))
              Positioned(
                bottom: 0,
                right: 0,
                child: Container(
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    color: AppColors.error,
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: AppColors.surface,
                      width: 2,
                    ),
                  ),
                  child: HugeIcon(
                    icon: HugeIcons.strokeRoundedMicOff01,
                    color: AppColors.textOnPrimary,
                    size: size * 0.2,
                  ),
                ),
              ),

            // Hand raised indicator
            if (participant.isHandRaised)
              Positioned(
                bottom: 0,
                left: 0,
                child: Container(
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    color: AppColors.secondary,
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: AppColors.surface,
                      width: 2,
                    ),
                  ),
                  child: HugeIcon(
                    icon: HugeIcons.strokeRoundedTouchInteraction02,
                    color: AppColors.textOnPrimary,
                    size: size * 0.2,
                  ),
                ),
              ),
          ],
        ),

        // Name
        if (showName) ...[
          const SizedBox(height: 6),
          SizedBox(
            width: size + 10,
            child: Text(
              participant.userName,
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary,
              ),
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ],
    );
  }

  Color _getRoleColor() {
    switch (participant.role) {
      case ParticipantRole.host:
        return AppColors.secondary;
      case ParticipantRole.coHost:
        return AppColors.primary;
      case ParticipantRole.speaker:
        return AppColors.info;
      case ParticipantRole.listener:
        return AppColors.textSecondary;
    }
  }
}
