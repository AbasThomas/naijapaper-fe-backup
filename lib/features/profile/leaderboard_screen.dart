import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../core/theme/app_colors.dart';
import '../../shared/widgets/shimmer_loader.dart';
import '../../core/services/api_providers.dart';

// ── Leaderboard User Model ────────────────────────────────────────────────────

class LeaderboardUser {
  final String id;
  final String name;
  final String? avatar;
  final int xp;
  final int rank;
  final int level;
  final bool isCurrentUser;
  final String? school;

  LeaderboardUser({
    required this.id,
    required this.name,
    this.avatar,
    required this.xp,
    required this.rank,
    required this.level,
    this.isCurrentUser = false,
    this.school,
  });
}

// ── Provider ──────────────────────────────────────────────────────────────────

final leaderboardProvider = FutureProvider.family<List<LeaderboardUser>, String>(
  (ref, scope) async {
    await Future.delayed(const Duration(milliseconds: 800));
    return _getMockLeaderboard(scope);
  },
);

// ── Screen ────────────────────────────────────────────────────────────────────

class LeaderboardScreen extends ConsumerStatefulWidget {
  const LeaderboardScreen({super.key});

  @override
  ConsumerState<LeaderboardScreen> createState() => _LeaderboardScreenState();
}

class _LeaderboardScreenState extends ConsumerState<LeaderboardScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  String _selectedScope = 'global';
  String _selectedTimeframe = 'week';

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _tabController.addListener(() {
      if (_tabController.indexIsChanging) return;
      setState(() {
        _selectedScope = ['global', 'friends', 'school'][_tabController.index];
      });
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final leaderboardAsync = ref.watch(leaderboardProvider(_selectedScope));

    return Scaffold(
      backgroundColor: AppColors.background,
      body: CustomScrollView(
        slivers: [
          // Modern Compact App Bar
          SliverAppBar(
            expandedHeight: 140,
            floating: false,
            pinned: true,
            elevation: 0,
            backgroundColor: AppColors.surface,
            surfaceTintColor: Colors.transparent,
            leading: Padding(
              padding: const EdgeInsets.only(left: 8),
              child: IconButton(
                icon: const HugeIcon(
                  icon: HugeIcons.strokeRoundedArrowLeft01,
                  color: AppColors.textPrimary,
                  size: 24,
                ),
                onPressed: () => Navigator.of(context).pop(),
              ),
            ),
            actions: [
              // Search button
              IconButton(
                icon: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: AppColors.background,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: AppColors.border, width: 1.5),
                  ),
                  child: const HugeIcon(
                    icon: HugeIcons.strokeRoundedSearch01,
                    color: AppColors.textPrimary,
                    size: 18,
                  ),
                ),
                onPressed: () => _showSearchDialog(),
              ),
              // Filter button
              Container(
                margin: const EdgeInsets.only(right: 16, left: 8),
                decoration: BoxDecoration(
                  color: AppColors.background,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: AppColors.border, width: 1.5),
                ),
                child: PopupMenuButton<String>(
                  icon: const HugeIcon(
                    icon: HugeIcons.strokeRoundedFilterHorizontal,
                    color: AppColors.textPrimary,
                    size: 18,
                  ),
                  initialValue: _selectedTimeframe,
                  offset: const Offset(0, 8),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  onSelected: (value) {
                    setState(() => _selectedTimeframe = value);
                    ref.invalidate(leaderboardProvider);
                  },
                  itemBuilder: (context) => [
                    const PopupMenuItem(value: 'week', child: Text('This Week')),
                    const PopupMenuItem(value: 'month', child: Text('This Month')),
                    const PopupMenuItem(value: 'all', child: Text('All Time')),
                  ],
                ),
              ),
            ],
            flexibleSpace: FlexibleSpaceBar(
              background: Container(
                decoration: const BoxDecoration(
                  color: AppColors.surface,
                  border: Border(
                    bottom: BorderSide(color: AppColors.border, width: 1),
                  ),
                ),
                child: SafeArea(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                color: AppColors.primary,
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: const HugeIcon(
                                icon: HugeIcons.strokeRoundedRanking,
                                size: 24,
                                color: Colors.white,
                              ),
                            ),
                            const SizedBox(width: 12),
                            const Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Leaderboard',
                                    style: TextStyle(
                                      fontSize: 24,
                                      fontWeight: FontWeight.w900,
                                      color: AppColors.textPrimary,
                                      letterSpacing: -0.8,
                                      height: 1,
                                    ),
                                  ),
                                  SizedBox(height: 2),
                                  Text(
                                    'Compete with top students',
                                    style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600,
                                      color: AppColors.textSecondary,
                                    ),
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
          ),

          // Tab Bar
          SliverPersistentHeader(
            pinned: true,
            delegate: _StickyTabBarDelegate(
              TabBar(
                controller: _tabController,
                indicatorColor: AppColors.primary,
                indicatorWeight: 3,
                indicatorSize: TabBarIndicatorSize.label,
                labelColor: AppColors.primary,
                unselectedLabelColor: AppColors.textSecondary,
                labelStyle: const TextStyle(
                  fontWeight: FontWeight.w800,
                  fontSize: 14,
                  letterSpacing: -0.3,
                ),
                unselectedLabelStyle: const TextStyle(
                  fontWeight: FontWeight.w600,
                  fontSize: 14,
                ),
                tabs: const [
                  Tab(text: 'Global'),
                  Tab(text: 'Friends'),
                  Tab(text: 'School'),
                ],
              ),
            ),
          ),

          // Content
          leaderboardAsync.when(
            data: (users) => _buildLeaderboardContent(users),
            loading: () => SliverToBoxAdapter(child: _buildLoadingState()),
            error: (error, stack) => SliverToBoxAdapter(child: _buildErrorState(error)),
          ),
        ],
      ),
    );
  }

  String _getTimeframeText() {
    switch (_selectedTimeframe) {
      case 'week':
        return 'This Week';
      case 'month':
        return 'This Month';
      case 'all':
        return 'All Time';
      default:
        return 'This Week';
    }
  }

  // ── Build Leaderboard Content ─────────────────────────────────────────────

  Widget _buildLeaderboardContent(List<LeaderboardUser> users) {
    if (users.isEmpty) {
      return SliverToBoxAdapter(child: _buildEmptyState());
    }

    final topThree = users.take(3).toList();
    final remaining = users.skip(3).toList();
    final currentUser = users.firstWhere((u) => u.isCurrentUser, orElse: () => users.first);

    return SliverList(
      delegate: SliverChildListDelegate([
        // Stats Card (if current user is not in top 3)
        if (currentUser.rank > 3)
          _buildStatsCard(currentUser)
              .animate()
              .fadeIn(duration: 300.ms)
              .slideY(begin: -0.05, end: 0, duration: 300.ms),

        // Podium
        _buildModernPodium(topThree)
            .animate()
            .fadeIn(duration: 400.ms, delay: 100.ms)
            .scale(begin: const Offset(0.95, 0.95), end: const Offset(1, 1), duration: 400.ms),

        // Section header
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 20, 16, 12),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: AppColors.primary.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: const HugeIcon(
                  icon: HugeIcons.strokeRoundedUserMultiple,
                  color: AppColors.primary,
                  size: 16,
                ),
              ),
              const SizedBox(width: 10),
              const Text(
                'All Rankings',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                  color: AppColors.textPrimary,
                  letterSpacing: -0.4,
                ),
              ),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: AppColors.textSecondary.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  '${users.length} students',
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textSecondary,
                  ),
                ),
              ),
            ],
          ),
        ),

        // Remaining users
        ...remaining.asMap().entries.map((entry) {
          return Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
            child: _buildModernLeaderboardItem(entry.value)
                .animate()
                .fadeIn(delay: (200 + entry.key * 30).ms)
                .slideX(begin: 0.05, end: 0, duration: 300.ms),
          );
        }).toList(),

        const SizedBox(height: 32),
      ]),
    );
  }

  // ── Stats Card ────────────────────────────────────────────────────────────

  Widget _buildStatsCard(LeaderboardUser user) {
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 16, 16, 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.primary, width: 2),
      ),
      child: Row(
        children: [
          // Avatar
          Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: AppColors.primary, width: 2.5),
              color: AppColors.background,
            ),
            child: ClipOval(
              child: user.avatar != null
                  ? CachedNetworkImage(
                      imageUrl: user.avatar!,
                      fit: BoxFit.cover,
                      placeholder: (context, url) => _buildAvatarPlaceholder(user.name, AppColors.primary),
                      errorWidget: (context, url, error) => _buildAvatarPlaceholder(user.name, AppColors.primary),
                    )
                  : _buildAvatarPlaceholder(user.name, AppColors.primary),
            ),
          ),

          const SizedBox(width: 14),

          // Info
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                      decoration: BoxDecoration(
                        color: AppColors.primary,
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: const Text(
                        'YOU',
                        style: TextStyle(
                          fontSize: 9,
                          color: Colors.white,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 0.5,
                        ),
                      ),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      user.name,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                        color: AppColors.textPrimary,
                        letterSpacing: -0.3,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                      decoration: BoxDecoration(
                        color: AppColors.textSecondary.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(4),
                        border: Border.all(
                          color: AppColors.textSecondary.withOpacity(0.2),
                        ),
                      ),
                      child: Text(
                        'Lv ${user.level}',
                        style: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    const HugeIcon(
                      icon: HugeIcons.strokeRoundedFlashOff,
                      size: 12,
                      color: AppColors.warning,
                    ),
                    const SizedBox(width: 5),
                    Text(
                      '${user.xp} XP',
                      style: const TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          // Rank
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              color: AppColors.primary,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Column(
              children: [
                Text(
                  '#${user.rank}',
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w900,
                    color: Colors.white,
                    height: 1,
                    letterSpacing: -0.8,
                  ),
                ),
                const SizedBox(height: 2),
                const Text(
                  'RANK',
                  style: TextStyle(
                    fontSize: 8,
                    color: Colors.white70,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.5,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ── Modern Podium ─────────────────────────────────────────────────────────

  Widget _buildModernPodium(List<LeaderboardUser> topThree) {
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 16, 16, 12),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border, width: 1.5),
      ),
      child: Column(
        children: [
          // Header
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppColors.rankGold.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const HugeIcon(
                  icon: HugeIcons.strokeRoundedAward01,
                  color: AppColors.rankGold,
                  size: 18,
                ),
              ),
              const SizedBox(width: 10),
              const Text(
                'Top 3 Leaders',
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w800,
                  color: AppColors.textPrimary,
                  letterSpacing: -0.3,
                ),
              ),
            ],
          ),

          const SizedBox(height: 24),

          // Podium Display
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              // 2nd Place
              if (topThree.length > 1)
                Expanded(child: _buildModernPodiumPlace(topThree[1], 2)),
              
              const SizedBox(width: 12),
              
              // 1st Place
              if (topThree.isNotEmpty)
                Expanded(child: _buildModernPodiumPlace(topThree[0], 1)),
              
              const SizedBox(width: 12),
              
              // 3rd Place
              if (topThree.length > 2)
                Expanded(child: _buildModernPodiumPlace(topThree[2], 3)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildModernPodiumPlace(LeaderboardUser user, int place) {
    final colors = {
      1: AppColors.rankGold,
      2: AppColors.rankSilver,
      3: AppColors.rankBronze,
    };
    final color = colors[place]!;
    final heights = {1: 120.0, 2: 95.0, 3: 80.0};
    final avatarSizes = {1: 70.0, 2: 60.0, 3: 60.0};
    final isFirst = place == 1;

    return Column(
      children: [
        // Avatar with rank badge
        Stack(
          clipBehavior: Clip.none,
          alignment: Alignment.center,
          children: [
            // Avatar
            Container(
              width: avatarSizes[place],
              height: avatarSizes[place],
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: color, width: 3),
                color: AppColors.background,
              ),
              child: ClipOval(
                child: user.avatar != null
                    ? CachedNetworkImage(
                        imageUrl: user.avatar!,
                        fit: BoxFit.cover,
                        placeholder: (context, url) => _buildAvatarPlaceholder(user.name, color),
                        errorWidget: (context, url, error) => _buildAvatarPlaceholder(user.name, color),
                      )
                    : _buildAvatarPlaceholder(user.name, color),
              ),
            ),
            
            // Rank Badge
            Positioned(
              top: -6,
              child: Container(
                padding: EdgeInsets.symmetric(
                  horizontal: isFirst ? 10 : 8,
                  vertical: isFirst ? 5 : 4,
                ),
                decoration: BoxDecoration(
                  color: color,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    HugeIcon(
                      icon: place == 1
                          ? HugeIcons.strokeRoundedCrown
                          : HugeIcons.strokeRoundedAward01,
                      size: isFirst ? 12 : 10,
                      color: Colors.white,
                    ),
                    const SizedBox(width: 3),
                    Text(
                      '$place',
                      style: TextStyle(
                        fontSize: isFirst ? 12 : 11,
                        fontWeight: FontWeight.w900,
                        color: Colors.white,
                        height: 1,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),

        const SizedBox(height: 10),

        // Name
        Text(
          user.name,
          textAlign: TextAlign.center,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            fontSize: isFirst ? 14 : 13,
            fontWeight: FontWeight.w700,
            color: AppColors.textPrimary,
            letterSpacing: -0.2,
          ),
        ),

        const SizedBox(height: 5),

        // Level badge
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
          decoration: BoxDecoration(
            color: AppColors.textSecondary.withOpacity(0.08),
            borderRadius: BorderRadius.circular(5),
            border: Border.all(
              color: AppColors.textSecondary.withOpacity(0.15),
            ),
          ),
          child: Text(
            'Lv ${user.level}',
            style: const TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w700,
              color: AppColors.textSecondary,
            ),
          ),
        ),

        const SizedBox(height: 10),

        // XP Display
        Container(
          padding: EdgeInsets.symmetric(
            horizontal: isFirst ? 12 : 10,
            vertical: isFirst ? 8 : 7,
          ),
          decoration: BoxDecoration(
            color: color.withOpacity(0.1),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: color, width: 1.5),
          ),
          child: Column(
            children: [
              Text(
                '${user.xp}',
                style: TextStyle(
                  fontSize: isFirst ? 16 : 14,
                  fontWeight: FontWeight.w900,
                  color: color,
                  letterSpacing: -0.4,
                  height: 1,
                ),
              ),
              const SizedBox(height: 1),
              Text(
                'XP',
                style: TextStyle(
                  fontSize: 9,
                  fontWeight: FontWeight.w800,
                  color: color.withOpacity(0.7),
                  letterSpacing: 0.2,
                ),
              ),
            ],
          ),
        ),

        const SizedBox(height: 12),

        // Podium Base
        ClipRRect(
          borderRadius: const BorderRadius.vertical(top: Radius.circular(10)),
          child: Container(
            height: heights[place],
            decoration: BoxDecoration(
              color: color.withOpacity(0.08),
            ),
            child: Column(
              children: [
                // Top accent bar
                Container(
                  height: 2.5,
                  color: color,
                ),
                // Icon
                Expanded(
                  child: Center(
                    child: HugeIcon(
                      icon: place == 1
                          ? HugeIcons.strokeRoundedRanking
                          : HugeIcons.strokeRoundedAward01,
                      color: color.withOpacity(0.15),
                      size: isFirst ? 36 : 28,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  // ── Old Podium (Unused) ───────────────────────────────────────────────────

  Widget _buildPodium(List<LeaderboardUser> topThree) {
    return Container(
      margin: const EdgeInsets.fromLTRB(20, 20, 20, 12),
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border, width: 1.5),
      ),
      child: Column(
        children: [
          // Top 3 Header
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppColors.secondary.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const HugeIcon(
                  icon: HugeIcons.strokeRoundedAward01,
                  color: AppColors.secondary,
                  size: 20,
                ),
              ),
              const SizedBox(width: 12),
              const Text(
                'Top 3 Leaders',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                  color: AppColors.textPrimary,
                  letterSpacing: -0.3,
                ),
              ),
            ],
          ),

          const SizedBox(height: 28),

          // Podium Display
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              // 2nd Place
              if (topThree.length > 1)
                Expanded(child: _buildPodiumPlace(topThree[1], 2)),
              
              const SizedBox(width: 16),
              
              // 1st Place
              if (topThree.isNotEmpty)
                Expanded(child: _buildPodiumPlace(topThree[0], 1)),
              
              const SizedBox(width: 16),
              
              // 3rd Place
              if (topThree.length > 2)
                Expanded(child: _buildPodiumPlace(topThree[2], 3)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildPodiumPlace(LeaderboardUser user, int place) {
    final colors = {
      1: AppColors.rankGold,
      2: AppColors.rankSilver,
      3: AppColors.rankBronze,
    };
    final color = colors[place]!;
    final heights = {1: 140.0, 2: 110.0, 3: 90.0};
    final avatarSizes = {1: 80.0, 2: 68.0, 3: 68.0};
    final isFirst = place == 1;

    return Column(
      children: [
        // Avatar with rank badge
        Stack(
          clipBehavior: Clip.none,
          alignment: Alignment.center,
          children: [
            // Avatar
            Container(
              width: avatarSizes[place],
              height: avatarSizes[place],
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: color,
                  width: 3.5,
                ),
                color: AppColors.background,
              ),
              child: ClipOval(
                child: user.avatar != null
                    ? CachedNetworkImage(
                        imageUrl: user.avatar!,
                        fit: BoxFit.cover,
                        placeholder: (context, url) => _buildAvatarPlaceholder(user.name, color),
                        errorWidget: (context, url, error) => _buildAvatarPlaceholder(user.name, color),
                      )
                    : _buildAvatarPlaceholder(user.name, color),
              ),
            ),
            
            // Rank Badge
            Positioned(
              top: -8,
              child: Container(
                padding: EdgeInsets.symmetric(
                  horizontal: isFirst ? 12 : 10,
                  vertical: isFirst ? 6 : 5,
                ),
                decoration: BoxDecoration(
                  color: color,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    HugeIcon(
                      icon: place == 1
                          ? HugeIcons.strokeRoundedCrown
                          : HugeIcons.strokeRoundedAward01,
                      size: isFirst ? 14 : 12,
                      color: Colors.white,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      '$place',
                      style: TextStyle(
                        fontSize: isFirst ? 13 : 12,
                        fontWeight: FontWeight.w900,
                        color: Colors.white,
                        height: 1,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),

        const SizedBox(height: 12),

        // Name
        Text(
          user.name,
          textAlign: TextAlign.center,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            fontSize: isFirst ? 15 : 14,
            fontWeight: FontWeight.w700,
            color: AppColors.textPrimary,
            letterSpacing: -0.3,
          ),
        ),

        const SizedBox(height: 6),

        // Level badge
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
          decoration: BoxDecoration(
            color: AppColors.textSecondary.withOpacity(0.08),
            borderRadius: BorderRadius.circular(6),
            border: Border.all(
              color: AppColors.textSecondary.withOpacity(0.15),
            ),
          ),
          child: Text(
            'Lv ${user.level}',
            style: const TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              color: AppColors.textSecondary,
            ),
          ),
        ),

        const SizedBox(height: 12),

        // XP Display
        Container(
          padding: EdgeInsets.symmetric(
            horizontal: isFirst ? 14 : 12,
            vertical: isFirst ? 10 : 8,
          ),
          decoration: BoxDecoration(
            color: color.withOpacity(0.1),
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: color, width: 2),
          ),
          child: Column(
            children: [
              Text(
                '${user.xp}',
                style: TextStyle(
                  fontSize: isFirst ? 18 : 16,
                  fontWeight: FontWeight.w900,
                  color: color,
                  letterSpacing: -0.5,
                  height: 1,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                'XP',
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w800,
                  color: color.withOpacity(0.7),
                  letterSpacing: 0.3,
                ),
              ),
            ],
          ),
        ),

        const SizedBox(height: 16),

        // Podium Base
        ClipRRect(
          borderRadius: const BorderRadius.vertical(top: Radius.circular(12)),
          child: Container(
            height: heights[place],
            decoration: BoxDecoration(
              color: color.withOpacity(0.08),
            ),
            child: Column(
              children: [
                // Top accent bar
                Container(
                  height: 3,
                  color: color,
                ),
                // Icon
                Expanded(
                  child: Center(
                    child: HugeIcon(
                      icon: place == 1
                          ? HugeIcons.strokeRoundedRanking
                          : HugeIcons.strokeRoundedAward01,
                      color: color.withOpacity(0.2),
                      size: isFirst ? 40 : 32,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  // ── Current User Card ─────────────────────────────────────────────────────

  Widget _buildCurrentUserCard(LeaderboardUser user) {
    return Container(
      margin: const EdgeInsets.fromLTRB(20, 12, 20, 16),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.primary.withOpacity(0.06),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: AppColors.primary,
          width: 2,
        ),
      ),
      child: Row(
        children: [
          // Avatar
          Container(
            width: 60,
            height: 60,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: AppColors.primary, width: 3),
              color: AppColors.background,
            ),
            child: ClipOval(
              child: user.avatar != null
                  ? CachedNetworkImage(
                      imageUrl: user.avatar!,
                      fit: BoxFit.cover,
                      placeholder: (context, url) => _buildAvatarPlaceholder(user.name, AppColors.primary),
                      errorWidget: (context, url, error) => _buildAvatarPlaceholder(user.name, AppColors.primary),
                    )
                  : _buildAvatarPlaceholder(user.name, AppColors.primary),
            ),
          ),

          const SizedBox(width: 16),

          // Info
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: AppColors.primary,
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: const Text(
                    'YOUR RANK',
                    style: TextStyle(
                      fontSize: 9,
                      color: Colors.white,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 0.5,
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  user.name,
                  style: const TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w800,
                    color: AppColors.textPrimary,
                    letterSpacing: -0.4,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 4),
                Text(
                  'Level ${user.level} • ${user.xp} XP',
                  style: const TextStyle(
                    fontSize: 13,
                    color: AppColors.textSecondary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),

          // Rank badge
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: AppColors.primary,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              children: [
                Text(
                  '#${user.rank}',
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w900,
                    color: Colors.white,
                    height: 1,
                    letterSpacing: -0.8,
                  ),
                ),
                const SizedBox(height: 2),
                const Text(
                  'RANK',
                  style: TextStyle(
                    fontSize: 8,
                    color: Colors.white70,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.5,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ── Modern Leaderboard Item ───────────────────────────────────────────────

  Widget _buildModernLeaderboardItem(LeaderboardUser user) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: user.isCurrentUser
            ? AppColors.primary.withOpacity(0.06)
            : AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: user.isCurrentUser
              ? AppColors.primary
              : AppColors.border,
          width: user.isCurrentUser ? 2 : 1.5,
        ),
      ),
      child: Row(
        children: [
          // Rank
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: user.isCurrentUser
                  ? AppColors.primary.withOpacity(0.12)
                  : AppColors.background,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(
                color: user.isCurrentUser
                    ? AppColors.primary
                    : AppColors.border,
                width: 1.5,
              ),
            ),
            child: Center(
              child: Text(
                '${user.rank}',
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w900,
                  color: user.isCurrentUser
                      ? AppColors.primary
                      : AppColors.textSecondary,
                  letterSpacing: -0.4,
                ),
              ),
            ),
          ),

          const SizedBox(width: 12),

          // Avatar
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(
                color: user.isCurrentUser
                    ? AppColors.primary
                    : AppColors.border,
                width: 2,
              ),
              color: AppColors.background,
            ),
            child: ClipOval(
              child: user.avatar != null
                  ? CachedNetworkImage(
                      imageUrl: user.avatar!,
                      fit: BoxFit.cover,
                      placeholder: (context, url) => _buildAvatarPlaceholder(user.name, AppColors.primary),
                      errorWidget: (context, url, error) => _buildAvatarPlaceholder(user.name, AppColors.primary),
                    )
                  : _buildAvatarPlaceholder(user.name, AppColors.primary),
            ),
          ),

          const SizedBox(width: 12),

          // Name and info
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    if (user.isCurrentUser) ...[
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
                        decoration: BoxDecoration(
                          color: AppColors.primary,
                          borderRadius: BorderRadius.circular(3),
                        ),
                        child: const Text(
                          'YOU',
                          style: TextStyle(
                            fontSize: 8,
                            color: Colors.white,
                            fontWeight: FontWeight.w900,
                            letterSpacing: 0.3,
                          ),
                        ),
                      ),
                      const SizedBox(width: 6),
                    ],
                    Flexible(
                      child: Text(
                        user.name,
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: user.isCurrentUser ? FontWeight.w800 : FontWeight.w700,
                          color: AppColors.textPrimary,
                          letterSpacing: -0.2,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 5),
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                      decoration: BoxDecoration(
                        color: AppColors.textSecondary.withOpacity(0.08),
                        borderRadius: BorderRadius.circular(4),
                        border: Border.all(
                          color: AppColors.textSecondary.withOpacity(0.15),
                        ),
                      ),
                      child: Text(
                        'Lv ${user.level}',
                        style: const TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ),
                    if (user.school != null) ...[
                      const SizedBox(width: 6),
                      const HugeIcon(
                        icon: HugeIcons.strokeRoundedSchool,
                        size: 10,
                        color: AppColors.textSecondary,
                      ),
                      const SizedBox(width: 3),
                      Flexible(
                        child: Text(
                          user.school!,
                          style: const TextStyle(
                            fontSize: 11,
                            color: AppColors.textSecondary,
                            fontWeight: FontWeight.w500,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ],
                ),
              ],
            ),
          ),

          const SizedBox(width: 10),

          // XP
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: user.isCurrentUser
                  ? AppColors.primary.withOpacity(0.12)
                  : AppColors.background,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(
                color: user.isCurrentUser
                    ? AppColors.primary
                    : AppColors.border,
                width: 1.5,
              ),
            ),
            child: Column(
              children: [
                Text(
                  '${user.xp}',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w900,
                    color: user.isCurrentUser 
                        ? AppColors.primary 
                        : AppColors.textPrimary,
                    letterSpacing: -0.4,
                  ),
                ),
                const SizedBox(height: 1),
                const Text(
                  'XP',
                  style: TextStyle(
                    fontSize: 8,
                    color: AppColors.textSecondary,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.2,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ── Old Leaderboard Item (Unused) ─────────────────────────────────────────

  Widget _buildLeaderboardItem(LeaderboardUser user) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: user.isCurrentUser
            ? AppColors.primary.withOpacity(0.06)
            : AppColors.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: user.isCurrentUser
              ? AppColors.primary
              : AppColors.border,
          width: user.isCurrentUser ? 2 : 1.5,
        ),
      ),
      child: Row(
        children: [
          // Rank
          SizedBox(
            width: 38,
            child: Text(
              '#${user.rank}',
              style: TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w900,
                color: user.isCurrentUser
                    ? AppColors.primary
                    : AppColors.textSecondary,
                letterSpacing: -0.5,
              ),
            ),
          ),

          const SizedBox(width: 12),

          // Avatar
          Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(
                color: user.isCurrentUser
                    ? AppColors.primary
                    : AppColors.border,
                width: 2.5,
              ),
              color: AppColors.background,
            ),
            child: ClipOval(
              child: user.avatar != null
                  ? CachedNetworkImage(
                      imageUrl: user.avatar!,
                      fit: BoxFit.cover,
                      placeholder: (context, url) => _buildAvatarPlaceholder(user.name, AppColors.primary),
                      errorWidget: (context, url, error) => _buildAvatarPlaceholder(user.name, AppColors.primary),
                    )
                  : _buildAvatarPlaceholder(user.name, AppColors.primary),
            ),
          ),

          const SizedBox(width: 14),

          // Name and info
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  user.name,
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: user.isCurrentUser ? FontWeight.w800 : FontWeight.w700,
                    color: AppColors.textPrimary,
                    letterSpacing: -0.3,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 5),
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: AppColors.textSecondary.withOpacity(0.08),
                        borderRadius: BorderRadius.circular(6),
                        border: Border.all(
                          color: AppColors.textSecondary.withOpacity(0.15),
                        ),
                      ),
                      child: Text(
                        'Lv ${user.level}',
                        style: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ),
                    if (user.school != null) ...[
                      const SizedBox(width: 8),
                      Flexible(
                        child: Text(
                          user.school!,
                          style: const TextStyle(
                            fontSize: 12,
                            color: AppColors.textSecondary,
                            fontWeight: FontWeight.w500,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ],
                ),
              ],
            ),
          ),

          const SizedBox(width: 12),

          // XP
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              color: user.isCurrentUser
                  ? AppColors.primary.withOpacity(0.12)
                  : AppColors.background,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(
                color: user.isCurrentUser
                    ? AppColors.primary
                    : AppColors.border,
                width: 1.5,
              ),
            ),
            child: Column(
              children: [
                Text(
                  '${user.xp}',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w900,
                    color: user.isCurrentUser 
                        ? AppColors.primary 
                        : AppColors.textPrimary,
                    letterSpacing: -0.5,
                  ),
                ),
                const SizedBox(height: 1),
                const Text(
                  'XP',
                  style: TextStyle(
                    fontSize: 9,
                    color: AppColors.textSecondary,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.3,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ── Helper Widgets ────────────────────────────────────────────────────────

  Widget _buildAvatarPlaceholder(String name, Color color) {
    return Container(
      color: color.withOpacity(0.12),
      child: Center(
        child: Text(
          name.isNotEmpty ? name[0].toUpperCase() : '?',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w900,
            color: color,
            letterSpacing: -0.5,
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(40),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(28),
              decoration: BoxDecoration(
                color: AppColors.textSecondary.withOpacity(0.08),
                shape: BoxShape.circle,
                border: Border.all(
                  color: AppColors.border,
                  width: 2,
                ),
              ),
              child: const HugeIcon(
                icon: HugeIcons.strokeRoundedRanking,
                size: 56,
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: 24),
            const Text(
              'No rankings yet',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w800,
                color: AppColors.textPrimary,
                letterSpacing: -0.4,
              ),
            ),
            const SizedBox(height: 10),
            Text(
              _selectedScope == 'friends'
                  ? 'Add friends to see their rankings'
                  : _selectedScope == 'school'
                      ? 'No students from your school yet'
                      : 'Complete exams to appear on the leaderboard',
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 14,
                color: AppColors.textSecondary,
                fontWeight: FontWeight.w500,
                height: 1.5,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLoadingState() {
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        children: [
          ShimmerLoader(
            width: double.infinity,
            height: 280,
            borderRadius: BorderRadius.circular(16),
          ),
          const SizedBox(height: 16),
          ShimmerLoader(
            width: double.infinity,
            height: 90,
            borderRadius: BorderRadius.circular(16),
          ),
          const SizedBox(height: 12),
          ...List.generate(
            5,
            (index) => Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: ShimmerLoader(
                width: double.infinity,
                height: 76,
                borderRadius: BorderRadius.circular(14),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildErrorState(Object error) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(40),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: AppColors.error.withOpacity(0.08),
                shape: BoxShape.circle,
                border: Border.all(
                  color: AppColors.error,
                  width: 2,
                ),
              ),
              child: const HugeIcon(
                icon: HugeIcons.strokeRoundedAlert02,
                size: 48,
                color: AppColors.error,
              ),
            ),
            const SizedBox(height: 20),
            const Text(
              'Failed to load leaderboard',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w800,
                color: AppColors.textPrimary,
                letterSpacing: -0.3,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Please check your connection and try again',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 14,
                color: AppColors.textSecondary,
                fontWeight: FontWeight.w500,
                height: 1.5,
              ),
            ),
            const SizedBox(height: 24),
            FilledButton.icon(
              onPressed: () => ref.invalidate(leaderboardProvider),
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.primary,
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              icon: const HugeIcon(
                icon: HugeIcons.strokeRoundedRefresh, 
                size: 18,
              ),
              label: const Text(
                'Retry',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ── Search Dialog ─────────────────────────────────────────────────────────

  Future<void> _showSearchDialog() async {
    final searchController = TextEditingController();
    
    await showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Search Leaderboard'),
        content: TextField(
          controller: searchController,
          decoration: const InputDecoration(
            labelText: 'Enter name',
            border: OutlineInputBorder(),
            prefixIcon: Icon(Icons.search),
          ),
          autofocus: true,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              final query = searchController.text.trim();
              if (query.isEmpty) return;

              Navigator.pop(context);

              try {
                final leaderboardApi = ref.read(leaderboardApiProvider);
                final results = await leaderboardApi.searchLeaderboard(query);

                if (!mounted) return;

                if (results.isEmpty) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('No users found')),
                  );
                } else {
                  // Show results in a bottom sheet
                  showModalBottomSheet(
                    context: context,
                    builder: (context) => Container(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Search Results',
                            style: Theme.of(context).textTheme.titleLarge,
                          ),
                          const SizedBox(height: 16),
                          ...results.map((entry) => ListTile(
                            leading: CircleAvatar(
                              child: Text(entry.name[0].toUpperCase()),
                            ),
                            title: Text(entry.name),
                            subtitle: Text(entry.school ?? 'No school'),
                            trailing: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                Text(
                                  '#${entry.rank}',
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 16,
                                  ),
                                ),
                                Text(
                                  '${entry.xpTotal} XP',
                                  style: const TextStyle(fontSize: 12),
                                ),
                              ],
                            ),
                          )),
                        ],
                      ),
                    ),
                  );
                }
              } catch (e) {
                if (!mounted) return;
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('Search failed: $e'),
                    backgroundColor: AppColors.error,
                  ),
                );
              }
            },
            child: const Text('Search'),
          ),
        ],
      ),
    );
  }
}

// ── Sticky Tab Bar Delegate ───────────────────────────────────────────────────

class _StickyTabBarDelegate extends SliverPersistentHeaderDelegate {
  final TabBar tabBar;

  _StickyTabBarDelegate(this.tabBar);

  @override
  double get minExtent => tabBar.preferredSize.height;

  @override
  double get maxExtent => tabBar.preferredSize.height;

  @override
  Widget build(BuildContext context, double shrinkOffset, bool overlapsContent) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        border: Border(
          bottom: BorderSide(color: AppColors.border, width: 1),
        ),
      ),
      child: tabBar,
    );
  }

  @override
  bool shouldRebuild(_StickyTabBarDelegate oldDelegate) {
    return false;
  }
}

// ── Mock Data ─────────────────────────────────────────────────────────────────

List<LeaderboardUser> _getMockLeaderboard(String scope) {
  return [
    LeaderboardUser(
      id: '1',
      name: 'Chidi Okafor',
      xp: 5420,
      rank: 1,
      level: 12,
      school: 'University of Lagos',
    ),
    LeaderboardUser(
      id: '2',
      name: 'Amina Bello',
      xp: 5180,
      rank: 2,
      level: 11,
      school: 'Ahmadu Bello University',
    ),
    LeaderboardUser(
      id: '3',
      name: 'Tunde Adeyemi',
      xp: 4950,
      rank: 3,
      level: 11,
      school: 'University of Ibadan',
    ),
    LeaderboardUser(
      id: '4',
      name: 'Ngozi Eze',
      xp: 4720,
      rank: 4,
      level: 10,
      school: 'University of Nigeria',
    ),
    LeaderboardUser(
      id: '5',
      name: 'Ibrahim Musa',
      xp: 4500,
      rank: 5,
      level: 10,
      school: 'Bayero University',
    ),
    LeaderboardUser(
      id: '6',
      name: 'Blessing Okon',
      xp: 4280,
      rank: 6,
      level: 9,
      school: 'University of Port Harcourt',
    ),
    LeaderboardUser(
      id: '7',
      name: 'Yusuf Ahmed',
      xp: 4050,
      rank: 7,
      level: 9,
      school: 'University of Ilorin',
    ),
    LeaderboardUser(
      id: '8',
      name: 'Chioma Nwankwo',
      xp: 3820,
      rank: 8,
      level: 8,
      school: 'Covenant University',
    ),
    LeaderboardUser(
      id: '9',
      name: 'Emeka Obi',
      xp: 3600,
      rank: 9,
      level: 8,
      school: 'Obafemi Awolowo University',
    ),
    LeaderboardUser(
      id: '10',
      name: 'Fatima Hassan',
      xp: 3400,
      rank: 10,
      level: 7,
      school: 'University of Abuja',
    ),
    LeaderboardUser(
      id: '11',
      name: 'Oluwaseun Balogun',
      xp: 3280,
      rank: 11,
      level: 7,
      school: 'Lagos State University',
    ),
    LeaderboardUser(
      id: 'current',
      name: 'You',
      xp: 3250,
      rank: 12,
      level: 8,
      isCurrentUser: true,
      school: 'University of Lagos',
    ),
  ];
}
