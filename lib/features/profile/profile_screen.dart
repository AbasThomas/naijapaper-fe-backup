import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:go_router/go_router.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:intl/intl.dart';
import 'package:lottie/lottie.dart';
import '../../core/theme/app_colors.dart';
import '../../shared/providers/auth_provider.dart';
import '../auth/domain/auth_user.dart';

// ── Mock fallback ─────────────────────────────────────────────────────────────
const _mockUser = AuthUser(
  id: 'mock-001',
  name: 'Demo Student',
  school: 'University of Lagos',
  state: 'Lagos',
  examTarget: 'JAMB',
  examDate: null,
  subscriptionStatus: 'FREE',
  xpTotal: 1240,
  streakCurrent: 5,
  languagePref: 'ENGLISH',
);

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authAsync = ref.watch(authStateProvider);
    final user = authAsync.maybeWhen(data: (u) => u, orElse: () => null) ?? _mockUser;
    final isMock = authAsync.maybeWhen(data: (u) => u == null, orElse: () => true);

    return _ProfileView(user: user, isMock: isMock);
  }
}

// ── Main View ─────────────────────────────────────────────────────────────────

class _ProfileView extends ConsumerWidget {
  final AuthUser user;
  final bool isMock;

  const _ProfileView({required this.user, required this.isMock});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: CustomScrollView(
        slivers: [
          _buildSliverHeader(context, ref),
          SliverToBoxAdapter(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (isMock) _buildOfflineBanner(),
                const SizedBox(height: 16),
                _buildStreakCard(context),
                const SizedBox(height: 16),
                _buildStatsGrid(context),
                const SizedBox(height: 24),
                _buildExamCountdown(context),
                _buildSectionLabel('Quick Actions'),
                _buildActivityGrid(context),
                const SizedBox(height: 24),
                _buildSectionLabel('Account & Settings'),
                _buildAccountCard(context, ref),
                const SizedBox(height: 32),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ── Sliver Header ───────────────────────────────────────────────────────────

  Widget _buildSliverHeader(BuildContext context, WidgetRef ref) {
    return SliverAppBar(
      expandedHeight: 200,
      pinned: true,
      stretch: true,
      backgroundColor: AppColors.primary,
      foregroundColor: Colors.white,
      actions: [
        IconButton(
          tooltip: 'Edit Profile',
          icon: const Icon(Icons.edit_outlined, color: Colors.white, size: 22),
          onPressed: () => context.go('/profile/edit'),
        ),
        IconButton(
          tooltip: 'Settings',
          icon: HugeIcon(
            icon: HugeIcons.strokeRoundedSettings01,
            color: Colors.white,
            size: 22,
          ),
          onPressed: () => context.go('/settings'),
        ),
        const SizedBox(width: 8),
      ],
      flexibleSpace: FlexibleSpaceBar(
        stretchModes: const [StretchMode.zoomBackground],
        background: _buildHeaderBackground(context, ref),
      ),
    );
  }

  Widget _buildHeaderBackground(BuildContext context, WidgetRef ref) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFF0F3D26), Color(0xFF1A7A4A), Color(0xFF25A863)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 48, 20, 16),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              Row(
                children: [
                  // Avatar
                  Container(
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.white, width: 3),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.3),
                          blurRadius: 16,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: CircleAvatar(
                      radius: 36,
                      backgroundColor: Colors.white.withOpacity(0.2),
                      backgroundImage: user.avatarUrl != null
                          ? NetworkImage(user.avatarUrl!)
                          : null,
                      child: user.avatarUrl == null
                          ? Text(
                              user.name.isNotEmpty
                                  ? user.name[0].toUpperCase()
                                  : '?',
                              style: const TextStyle(
                                fontSize: 28,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            )
                          : null,
                    ),
                  ),
                  const SizedBox(width: 16),
                  // Name + school
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          user.name,
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w800,
                            color: Colors.white,
                            height: 1.1,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        if (user.school != null && user.school!.isNotEmpty) ...[
                          const SizedBox(height: 4),
                          Text(
                            user.school!,
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors.white.withOpacity(0.75),
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                        const SizedBox(height: 8),
                        _SubscriptionBadge(status: user.subscriptionStatus),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ── Offline Banner ──────────────────────────────────────────────────────────

  Widget _buildOfflineBanner() {
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 16, 16, 0),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: AppColors.warningLight,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColors.warning.withOpacity(0.35)),
      ),
      child: Row(
        children: [
          Icon(Icons.wifi_off_rounded, size: 16, color: AppColors.warning),
          const SizedBox(width: 8),
          const Expanded(
            child: Text(
              'Demo mode — backend not connected',
              style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
            ),
          ),
        ],
      ),
    ).animate().fadeIn(duration: 300.ms);
  }

  // ── Streak Card ─────────────────────────────────────────────────────────────

