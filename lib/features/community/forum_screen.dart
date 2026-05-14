import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:hugeicons/hugeicons.dart';
import '../../core/theme/app_colors.dart';
import 'models/forum_models.dart';
import 'widgets/forum_question_card.dart';
import 'widgets/ask_question_sheet.dart';

class ForumScreen extends StatefulWidget {
  const ForumScreen({super.key});

  @override
  State<ForumScreen> createState() => _ForumScreenState();
}

class _ForumScreenState extends State<ForumScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  ForumFilter _currentFilter = ForumFilter.all;
  ForumSort _currentSort = ForumSort.newest;
  String _selectedSubject = 'All';
  final TextEditingController _searchController = TextEditingController();
  
  List<ForumQuestion> _questions = [];
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
    _tabController.addListener(_onTabChanged);
    _initializeQuestions();
  }

  @override
  void dispose() {
    _tabController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  void _onTabChanged() {
    if (!_tabController.indexIsChanging) {
      setState(() {
        _currentFilter = ForumFilter.values[_tabController.index];
      });
    }
  }

  void _initializeQuestions() {
    // Sample questions with rich data
    _questions = [
      ForumQuestion(
        id: 'q_1',
        title: 'How do I solve quadratic equations faster for JAMB?',
        body: 'I always run out of time when solving quadratic equations. What are the fastest methods?',
        authorId: 'user_1',
        authorName: 'Chika',
        authorAvatar: '👩🏾',
        createdAt: DateTime.now().subtract(const Duration(hours: 2)),
        tags: ['Mathematics', 'JAMB', 'Algebra'],
        votes: 124,
        views: 1520,
        answerCount: 18,
        isAiVerified: true,
        hasAcceptedAnswer: true,
        isPinned: true,
      ),
      ForumQuestion(
        id: 'q_2',
        title: 'Best way to memorize organic chemistry nomenclature?',
        body: 'I keep forgetting the IUPAC naming rules. Any tips or mnemonics?',
        authorId: 'user_2',
        authorName: 'Tunde',
        authorAvatar: '👨🏿',
        createdAt: DateTime.now().subtract(const Duration(hours: 5)),
        tags: ['Chemistry', 'WAEC', 'Organic'],
        votes: 88,
        views: 945,
        answerCount: 12,
        isAiVerified: true,
      ),
      ForumQuestion(
        id: 'q_3',
        title: 'Difference between mitosis and meiosis explained simply?',
        body: 'I always mix these two up during exams. Can someone break it down?',
        authorId: 'user_3',
        authorName: 'Amina',
        authorAvatar: '👩🏽',
        createdAt: DateTime.now().subtract(const Duration(hours: 8)),
        tags: ['Biology', 'NECO', 'Cell Division'],
        votes: 156,
        views: 2340,
        answerCount: 24,
        hasAcceptedAnswer: true,
      ),
      ForumQuestion(
        id: 'q_4',
        title: 'English essay writing tips for WAEC?',
        body: 'How can I improve my essay scores? What do examiners look for?',
        authorId: 'user_4',
        authorName: 'Emeka',
        authorAvatar: '👨🏾',
        createdAt: DateTime.now().subtract(const Duration(hours: 12)),
        tags: ['English', 'WAEC', 'Essay'],
        votes: 67,
        views: 823,
        answerCount: 9,
      ),
      ForumQuestion(
        id: 'q_5',
        title: 'Physics: Understanding Newton\'s laws with real examples',
        body: 'Can someone explain Newton\'s three laws using everyday Nigerian examples?',
        authorId: 'user_5',
        authorName: 'Blessing',
        authorAvatar: '👩🏾',
        createdAt: DateTime.now().subtract(const Duration(hours: 18)),
        tags: ['Physics', 'JAMB', 'Mechanics'],
        votes: 92,
        views: 1156,
        answerCount: 15,
        isAiVerified: true,
      ),
      ForumQuestion(
        id: 'q_6',
        title: 'Help! Struggling with probability questions',
        body: 'Probability questions in JAMB always confuse me. Any strategies?',
        authorId: 'user_6',
        authorName: 'Ibrahim',
        authorAvatar: '👨🏾',
        createdAt: DateTime.now().subtract(const Duration(days: 1)),
        tags: ['Mathematics', 'JAMB', 'Probability'],
        votes: 45,
        views: 567,
        answerCount: 0,
        status: QuestionStatus.open,
      ),
      ForumQuestion(
        id: 'q_7',
        title: 'Government: Separation of powers explained',
        body: 'What\'s the difference between executive, legislative, and judicial?',
        authorId: 'user_7',
        authorName: 'Fatima',
        authorAvatar: '👩🏽',
        createdAt: DateTime.now().subtract(const Duration(days: 1, hours: 6)),
        tags: ['Government', 'WAEC', 'Politics'],
        votes: 34,
        views: 412,
        answerCount: 5,
      ),
      ForumQuestion(
        id: 'q_8',
        title: 'Economics: Law of demand and supply made easy',
        body: 'Can someone explain this with simple examples from Nigerian markets?',
        authorId: 'user_8',
        authorName: 'Chioma',
        authorAvatar: '👩🏾',
        createdAt: DateTime.now().subtract(const Duration(days: 2)),
        tags: ['Economics', 'JAMB', 'Market'],
        votes: 78,
        views: 934,
        answerCount: 11,
        hasAcceptedAnswer: true,
      ),
    ];
  }

  List<ForumQuestion> get _filteredQuestions {
    var filtered = List<ForumQuestion>.from(_questions);

    // Apply filter
    switch (_currentFilter) {
      case ForumFilter.unanswered:
        filtered = filtered.where((q) => q.answerCount == 0).toList();
        break;
      case ForumFilter.myQuestions:
        filtered = filtered.where((q) => q.authorId == 'current_user').toList();
        break;
      case ForumFilter.bookmarked:
        filtered = filtered.where((q) => q.isBookmarked).toList();
        break;
      case ForumFilter.hot:
        filtered = filtered.where((q) => q.votes > 50).toList();
        break;
      case ForumFilter.trending:
        filtered = filtered.where((q) => q.views > 1000).toList();
        break;
      case ForumFilter.all:
        break;
    }

    // Apply subject filter
    if (_selectedSubject != 'All') {
      filtered = filtered.where((q) => q.tags.contains(_selectedSubject)).toList();
    }

    // Apply search
    final searchQuery = _searchController.text.trim().toLowerCase();
    if (searchQuery.isNotEmpty) {
      filtered = filtered.where((q) {
        return q.title.toLowerCase().contains(searchQuery) ||
            q.body.toLowerCase().contains(searchQuery) ||
            q.tags.any((tag) => tag.toLowerCase().contains(searchQuery));
      }).toList();
    }

    // Apply sort
    switch (_currentSort) {
      case ForumSort.newest:
        filtered.sort((a, b) => b.createdAt.compareTo(a.createdAt));
        break;
      case ForumSort.votes:
        filtered.sort((a, b) => b.votes.compareTo(a.votes));
        break;
      case ForumSort.views:
        filtered.sort((a, b) => b.views.compareTo(a.views));
        break;
      case ForumSort.answers:
        filtered.sort((a, b) => b.answerCount.compareTo(a.answerCount));
        break;
    }

    // Pinned questions always on top
    final pinned = filtered.where((q) => q.isPinned).toList();
    final unpinned = filtered.where((q) => !q.isPinned).toList();
    return [...pinned, ...unpinned];
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        elevation: 0,
        backgroundColor: AppColors.surface,
        title: const Text(
          'Forum',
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
                const SnackBar(content: Text('Notifications - coming soon')),
              );
            },
          ),
          IconButton(
            icon: const HugeIcon(
              icon: HugeIcons.strokeRoundedBookmark01,
              color: AppColors.textSecondary,
            ),
            onPressed: () {
              setState(() {
                _currentFilter = ForumFilter.bookmarked;
                _tabController.animateTo(3);
              });
            },
          ),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(110),
          child: Column(
            children: [
              // Search bar
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
                child: TextField(
                  controller: _searchController,
                  onChanged: (_) => setState(() {}),
                  decoration: InputDecoration(
                    hintText: 'Search questions...',
                    prefixIcon: const HugeIcon(
                      icon: HugeIcons.strokeRoundedSearch01,
                      color: AppColors.textSecondary,
                    ),
                    suffixIcon: _searchController.text.isNotEmpty
                        ? IconButton(
                            icon: const HugeIcon(
                              icon: HugeIcons.strokeRoundedCancel01,
                              color: AppColors.textSecondary,
                              size: 20,
                            ),
                            onPressed: () {
                              _searchController.clear();
                              setState(() {});
                            },
                          )
                        : null,
                    filled: true,
                    fillColor: AppColors.surfaceVariant,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide.none,
                    ),
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 12,
                    ),
                  ),
                ),
              ),

              // Tabs
              TabBar(
                controller: _tabController,
                labelColor: AppColors.primary,
                unselectedLabelColor: AppColors.textSecondary,
                indicatorColor: AppColors.primary,
                indicatorWeight: 3,
                labelStyle: const TextStyle(
                  fontWeight: FontWeight.w600,
                  fontSize: 14,
                ),
                isScrollable: true,
                tabs: const [
                  Tab(text: 'All'),
                  Tab(text: 'Unanswered'),
                  Tab(text: 'Hot'),
                  Tab(text: 'My Questions'),
                ],
              ),
            ],
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          showModalBottomSheet(
            context: context,
            isScrollControlled: true,
            backgroundColor: Colors.transparent,
            builder: (context) => const AskQuestionSheet(),
          );
        },
        backgroundColor: AppColors.primary,
        icon: const HugeIcon(
          icon: HugeIcons.strokeRoundedAdd01,
          color: AppColors.textOnPrimary,
        ),
        label: const Text(
          'Ask Question',
          style: TextStyle(
            color: AppColors.textOnPrimary,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      body: Column(
        children: [
          // Filters and sort
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: AppColors.surface,
              border: Border(
                bottom: BorderSide(
                  color: AppColors.border,
                  width: 1,
                ),
              ),
            ),
            child: Row(
              children: [
                // Subject filter
                Expanded(
                  child: _buildFilterChip(
                    icon: HugeIcons.strokeRoundedFilterHorizontal,
                    label: _selectedSubject,
                    onTap: () => _showSubjectFilter(),
                  ),
                ),
                const SizedBox(width: 12),
                
                // Sort
                _buildFilterChip(
                  icon: HugeIcons.strokeRoundedSorting01,
                  label: _getSortLabel(),
                  onTap: () => _showSortOptions(),
                ),
              ],
            ),
          ),

          // Questions list
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _filteredQuestions.isEmpty
                    ? _buildEmptyState()
                    : RefreshIndicator(
                        onRefresh: () async {
                          setState(() => _isLoading = true);
                          await Future.delayed(const Duration(seconds: 1));
                          setState(() => _isLoading = false);
                        },
                        child: ListView.builder(
                          padding: const EdgeInsets.all(16),
                          itemCount: _filteredQuestions.length,
                          itemBuilder: (context, index) {
                            final question = _filteredQuestions[index];
                            return ForumQuestionCard(
                              question: question,
                              onTap: () => context.go('/community/forum/${question.id}'),
                              onBookmark: () => _toggleBookmark(question),
                              onVote: (isUpvote) => _handleVote(question, isUpvote),
                            );
                          },
                        ),
                      ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterChip({
    required dynamic icon,
    required String label,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: AppColors.surfaceVariant,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: AppColors.border),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            HugeIcon(
              icon: icon,
              color: AppColors.textSecondary,
              size: 18,
            ),
            const SizedBox(width: 8),
            Flexible(
              child: Text(
                label,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  color: AppColors.textPrimary,
                ),
                overflow: TextOverflow.ellipsis,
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
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 120,
              height: 120,
              decoration: BoxDecoration(
                color: AppColors.primary.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: Center(
                child: HugeIcon(
                  icon: HugeIcons.strokeRoundedSearch02,
                  color: AppColors.primary,
                  size: 60,
                ),
              ),
            ),
            const SizedBox(height: 24),
            const Text(
              'No questions found',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              _currentFilter == ForumFilter.myQuestions
                  ? 'You haven\'t asked any questions yet'
                  : 'Try adjusting your filters or search',
              style: const TextStyle(
                fontSize: 14,
                color: AppColors.textSecondary,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            FilledButton.icon(
              onPressed: () {
                showModalBottomSheet(
                  context: context,
                  isScrollControlled: true,
                  backgroundColor: Colors.transparent,
                  builder: (context) => const AskQuestionSheet(),
                );
              },
              icon: const HugeIcon(
                icon: HugeIcons.strokeRoundedAdd01,
                color: AppColors.textOnPrimary,
                size: 20,
              ),
              label: const Text('Ask a Question'),
            ),
          ],
        ),
      ),
    );
  }

  void _showSubjectFilter() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        final subjects = [
          'All',
          'Mathematics',
          'English',
          'Biology',
          'Chemistry',
          'Physics',
          'Economics',
          'Government',
        ];

        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Filter by Subject',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 16),
                ...subjects.map((subject) {
                  return ListTile(
                    title: Text(subject),
                    trailing: _selectedSubject == subject
                        ? const HugeIcon(
                            icon: HugeIcons.strokeRoundedCheckmarkCircle02,
                            color: AppColors.primary,
                          )
                        : null,
                    onTap: () {
                      setState(() => _selectedSubject = subject);
                      Navigator.pop(context);
                    },
                  );
                }),
              ],
            ),
          ),
        );
      },
    );
  }

  void _showSortOptions() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Sort By',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 16),
                ...ForumSort.values.map((sort) {
                  return ListTile(
                    title: Text(_getSortLabel(sort)),
                    trailing: _currentSort == sort
                        ? const HugeIcon(
                            icon: HugeIcons.strokeRoundedCheckmarkCircle02,
                            color: AppColors.primary,
                          )
                        : null,
                    onTap: () {
                      setState(() => _currentSort = sort);
                      Navigator.pop(context);
                    },
                  );
                }),
              ],
            ),
          ),
        );
      },
    );
  }

  String _getSortLabel([ForumSort? sort]) {
    switch (sort ?? _currentSort) {
      case ForumSort.newest:
        return 'Newest';
      case ForumSort.votes:
        return 'Most Votes';
      case ForumSort.views:
        return 'Most Views';
      case ForumSort.answers:
        return 'Most Answers';
    }
  }

  void _toggleBookmark(ForumQuestion question) {
    setState(() {
      final index = _questions.indexWhere((q) => q.id == question.id);
      if (index != -1) {
        _questions[index] = question.copyWith(isBookmarked: !question.isBookmarked);
      }
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          question.isBookmarked ? 'Removed from bookmarks' : 'Added to bookmarks',
        ),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  void _handleVote(ForumQuestion question, bool isUpvote) {
    setState(() {
      final index = _questions.indexWhere((q) => q.id == question.id);
      if (index != -1) {
        _questions[index] = question.copyWith(
          votes: question.votes + (isUpvote ? 1 : -1),
        );
      }
    });
  }
}
