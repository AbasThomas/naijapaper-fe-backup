/// Enhanced forum models for questions, answers, and interactions

class ForumQuestion {
  final String id;
  final String title;
  final String body;
  final String authorId;
  final String authorName;
  final String authorAvatar;
  final DateTime createdAt;
  final List<String> tags;
  final int votes;
  final int views;
  final int answerCount;
  final bool isAiVerified;
  final bool hasAcceptedAnswer;
  final bool isBookmarked;
  final bool isPinned;
  final QuestionStatus status;
  final List<String> attachments;

  const ForumQuestion({
    required this.id,
    required this.title,
    required this.body,
    required this.authorId,
    required this.authorName,
    required this.authorAvatar,
    required this.createdAt,
    this.tags = const [],
    this.votes = 0,
    this.views = 0,
    this.answerCount = 0,
    this.isAiVerified = false,
    this.hasAcceptedAnswer = false,
    this.isBookmarked = false,
    this.isPinned = false,
    this.status = QuestionStatus.open,
    this.attachments = const [],
  });

  ForumQuestion copyWith({
    String? id,
    String? title,
    String? body,
    String? authorId,
    String? authorName,
    String? authorAvatar,
    DateTime? createdAt,
    List<String>? tags,
    int? votes,
    int? views,
    int? answerCount,
    bool? isAiVerified,
    bool? hasAcceptedAnswer,
    bool? isBookmarked,
    bool? isPinned,
    QuestionStatus? status,
    List<String>? attachments,
  }) {
    return ForumQuestion(
      id: id ?? this.id,
      title: title ?? this.title,
      body: body ?? this.body,
      authorId: authorId ?? this.authorId,
      authorName: authorName ?? this.authorName,
      authorAvatar: authorAvatar ?? this.authorAvatar,
      createdAt: createdAt ?? this.createdAt,
      tags: tags ?? this.tags,
      votes: votes ?? this.votes,
      views: views ?? this.views,
      answerCount: answerCount ?? this.answerCount,
      isAiVerified: isAiVerified ?? this.isAiVerified,
      hasAcceptedAnswer: hasAcceptedAnswer ?? this.hasAcceptedAnswer,
      isBookmarked: isBookmarked ?? this.isBookmarked,
      isPinned: isPinned ?? this.isPinned,
      status: status ?? this.status,
      attachments: attachments ?? this.attachments,
    );
  }
}

class ForumAnswer {
  final String id;
  final String questionId;
  final String body;
  final String authorId;
  final String authorName;
  final String authorAvatar;
  final DateTime createdAt;
  final int votes;
  final bool isAiGenerated;
  final bool isAccepted;
  final bool isEdited;
  final List<ForumComment> comments;
  final List<String> attachments;

  const ForumAnswer({
    required this.id,
    required this.questionId,
    required this.body,
    required this.authorId,
    required this.authorName,
    required this.authorAvatar,
    required this.createdAt,
    this.votes = 0,
    this.isAiGenerated = false,
    this.isAccepted = false,
    this.isEdited = false,
    this.comments = const [],
    this.attachments = const [],
  });

  ForumAnswer copyWith({
    String? id,
    String? questionId,
    String? body,
    String? authorId,
    String? authorName,
    String? authorAvatar,
    DateTime? createdAt,
    int? votes,
    bool? isAiGenerated,
    bool? isAccepted,
    bool? isEdited,
    List<ForumComment>? comments,
    List<String>? attachments,
  }) {
    return ForumAnswer(
      id: id ?? this.id,
      questionId: questionId ?? this.questionId,
      body: body ?? this.body,
      authorId: authorId ?? this.authorId,
      authorName: authorName ?? this.authorName,
      authorAvatar: authorAvatar ?? this.authorAvatar,
      createdAt: createdAt ?? this.createdAt,
      votes: votes ?? this.votes,
      isAiGenerated: isAiGenerated ?? this.isAiGenerated,
      isAccepted: isAccepted ?? this.isAccepted,
      isEdited: isEdited ?? this.isEdited,
      comments: comments ?? this.comments,
      attachments: attachments ?? this.attachments,
    );
  }
}

class ForumComment {
  final String id;
  final String answerId;
  final String body;
  final String authorId;
  final String authorName;
  final String authorAvatar;
  final DateTime createdAt;
  final int votes;

  const ForumComment({
    required this.id,
    required this.answerId,
    required this.body,
    required this.authorId,
    required this.authorName,
    required this.authorAvatar,
    required this.createdAt,
    this.votes = 0,
  });
}

enum QuestionStatus {
  open,
  answered,
  closed,
  duplicate,
}

enum ForumFilter {
  all,
  unanswered,
  myQuestions,
  bookmarked,
  hot,
  trending,
}

enum ForumSort {
  newest,
  votes,
  views,
  answers,
}
