import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:hugeicons/hugeicons.dart';
import '../../core/theme/app_theme.dart';

class CommunityHubScreen extends StatefulWidget {
  const CommunityHubScreen({super.key});

  @override
  State<CommunityHubScreen> createState() => _CommunityHubScreenState();
}

class _CommunityHubScreenState extends State<CommunityHubScreen> with SingleTickerProviderStateMixin {
  late final TabController _tabs;

  @override
  void initState() {
    super.initState();
    _tabs = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabs.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final groups = const [
      _GroupRow(
        id: 'grp_math',
        title: 'JAMB Mathematics',
        members: 1340,
        activeNow: 45,
        category: 'JAMB',
        description: 'Master JAMB maths with daily drills and expert help',
      ),
      _GroupRow(
        id: 'grp_eng',
        title: 'WAEC English',
        members: 980,
        activeNow: 32,
        category: 'WAEC',
        description: 'Improve your English for WAEC success',
      ),
      _GroupRow(
        id: 'grp_bio',
        title: 'Biology Drill Crew',
        members: 522,
        activeNow: 18,
        category: 'General',
        description: 'Biology practice questions and discussions',
      ),
    ];

    final trending = const [
      _ForumRow(
        id: 'q_1',
        title: 'How do I solve quadratic equations faster for JAMB?',
        body: 'I always run out of time when solving quadratic equations. What are the fastest methods?',
        votes: 124,
        answers: 18,
        views: 1520,
        author: 'Chika',
        authorAvatar: '👩🏾',
        timeAgo: '2h ago',
        tags: ['Mathematics', 'JAMB', 'Algebra'],
        isAiVerified: true,
        hasAcceptedAnswer: true,
      ),
      _ForumRow(
        id: 'q_2',
        title: 'Best way to memorize organic chemistry nomenclature?',
        body: 'I keep forgetting the IUPAC naming rules. Any tips or mnemonics?',
        votes: 88,
        answers: 12,
        views: 945,
        author: 'Tunde',
        authorAvatar: '👨🏿',
        timeAgo: '5h ago',
        tags: ['Chemistry', 'WAEC', 'Organic'],
        isAiVerified: true,
        hasAcceptedAnswer: false,
      ),
      _ForumRow(
        id: 'q_3',
        title: 'Difference between mitosis and meiosis explained simply?',
        body: 'I always mix these two up during exams. Can someone break it down?',
        votes: 156,
        answers: 24,
        views: 2340,
        author: 'Amina',
        authorAvatar: '👩🏽',
        timeAgo: '8h ago',
        tags: ['Biology', 'NECO', 'Cell Division'],
        isAiVerified: false,
        hasAcceptedAnswer: true,
      ),
      _ForumRow(
        id: 'q_4',
        title: 'English essay writing tips for WAEC?',
        body: 'How can I improve my essay scores? What do examiners look for?',
        votes: 67,
        answers: 9,
        views: 823,
        author: 'Emeka',
        authorAvatar: '👨🏾',
        timeAgo: '12h ago',
        tags: ['English', 'WAEC', 'Essay'],
        isAiVerified: false,
        hasAcceptedAnswer: false,
      ),
      _ForumRow(
        id: 'q_5',
        title: 'Help! Struggling with probability questions',
        body: 'Probability questions in JAMB always confuse me. Any strategies?',
        votes: 45,
        answers: 0,
        views: 567,
        author: 'Ibrahim',
        authorAvatar: '👨🏾',
        timeAgo: '1d ago',
        tags: ['Mathematics', 'JAMB', 'Probability'],
        isAiVerified: false,
        hasAcceptedAnswer: false,
      ),
    ];

    final liveRooms = const [
      _LiveRow(
        id: 'room_1',
        title: 'JAMB Maths Marathon',
        description: 'Let\'s solve past questions together and prepare for JAMB!',
        time: 'Live Now',
        participants: 156,
        host: 'Prof. Okafor',
        hostAvatar: '👨🏿‍🏫',
        isLive: true,
        category: 'Mathematics',
        tags: ['JAMB', 'Past Questions'],
        hasTimer: true,
      ),
      _LiveRow(
        id: 'room_2',
        title: 'Chemistry Co-Study Session',
        description: 'Organic chemistry nomenclature and reactions',
        time: 'Today 7:00 PM',
        participants: 24,
        host: 'Dr. Adebayo',
        hostAvatar: '👨🏾‍🔬',
        isLive: false,
        category: 'Chemistry',
        tags: ['WAEC', 'Organic'],
        hasTimer: true,
      ),
      _LiveRow(
        id: 'room_3',
        title: 'English Essay Clinic',
        description: 'Master essay writing techniques for WAEC',
        time: 'Tomorrow 5:30 PM',
        participants: 18,
        host: 'Miss Ngozi',
        hostAvatar: '👩🏾‍🏫',
        isLive: false,
        category: 'English',
        tags: ['WAEC', 'Essay'],
        hasTimer: false,
      ),
      _LiveRow(
        id: 'room_4',
        title: 'Biology Revision Marathon',
        description: 'Complete revision of cell biology and genetics',
        time: 'Today 9:00 PM',
        participants: 42,
        host: 'Dr. Chioma',
        hostAvatar: '👩🏿‍🔬',
        isLive: false,
        category: 'Biology',
        tags: ['NECO', 'Revision'],
        hasTimer: true,
      ),
    ];

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        elevation: 0,
        backgroundColor: AppColors.surface,
        title: const Text(
          'Community',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: AppColors.textPrimary,
          ),
        ),
        actions: [
          IconButton(
            icon: const HugeIcon(
              icon: HugeIcons.strokeRoundedNotification02,
              color: AppColors.textSecondary,
            ),
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Notifications coming soon!')),
              );
            },
          ),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(56),
          child: Container(
            color: AppColors.surface,
            child: TabBar(
              controller: _tabs,
              labelColor: AppColors.primary,
              unselectedLabelColor: AppColors.textSecondary,
              indicatorColor: AppColors.primary,
              indicatorWeight: 3,
              labelStyle: const TextStyle(
                fontWeight: FontWeight.w600,
                fontSize: 15,
              ),
              tabs: const [
                Tab(text: 'Study Groups'),
                Tab(text: 'Forum'),
                Tab(text: 'Live Rooms'),
              ],
            ),
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          _showCreateOptions(context);
        },
        backgroundColor: AppColors.primary,
        icon: const HugeIcon(
          icon: HugeIcons.strokeRoundedAdd01,
          color: AppColors.textOnPrimary,
        ),
        label: const Text(
          'Create',
          style: TextStyle(
            color: AppColors.textOnPrimary,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      body: TabBarView(
        controller: _tabs,
        children: [
          _buildStudyGroupsTab(groups),
          _buildForumTab(trending),
          _buildLiveRoomsTab(liveRooms),
        ],
      ),
    );
  }

  Widget _buildStudyGroupsTab(List<_GroupRow> groups) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        // Header section
        _buildSectionHeader(
          'Your Study Groups',
          'Join groups to learn together',
        ),
        const SizedBox(height: 16),
        
        // Groups list
        ...groups.map((g) => _buildGroupCard(g)),
        
        const SizedBox(height: 16),
        
        // Discover more button
        OutlinedButton.icon(
          onPressed: () => context.go('/community/groups'),
          style: OutlinedButton.styleFrom(
            padding: const EdgeInsets.symmetric(vertical: 16),
            side: BorderSide(color: AppColors.border, width: 1.5),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
          icon: const HugeIcon(
            icon: HugeIcons.strokeRoundedSearch01,
            color: AppColors.primary,
            size: 20,
          ),
          label: const Text(
            'Discover More Groups',
            style: TextStyle(
              color: AppColors.primary,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildForumTab(List<_ForumRow> trending) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        // Stats banner
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                AppColors.primary.withOpacity(0.1),
                AppColors.primaryLight.withOpacity(0.05),
              ],
            ),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: AppColors.primary.withOpacity(0.2),
            ),
          ),
          child: Row(
            children: [
              Expanded(
                child: _buildStatColumn(
                  icon: HugeIcons.strokeRoundedHelpCircle,
                  value: '2.4k',
                  label: 'Questions',
                  color: AppColors.primary,
                ),
              ),
              Container(
                width: 1,
                height: 40,
                color: AppColors.border,
              ),
              Expanded(
                child: _buildStatColumn(
                  icon: HugeIcons.strokeRoundedChat01,
                  value: '8.1k',
                  label: 'Answers',
                  color: AppColors.success,
                ),
              ),
              Container(
                width: 1,
                height: 40,
                color: AppColors.border,
              ),
              Expanded(
                child: _buildStatColumn(
                  icon: HugeIcons.strokeRoundedAiLearning,
                  value: '156',
                  label: 'AI Verified',
                  color: AppColors.info,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),
        
        // Header section
        Row(
          children: [
            Expanded(
              child: _buildSectionHeader(
                'Trending Questions',
                'Get help from the community',
              ),
            ),
            TextButton.icon(
              onPressed: () => context.go('/community/forum'),
              icon: const HugeIcon(
                icon: HugeIcons.strokeRoundedFilter,
                color: AppColors.primary,
                size: 18,
              ),
              label: const Text('Filter'),
            ),
          ],
        ),
        const SizedBox(height: 16),
        
        // Trending questions with enhanced design
        ...trending.map((q) => _buildEnhancedForumCard(q)),
        
        const SizedBox(height: 16),
        
        // Browse all button
        Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                AppColors.primary,
                AppColors.primaryLight,
              ],
            ),
            borderRadius: BorderRadius.circular(12),
            boxShadow: [
              BoxShadow(
                color: AppColors.primary.withOpacity(0.3),
                blurRadius: 8,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: () => context.go('/community/forum'),
              borderRadius: BorderRadius.circular(12),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 16),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: const [
                    HugeIcon(
                      icon: HugeIcons.strokeRoundedSearch01,
                      color: AppColors.textOnPrimary,
                      size: 20,
                    ),
                    SizedBox(width: 8),
                    Text(
                      'Browse All Questions',
                      style: TextStyle(
                        color: AppColors.textOnPrimary,
                        fontWeight: FontWeight.w600,
                        fontSize: 16,
                      ),
                    ),
                    SizedBox(width: 8),
                    HugeIcon(
                      icon: HugeIcons.strokeRoundedArrowRight01,
                      color: AppColors.textOnPrimary,
                      size: 20,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
        
        const SizedBox(height: 80), // Space for FAB
      ],
    );
  }

  Widget _buildLiveRoomsTab(List<_LiveRow> liveRooms) {
    final liveNow = liveRooms.where((r) => r.isLive).toList();
    final upcoming = liveRooms.where((r) => !r.isLive).toList();
    
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        // Live now banner
        if (liveNow.isNotEmpty) ...[
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  AppColors.error.withOpacity(0.15),
                  AppColors.error.withOpacity(0.05),
                ],
              ),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: AppColors.error.withOpacity(0.3),
                width: 2,
              ),
            ),
            child: Row(
              children: [
                Container(
                  width: 12,
                  height: 12,
                  decoration: const BoxDecoration(
                    color: AppColors.error,
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        '🔴 LIVE NOW',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: AppColors.error,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${liveNow.length} active ${liveNow.length == 1 ? 'session' : 'sessions'}',
                        style: const TextStyle(
                          fontSize: 13,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                const HugeIcon(
                  icon: HugeIcons.strokeRoundedArrowDown01,
                  color: AppColors.error,
                  size: 20,
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          
          // Live rooms
          ...liveNow.map((r) => _buildEnhancedLiveRoomCard(r)),
          
          const SizedBox(height: 24),
        ],
        
        // Upcoming sessions header
        Row(
          children: [
            Expanded(
              child: _buildSectionHeader(
                'Upcoming Sessions',
                'Schedule your study time',
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: AppColors.primary.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                '${upcoming.length} scheduled',
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: AppColors.primary,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        
        // Upcoming rooms
        ...upcoming.map((r) => _buildEnhancedLiveRoomCard(r)),
        
        const SizedBox(height: 16),
        
        // View all button
        OutlinedButton.icon(
          onPressed: () {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('View all rooms - coming soon')),
            );
          },
          style: OutlinedButton.styleFrom(
            padding: const EdgeInsets.symmetric(vertical: 16),
            side: BorderSide(color: AppColors.border, width: 1.5),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
          icon: const HugeIcon(
            icon: HugeIcons.strokeRoundedCalendar03,
            color: AppColors.primary,
            size: 20,
          ),
          label: const Text(
            'View Full Schedule',
            style: TextStyle(
              color: AppColors.primary,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        
        const SizedBox(height: 80), // Space for FAB
      ],
    );
  }

  Widget _buildSectionHeader(String title, String subtitle) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: AppColors.textPrimary,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          subtitle,
          style: const TextStyle(
            fontSize: 14,
            color: AppColors.textSecondary,
          ),
        ),
      ],
    );
  }

  Widget _buildGroupCard(_GroupRow group) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () => context.go('/community/groups/${group.id}'),
          borderRadius: BorderRadius.circular(16),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    // Group icon
                    Container(
                      width: 48,
                      height: 48,
                      decoration: BoxDecoration(
                        color: AppColors.examColor(group.category).withOpacity(0.1),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: HugeIcon(
                        icon: HugeIcons.strokeRoundedUserGroup,
                        color: AppColors.examColor(group.category),
                        size: 24,
                      ),
                    ),
                    const SizedBox(width: 12),
                    
                    // Group info
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  group.title,
                                  style: const TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                    color: AppColors.textPrimary,
                                  ),
                                ),
                              ),
                              // Category badge
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  color: AppColors.examColor(group.category).withOpacity(0.1),
                                  borderRadius: BorderRadius.circular(6),
                                ),
                                child: Text(
                                  group.category,
                                  style: TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w600,
                                    color: AppColors.examColor(group.category),
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 4),
                          Text(
                            group.description,
                            style: const TextStyle(
                              fontSize: 13,
                              color: AppColors.textSecondary,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                
                // Stats row
                Row(
                  children: [
                    HugeIcon(
                      icon: HugeIcons.strokeRoundedUser,
                      color: AppColors.textSecondary,
                      size: 16,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      '${_formatNumber(group.members)} members',
                      style: const TextStyle(
                        fontSize: 13,
                        color: AppColors.textSecondary,
                      ),
                    ),
                    const SizedBox(width: 16),
                    Container(
                      width: 8,
                      height: 8,
                      decoration: const BoxDecoration(
                        color: AppColors.success,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 4),
                    Text(
                      '${group.activeNow} active now',
                      style: const TextStyle(
                        fontSize: 13,
                        color: AppColors.success,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const Spacer(),
                    const HugeIcon(
                      icon: HugeIcons.strokeRoundedArrowRight01,
                      color: AppColors.textSecondary,
                      size: 20,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildForumCard(_ForumRow question) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () => context.go('/community/forum/${question.id}'),
          borderRadius: BorderRadius.circular(16),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Question title
                Text(
                  question.title,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                    height: 1.4,
                  ),
                ),
                const SizedBox(height: 12),
                
                // Tags
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: question.tags.map((tag) {
                    return Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.primaryLight.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        tag,
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                          color: AppColors.primary,
                        ),
                      ),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 12),
                
                // Stats row
                Row(
                  children: [
                    // Author
                    const HugeIcon(
                      icon: HugeIcons.strokeRoundedUser,
                      color: AppColors.textSecondary,
                      size: 14,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      question.author,
                      style: const TextStyle(
                        fontSize: 13,
                        color: AppColors.textSecondary,
                      ),
                    ),
                    const SizedBox(width: 4),
                    Text(
                      '• ${question.timeAgo}',
                      style: const TextStyle(
                        fontSize: 13,
                        color: AppColors.textSecondary,
                      ),
                    ),
                    const Spacer(),
                    
                    // Votes
                    const HugeIcon(
                      icon: HugeIcons.strokeRoundedArrowUp01,
                      color: AppColors.primary,
                      size: 16,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      '${question.votes}',
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: AppColors.primary,
                      ),
                    ),
                    const SizedBox(width: 12),
                    
                    // Answers
                    const HugeIcon(
                      icon: HugeIcons.strokeRoundedChat01,
                      color: AppColors.textSecondary,
                      size: 16,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      '${question.answers}',
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildEnhancedForumCard(_ForumRow question) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.06),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () => context.go('/community/forum/${question.id}'),
          borderRadius: BorderRadius.circular(16),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Author row
                Row(
                  children: [
                    Container(
                      width: 32,
                      height: 32,
                      decoration: BoxDecoration(
                        color: AppColors.primaryLight.withOpacity(0.2),
                        shape: BoxShape.circle,
                      ),
                      child: Center(
                        child: Text(
                          question.authorAvatar,
                          style: const TextStyle(fontSize: 16),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            question.author,
                            style: const TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: AppColors.textPrimary,
                            ),
                          ),
                          Text(
                            question.timeAgo,
                            style: const TextStyle(
                              fontSize: 12,
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                    // Badges
                    if (question.hasAcceptedAnswer)
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.success.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: const Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            HugeIcon(
                              icon: HugeIcons.strokeRoundedCheckmarkCircle02,
                              color: AppColors.success,
                              size: 12,
                            ),
                            SizedBox(width: 4),
                            Text(
                              'Solved',
                              style: TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.bold,
                                color: AppColors.success,
                              ),
                            ),
                          ],
                        ),
                      ),
                    if (question.isAiVerified)
                      Container(
                        margin: const EdgeInsets.only(left: 6),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.info.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: const Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            HugeIcon(
                              icon: HugeIcons.strokeRoundedAiLearning,
                              color: AppColors.info,
                              size: 12,
                            ),
                            SizedBox(width: 4),
                            Text(
                              'AI',
                              style: TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.bold,
                                color: AppColors.info,
                              ),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 12),
                
                // Question title
                Text(
                  question.title,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textPrimary,
                    height: 1.4,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 8),
                
                // Question body preview
                Text(
                  question.body,
                  style: const TextStyle(
                    fontSize: 14,
                    color: AppColors.textSecondary,
                    height: 1.4,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 12),
                
                // Tags
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: question.tags.map((tag) {
                    return Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.primaryLight.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(6),
                        border: Border.all(
                          color: AppColors.primaryLight.withOpacity(0.3),
                        ),
                      ),
                      child: Text(
                        tag,
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: AppColors.primary,
                        ),
                      ),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 12),
                
                // Stats row
                Row(
                  children: [
                    _buildStatBadge(
                      icon: HugeIcons.strokeRoundedArrowUp01,
                      value: _formatNumber(question.votes),
                      color: AppColors.primary,
                    ),
                    const SizedBox(width: 12),
                    _buildStatBadge(
                      icon: HugeIcons.strokeRoundedChat01,
                      value: '${question.answers}',
                      color: question.answers > 0
                          ? AppColors.success
                          : AppColors.textSecondary,
                    ),
                    const SizedBox(width: 12),
                    _buildStatBadge(
                      icon: HugeIcons.strokeRoundedView,
                      value: _formatNumber(question.views),
                      color: AppColors.textSecondary,
                    ),
                    const Spacer(),
                    const HugeIcon(
                      icon: HugeIcons.strokeRoundedArrowRight01,
                      color: AppColors.textSecondary,
                      size: 20,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildLiveRoomCard(_LiveRow room) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: room.isLive
            ? Border.all(color: AppColors.error, width: 2)
            : null,
        boxShadow: [
          BoxShadow(
            color: room.isLive
                ? AppColors.error.withOpacity(0.1)
                : Colors.black.withOpacity(0.04),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () => context.go('/community/live/${room.id}'),
          borderRadius: BorderRadius.circular(16),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    // Room icon
                    Container(
                      width: 48,
                      height: 48,
                      decoration: BoxDecoration(
                        color: room.isLive
                            ? AppColors.error.withOpacity(0.1)
                            : AppColors.primary.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: HugeIcon(
                        icon: HugeIcons.strokeRoundedMic01,
                        color: room.isLive ? AppColors.error : AppColors.primary,
                        size: 24,
                      ),
                    ),
                    const SizedBox(width: 12),
                    
                    // Room info
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  room.title,
                                  style: const TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                    color: AppColors.textPrimary,
                                  ),
                                ),
                              ),
                              // Live badge
                              if (room.isLive)
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 4,
                                  ),
                                  decoration: BoxDecoration(
                                    color: AppColors.error,
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Container(
                                        width: 6,
                                        height: 6,
                                        decoration: const BoxDecoration(
                                          color: Colors.white,
                                          shape: BoxShape.circle,
                                        ),
                                      ),
                                      const SizedBox(width: 4),
                                      const Text(
                                        'LIVE',
                                        style: TextStyle(
                                          fontSize: 11,
                                          fontWeight: FontWeight.bold,
                                          color: Colors.white,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                            ],
                          ),
                          const SizedBox(height: 4),
                          Row(
                            children: [
                              const HugeIcon(
                                icon: HugeIcons.strokeRoundedClock01,
                                color: AppColors.textSecondary,
                                size: 14,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                room.time,
                                style: TextStyle(
                                  fontSize: 13,
                                  color: room.isLive
                                      ? AppColors.error
                                      : AppColors.textSecondary,
                                  fontWeight: room.isLive
                                      ? FontWeight.w600
                                      : FontWeight.normal,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                
                // Host and participants
                Row(
                  children: [
                    const HugeIcon(
                      icon: HugeIcons.strokeRoundedUserStar01,
                      color: AppColors.textSecondary,
                      size: 16,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      'Host: ${room.host}',
                      style: const TextStyle(
                        fontSize: 13,
                        color: AppColors.textSecondary,
                      ),
                    ),
                    const Spacer(),
                    const HugeIcon(
                      icon: HugeIcons.strokeRoundedUser,
                      color: AppColors.textSecondary,
                      size: 16,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      '${room.participants} ${room.isLive ? "listening" : "interested"}',
                      style: const TextStyle(
                        fontSize: 13,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                
                // Join button
                SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    onPressed: () => context.go('/community/live/${room.id}'),
                    style: FilledButton.styleFrom(
                      backgroundColor: room.isLive
                          ? AppColors.error
                          : AppColors.primary,
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    child: Text(
                      room.isLive ? 'Join Now' : 'Set Reminder',
                      style: const TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 15,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildEnhancedLiveRoomCard(_LiveRow room) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: room.isLive
            ? Border.all(color: AppColors.error, width: 2)
            : Border.all(color: AppColors.border),
        boxShadow: [
          BoxShadow(
            color: room.isLive
                ? AppColors.error.withOpacity(0.15)
                : Colors.black.withOpacity(0.06),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () => context.go('/community/live/${room.id}'),
          borderRadius: BorderRadius.circular(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header with live indicator
              if (room.isLive)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        AppColors.error.withOpacity(0.15),
                        AppColors.error.withOpacity(0.05),
                      ],
                    ),
                    borderRadius: const BorderRadius.only(
                      topLeft: Radius.circular(14),
                      topRight: Radius.circular(14),
                    ),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 8,
                        height: 8,
                        decoration: const BoxDecoration(
                          color: AppColors.error,
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 8),
                      const Text(
                        'LIVE NOW',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          color: AppColors.error,
                        ),
                      ),
                      const Spacer(),
                      Text(
                        '${room.participants} listening',
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
              
              // Main content
              Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Host info
                    Row(
                      children: [
                        Container(
                          width: 48,
                          height: 48,
                          decoration: BoxDecoration(
                            color: AppColors.secondary.withOpacity(0.2),
                            shape: BoxShape.circle,
                          ),
                          child: Center(
                            child: Text(
                              room.hostAvatar,
                              style: const TextStyle(fontSize: 24),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  const HugeIcon(
                                    icon: HugeIcons.strokeRoundedCrown,
                                    color: AppColors.secondary,
                                    size: 14,
                                  ),
                                  const SizedBox(width: 4),
                                  Text(
                                    room.host,
                                    style: const TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.bold,
                                      color: AppColors.textPrimary,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 2),
                              Text(
                                'Host',
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: AppColors.textSecondary,
                                ),
                              ),
                            ],
                          ),
                        ),
                        // Category badge
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.examColor(room.category).withOpacity(0.1),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            room.category,
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                              color: AppColors.examColor(room.category),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    
                    // Room title
                    Text(
                      room.title,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textPrimary,
                        height: 1.3,
                      ),
                    ),
                    const SizedBox(height: 8),
                    
                    // Description
                    Text(
                      room.description,
                      style: const TextStyle(
                        fontSize: 14,
                        color: AppColors.textSecondary,
                        height: 1.4,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 12),
                    
                    // Tags
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: room.tags.map((tag) {
                        return Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.primaryLight.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            tag,
                            style: const TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: AppColors.primary,
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 16),
                    
                    // Time and features
                    Row(
                      children: [
                        const HugeIcon(
                          icon: HugeIcons.strokeRoundedClock01,
                          color: AppColors.textSecondary,
                          size: 16,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          room.time,
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: room.isLive
                                ? AppColors.error
                                : AppColors.textPrimary,
                          ),
                        ),
                        if (room.hasTimer) ...[
                          const SizedBox(width: 12),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.info.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: const Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                HugeIcon(
                                  icon: HugeIcons.strokeRoundedTimer02,
                                  color: AppColors.info,
                                  size: 12,
                                ),
                                SizedBox(width: 4),
                                Text(
                                  'Pomodoro',
                                  style: TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.bold,
                                    color: AppColors.info,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                        const Spacer(),
                        if (!room.isLive)
                          Text(
                            '${room.participants} interested',
                            style: const TextStyle(
                              fontSize: 12,
                              color: AppColors.textSecondary,
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    
                    // Action button
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton.icon(
                        onPressed: () => context.go('/community/live/${room.id}'),
                        style: FilledButton.styleFrom(
                          backgroundColor: room.isLive
                              ? AppColors.error
                              : AppColors.primary,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        icon: HugeIcon(
                          icon: room.isLive
                              ? HugeIcons.strokeRoundedMic01
                              : HugeIcons.strokeRoundedNotification02,
                          color: AppColors.textOnPrimary,
                          size: 20,
                        ),
                        label: Text(
                          room.isLive ? 'Join Live Session' : 'Set Reminder',
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 15,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStatColumn({
    required dynamic icon,
    required String value,
    required String label,
    required Color color,
  }) {
    return Column(
      children: [
        HugeIcon(
          icon: icon,
          color: color,
          size: 24,
        ),
        const SizedBox(height: 8),
        Text(
          value,
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          label,
          style: const TextStyle(
            fontSize: 12,
            color: AppColors.textSecondary,
          ),
        ),
      ],
    );
  }

  Widget _buildStatBadge({
    required dynamic icon,
    required String value,
    required Color color,
  }) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        HugeIcon(
          icon: icon,
          color: color,
          size: 16,
        ),
        const SizedBox(width: 4),
        Text(
          value,
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: color,
          ),
        ),
      ],
    );
  }

  void _showCreateOptions(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Create New',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 20),
              
              _buildCreateOption(
                context,
                iconData: HugeIcons.strokeRoundedUserGroup,
                title: 'Study Group',
                subtitle: 'Create a group for collaborative learning',
                onTap: () {
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Create group (premium feature) - coming soon!'),
                    ),
                  );
                },
              ),
              
              _buildCreateOption(
                context,
                iconData: HugeIcons.strokeRoundedChat01,
                title: 'Forum Question',
                subtitle: 'Ask the community for help',
                onTap: () {
                  Navigator.pop(context);
                  context.go('/community/forum/new');
                },
              ),
              
              _buildCreateOption(
                context,
                iconData: HugeIcons.strokeRoundedMic01,
                title: 'Live Room',
                subtitle: 'Host a live study session',
                onTap: () {
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Create live room (premium feature) - coming soon!'),
                    ),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCreateOption(
    BuildContext context, {
    required dynamic iconData,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 12),
          child: Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: AppColors.primary.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: HugeIcon(
                  icon: iconData,
                  color: AppColors.primary,
                  size: 24,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      style: const TextStyle(
                        fontSize: 13,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              const HugeIcon(
                icon: HugeIcons.strokeRoundedArrowRight01,
                color: AppColors.textSecondary,
                size: 20,
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _formatNumber(int number) {
    if (number >= 1000) {
      return '${(number / 1000).toStringAsFixed(1)}k';
    }
    return number.toString();
  }
}

class _GroupRow {
  final String id;
  final String title;
  final int members;
  final int activeNow;
  final String category;
  final String description;
  
  const _GroupRow({
    required this.id,
    required this.title,
    required this.members,
    required this.activeNow,
    required this.category,
    required this.description,
  });
}

class _ForumRow {
  final String id;
  final String title;
  final String body;
  final int votes;
  final int answers;
  final int views;
  final String author;
  final String authorAvatar;
  final String timeAgo;
  final List<String> tags;
  final bool isAiVerified;
  final bool hasAcceptedAnswer;
  
  const _ForumRow({
    required this.id,
    required this.title,
    required this.body,
    required this.votes,
    required this.answers,
    required this.views,
    required this.author,
    required this.authorAvatar,
    required this.timeAgo,
    required this.tags,
    required this.isAiVerified,
    required this.hasAcceptedAnswer,
  });
}

class _LiveRow {
  final String id;
  final String title;
  final String description;
  final String time;
  final int participants;
  final String host;
  final String hostAvatar;
  final bool isLive;
  final String category;
  final List<String> tags;
  final bool hasTimer;
  
  const _LiveRow({
    required this.id,
    required this.title,
    required this.description,
    required this.time,
    required this.participants,
    required this.host,
    required this.hostAvatar,
    required this.isLive,
    required this.category,
    required this.tags,
    required this.hasTimer,
  });
}