  Widget _buildStreakCard(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [Color(0xFF1C1F2A), Color(0xFF2A2D3A)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.15),
              blurRadius: 20,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Row(
          children: [
            // Flame animation
            SizedBox(
              width: 72,
              height: 72,
              child: Lottie.asset(
                'assets/animations/streak.json',
                fit: BoxFit.contain,
                repeat: true,
                errorBuilder: (_, __, ___) => const Icon(
                  Icons.local_fire_department_rounded,
                  size: 56,
                  color: AppColors.warning,
                ),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(
                        '${user.streakCurrent}',
                        style: const TextStyle(
                          fontSize: 36,
                          fontWeight: FontWeight.w900,
                          color: Colors.white,
                          height: 1,
                        ),
                      ),
                      const SizedBox(width: 8),
                      const Text(
                        'Day Streak',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: AppColors.warning,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Keep it going! 🔥',
                    style: TextStyle(
                      fontSize: 13,
                      color: Colors.white.withOpacity(0.6),
                    ),
                  ),
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: AppColors.warning.withOpacity(0.15),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: AppColors.warning.withOpacity(0.3),
                ),
              ),
              child: Column(
                children: [
                  Icon(
                    Icons.emoji_events_rounded,
                    color: AppColors.warning,
                    size: 20,
                  ),
                  const SizedBox(height: 2),
                  const Text(
                    'Best: 12',
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      )
          .animate()
          .fadeIn(delay: 100.ms)
          .slideY(begin: 0.1, end: 0, duration: 350.ms),
    );
  }

  // ── Stats Grid ──────────────────────────────────────────────────────────────

  Widget _buildStatsGrid(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        children: [
          Expanded(
            child: _StatCard(
              value: _formatXp(user.xpTotal),
              label: 'Total XP',
              icon: Icons.bolt_rounded,
              color: AppColors.secondary,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: _StatCard(
              value: user.hasExamDate ? '${user.daysUntilExam}' : '—',
              label: 'Days to Exam',
              icon: Icons.event_rounded,
              color: AppColors.info,
            ),
          ),
        ],
      )
          .animate()
          .fadeIn(delay: 150.ms)
          .slideY(begin: 0.1, end: 0, duration: 350.ms),
    );
  }

  String _formatXp(int xp) {
    if (xp >= 1000) return '${(xp / 1000).toStringAsFixed(1)}k';
    return xp.toString();
  }

  // ── Exam Countdown ──────────────────────────────────────────────────────────

  Widget _buildExamCountdown(BuildContext context) {
    if (user.examTarget == null && user.examDate == null) {
      return const SizedBox.shrink();
    }

    final daysLeft = user.hasExamDate ? user.daysUntilExam : null;
    final examColor = user.examTarget != null
        ? AppColors.examColor(user.examTarget!)
        : AppColors.primary;

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
      child: Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: examColor.withOpacity(0.3), width: 1.5),
          boxShadow: [
            BoxShadow(
              color: examColor.withOpacity(0.08),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: examColor.withOpacity(0.12),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(Icons.school_rounded, color: examColor, size: 28),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    user.examTarget ?? 'Upcoming Exam',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: examColor,
                    ),
                  ),
                  if (user.examDate != null) ...[
                    const SizedBox(height: 3),
                    Text(
                      DateFormat('EEE, MMM d, yyyy').format(user.examDate!),
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            if (daysLeft != null)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                decoration: BoxDecoration(
                  color: examColor,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Column(
                  children: [
                    Text(
                      '$daysLeft',
                      style: const TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.w900,
                        color: Colors.white,
                        height: 1,
                      ),
                    ),
                    const Text(
                      'days',
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w600,
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
      )
          .animate()
          .fadeIn(delay: 200.ms)
          .slideY(begin: 0.1, end: 0, duration: 350.ms),
    );
  }

  // ── Section Label ───────────────────────────────────────────────────────────

  Widget _buildSectionLabel(String label) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
      child: Text(
        label,
        style: const TextStyle(
          fontSize: 15,
          fontWeight: FontWeight.w700,
          color: AppColors.textPrimary,
          letterSpacing: 0.2,
        ),
      ),
    );
  }

  // ── Activity Grid ───────────────────────────────────────────────────────────

  Widget _buildActivityGrid(BuildContext context) {
    final items = [
      _ActivityItem(
        label: 'Leaderboard',
        icon: HugeIcons.strokeRoundedRanking,
        color: AppColors.secondary,
        route: '/leaderboard',
      ),
      _ActivityItem(
        label: 'Achievements',
        icon: HugeIcons.strokeRoundedAward01,
        color: const Color(0xFF805AD5),
        route: '/achievements',
      ),
      _ActivityItem(
        label: 'Challenges',
        icon: HugeIcons.strokeRoundedTarget01,
        color: AppColors.warning,
        route: '/challenges',
      ),
      _ActivityItem(
        label: 'Tracker',
        icon: HugeIcons.strokeRoundedAnalytics01,
        color: AppColors.info,
        route: '/tracker',
      ),
    ];

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: GridView.count(
        crossAxisCount: 2,
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
        childAspectRatio: 1.5,
        children: items
            .asMap()
            .entries
            .map(
              (e) => _ActivityCard(item: e.value, onTap: () => context.go(e.value.route))
                  .animate()
                  .fadeIn(delay: (250 + e.key * 60).ms)
                  .scale(begin: const Offset(0.9, 0.9), end: const Offset(1, 1)),
            )
            .toList(),
      ),
    );
  }

  // ── Account Card ────────────────────────────────────────────────────────────

  Widget _buildAccountCard(BuildContext context, WidgetRef ref) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        children: [
          _buildAccountTile(
            icon: HugeIcons.strokeRoundedDiamond01,
            label: 'Subscription',
            subtitle: user.subscriptionStatus,
            color: AppColors.secondary,
            onTap: () => context.go('/subscription'),
          ),
          const SizedBox(height: 10),
          _buildAccountTile(
            icon: HugeIcons.strokeRoundedSettings01,
            label: 'Settings & Preferences',
            color: AppColors.textSecondary,
            onTap: () => context.go('/settings'),
          ),
          const SizedBox(height: 10),
          _buildAccountTile(
            icon: HugeIcons.strokeRoundedDownload01,
            label: 'Offline Content',
            color: AppColors.info,
            onTap: () => context.go('/settings/offline'),
          ),
          const SizedBox(height: 16),
          _buildLogoutButton(context, ref),
        ],
      )
          .animate()
          .fadeIn(delay: 450.ms)
          .slideY(begin: 0.1, end: 0, duration: 350.ms),
    );
  }

  Widget _buildAccountTile({
    required List<List<dynamic>> icon,
    required String label,
    String? subtitle,
    required Color color,
    required VoidCallback onTap,
  }) {
    return Material(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: AppColors.border),
          ),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: HugeIcon(icon: icon, color: color, size: 20),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      label,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    if (subtitle != null) ...[
                      const SizedBox(height: 2),
                      Text(
                        subtitle,
                        style: const TextStyle(
                          fontSize: 12,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              Icon(
                Icons.chevron_right_rounded,
                color: AppColors.textSecondary.withOpacity(0.5),
                size: 20,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildLogoutButton(BuildContext context, WidgetRef ref) {
    return SizedBox(
      width: double.infinity,
      child: OutlinedButton.icon(
        onPressed: () async {
          final confirmed = await showDialog<bool>(
            context: context,
            builder: (ctx) => AlertDialog(
              title: const Text('Log Out'),
              content: const Text('Are you sure you want to log out?'),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(ctx, false),
                  child: const Text('Cancel'),
                ),
                FilledButton(
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.error,
                  ),
                  onPressed: () => Navigator.pop(ctx, true),
                  child: const Text('Log Out'),
                ),
              ],
            ),
          );
          if (confirmed != true || !context.mounted) return;
          await ref.read(authStateProvider.notifier).logout();
          if (!context.mounted) return;
          context.go('/auth/login');
        },
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.error,
          side: const BorderSide(color: AppColors.error),
          padding: const EdgeInsets.symmetric(vertical: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
        icon: const Icon(Icons.logout_rounded, size: 18),
        label: const Text(
          'Log Out',
          style: TextStyle(fontWeight: FontWeight.w600),
        ),
      ),
    );
  }
}

// ── Sub-widgets ───────────────────────────────────────────────────────────────

class _StatCard extends StatelessWidget {
  final String value;
  final String label;
  final IconData icon;
  final Color color;

  const _StatCard({
    required this.value,
    required this.label,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 26),
          const SizedBox(height: 10),
          Text(
            value,
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.w900,
              color: color,
              height: 1,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: const TextStyle(
              fontSize: 11,
              color: AppColors.textSecondary,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}

class _ActivityItem {
  final String label;
  final List<List<dynamic>> icon;
  final Color color;
  final String route;

  const _ActivityItem({
    required this.label,
    required this.icon,
    required this.color,
    required this.route,
  });
}

class _ActivityCard extends StatelessWidget {
  final _ActivityItem item;
  final VoidCallback onTap;

  const _ActivityCard({required this.item, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.border),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: item.color.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: HugeIcon(icon: item.icon, color: item.color, size: 24),
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      item.label,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ),
                  Icon(
                    Icons.arrow_forward_rounded,
                    size: 16,
                    color: AppColors.textSecondary.withOpacity(0.5),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SubscriptionBadge extends StatelessWidget {
  final String status;
  const _SubscriptionBadge({required this.status});

  @override
  Widget build(BuildContext context) {
    final isPremium = status != 'FREE';
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: isPremium
            ? AppColors.secondary.withOpacity(0.2)
            : Colors.white.withOpacity(0.15),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: isPremium
              ? AppColors.secondary.withOpacity(0.6)
              : Colors.white.withOpacity(0.3),
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            isPremium ? Icons.workspace_premium_rounded : Icons.person_rounded,
            size: 12,
            color: isPremium ? AppColors.secondary : Colors.white,
          ),
          const SizedBox(width: 4),
          Text(
            status,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              color: isPremium ? AppColors.secondary : Colors.white,
              letterSpacing: 0.3,
            ),
          ),
        ],
      ),
    );
  }
}
