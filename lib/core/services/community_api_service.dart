import 'package:dio/dio.dart';
import '../network/dio_client.dart';

/// API service for community features (study groups, forum, live rooms)
/// Note: Real-time group chat uses WebSocket (socket_service.dart)
class CommunityApiService {
  final DioClient _dioClient;

  CommunityApiService(this._dioClient);

  // ==================== STUDY GROUPS ====================

  /// Get list of study groups
  /// 
  /// Parameters:
  /// - examType: Filter by exam (e.g., 'WAEC', 'JAMB')
  /// - subjectId: Filter by subject
  /// - limit: Max results (default 20)
  Future<List<StudyGroup>> getGroups({
    String? examType,
    String? subjectId,
    int limit = 20,
  }) async {
    try {
      final response = await _dioClient.get(
        '/groups',
        queryParameters: {
          if (examType != null) 'examType': examType,
          if (subjectId != null) 'subjectId': subjectId,
          'limit': limit,
        },
      );
      
      if (response.data is List) {
        return (response.data as List)
            .map((json) => StudyGroup.fromJson(json))
            .toList();
      }
      
      return [];
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  /// Create a new study group (premium feature)
  Future<StudyGroup> createGroup({
    required String name,
    required String examType,
    String? subjectId,
  }) async {
    try {
      final response = await _dioClient.post(
        '/groups',
        data: {
          'name': name,
          'examType': examType,
          if (subjectId != null) 'subjectId': subjectId,
        },
      );
      return StudyGroup.fromJson(response.data);
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  /// Get paginated message history for a group
  /// 
  /// Real-time messages come via WebSocket
  /// This is for loading history when opening a group
  Future<GroupMessageHistory> getGroupMessages(
    String groupId, {
    String? cursor,
    int limit = 50,
  }) async {
    try {
      final response = await _dioClient.get(
        '/groups/$groupId/messages',
        queryParameters: {
          if (cursor != null) 'cursor': cursor,
          'limit': limit,
        },
      );
      return GroupMessageHistory.fromJson(response.data);
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  /// Join a study group
  Future<void> joinGroup(String groupId) async {
    try {
      await _dioClient.post('/groups/$groupId/join');
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  /// Leave a study group
  Future<void> leaveGroup(String groupId) async {
    try {
      await _dioClient.post('/groups/$groupId/leave');
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  // ==================== FORUM ====================

  /// Get paginated forum questions
  /// 
  /// Parameters:
  /// - subjectId: Filter by subject
  /// - filter: 'all', 'unanswered', or 'hot'
  /// - q: Search query
  /// - page: Page number (default 1)
  /// - limit: Items per page (default 20)
  Future<PaginatedForumQuestions> getForumQuestions({
    String? subjectId,
    String filter = 'all',
    String? searchQuery,
    int page = 1,
    int limit = 20,
  }) async {
    try {
      final response = await _dioClient.get(
        '/forums/questions',
        queryParameters: {
          if (subjectId != null) 'subjectId': subjectId,
          'filter': filter,
          if (searchQuery != null) 'q': searchQuery,
          'page': page,
          'limit': limit,
        },
      );
      return PaginatedForumQuestions.fromJson(response.data);
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  /// Post a new forum question
  Future<ForumQuestion> createForumQuestion({
    required String title,
    required String body,
    String? subjectId,
    List<String>? tags,
  }) async {
    try {
      final response = await _dioClient.post(
        '/forums/questions',
        data: {
          'title': title,
          'body': body,
          if (subjectId != null) 'subjectId': subjectId,
          if (tags != null) 'tags': tags,
        },
      );
      return ForumQuestion.fromJson(response.data);
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  /// Get a forum question with all answers
  Future<ForumQuestionDetail> getForumQuestion(String questionId) async {
    try {
      final response = await _dioClient.get('/forums/questions/$questionId');
      return ForumQuestionDetail.fromJson(response.data);
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  /// Post an answer to a forum question
  Future<ForumAnswer> postAnswer({
    required String questionId,
    required String body,
  }) async {
    try {
      final response = await _dioClient.post(
        '/forums/questions/$questionId/answers',
        data: {'body': body},
      );
      return ForumAnswer.fromJson(response.data);
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  /// Vote on a forum answer
  /// 
  /// Parameters:
  /// - answerId: Answer UUID
  /// - vote: 1 for upvote, -1 for downvote
  Future<void> voteAnswer(String answerId, int vote) async {
    try {
      await _dioClient.post(
        '/forums/answers/$answerId/vote',
        data: {'vote': vote},
      );
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  /// Vote on a forum question
  Future<void> voteQuestion(String questionId, int vote) async {
    try {
      await _dioClient.post(
        '/forums/questions/$questionId/vote',
        data: {'vote': vote},
      );
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  /// Mark an answer as accepted (question author only)
  Future<void> acceptAnswer(String answerId) async {
    try {
      await _dioClient.post('/forums/answers/$answerId/accept');
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  /// Get top 5 trending forum questions
  Future<List<ForumQuestion>> getTrendingQuestions() async {
    try {
      final response = await _dioClient.get('/forums/trending');
      
      if (response.data is List) {
        return (response.data as List)
            .map((json) => ForumQuestion.fromJson(json))
            .toList();
      }
      
      return [];
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  // ==================== LIVE ROOMS (v1.1) ====================

  /// Get upcoming live study rooms
  /// 
  /// Note: This is a v1.1 feature requiring Agora/LiveKit integration
  Future<List<LiveRoom>> getUpcomingLiveRooms() async {
    try {
      final response = await _dioClient.get('/live-rooms/upcoming');
      
      if (response.data is List) {
        return (response.data as List)
            .map((json) => LiveRoom.fromJson(json))
            .toList();
      }
      
      return [];
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  Exception _handleError(DioException e) {
    if (e.response?.statusCode == 403) {
      return Exception('Premium feature. Upgrade to access.');
    }
    if (e.response?.statusCode == 404) {
      return Exception('Resource not found');
    }
    return Exception(e.message ?? 'Community service error');
  }
}

// ==================== MODELS ====================

/// Study group model
class StudyGroup {
  final String id;
  final String name;
  final String examType;
  final String? subjectId;
  final String? subjectName;
  final int memberCount;
  final int activeCount;
  final DateTime createdAt;
  final bool isMember;

  StudyGroup({
    required this.id,
    required this.name,
    required this.examType,
    this.subjectId,
    this.subjectName,
    required this.memberCount,
    required this.activeCount,
    required this.createdAt,
    required this.isMember,
  });

  factory StudyGroup.fromJson(Map<String, dynamic> json) {
    return StudyGroup(
      id: json['id'] as String,
      name: json['name'] as String,
      examType: json['examType'] as String,
      subjectId: json['subjectId'] as String?,
      subjectName: json['subjectName'] as String?,
      memberCount: json['memberCount'] as int,
      activeCount: json['activeCount'] as int? ?? 0,
      createdAt: DateTime.parse(json['createdAt'] as String),
      isMember: json['isMember'] as bool? ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'examType': examType,
      if (subjectId != null) 'subjectId': subjectId,
      if (subjectName != null) 'subjectName': subjectName,
      'memberCount': memberCount,
      'activeCount': activeCount,
      'createdAt': createdAt.toIso8601String(),
      'isMember': isMember,
    };
  }
}

/// Group message history model
class GroupMessageHistory {
  final List<GroupMessageItem> messages;
  final String? nextCursor;
  final bool hasMore;

  GroupMessageHistory({
    required this.messages,
    this.nextCursor,
    required this.hasMore,
  });

  factory GroupMessageHistory.fromJson(Map<String, dynamic> json) {
    return GroupMessageHistory(
      messages: (json['messages'] as List)
          .map((m) => GroupMessageItem.fromJson(m))
          .toList(),
      nextCursor: json['nextCursor'] as String?,
      hasMore: json['hasMore'] as bool? ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'messages': messages.map((m) => m.toJson()).toList(),
      if (nextCursor != null) 'nextCursor': nextCursor,
      'hasMore': hasMore,
    };
  }
}

/// Group message item model
class GroupMessageItem {
  final String id;
  final String senderId;
  final String senderName;
  final String? senderAvatar;
  final String content;
  final String type; // TEXT, QUESTION_CARD, AI_FACT_CHECK
  final DateTime createdAt;

  GroupMessageItem({
    required this.id,
    required this.senderId,
    required this.senderName,
    this.senderAvatar,
    required this.content,
    required this.type,
    required this.createdAt,
  });

  factory GroupMessageItem.fromJson(Map<String, dynamic> json) {
    return GroupMessageItem(
      id: json['id'] as String,
      senderId: json['senderId'] as String,
      senderName: json['senderName'] as String,
      senderAvatar: json['senderAvatar'] as String?,
      content: json['content'] as String,
      type: json['type'] as String,
      createdAt: DateTime.parse(json['createdAt'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'senderId': senderId,
      'senderName': senderName,
      if (senderAvatar != null) 'senderAvatar': senderAvatar,
      'content': content,
      'type': type,
      'createdAt': createdAt.toIso8601String(),
    };
  }
}

/// Forum question model (list view)
class ForumQuestion {
  final String id;
  final String title;
  final String body;
  final String authorId;
  final String authorName;
  final String? authorAvatar;
  final String? subjectName;
  final List<String> tags;
  final int voteCount;
  final int answerCount;
  final bool hasAcceptedAnswer;
  final DateTime createdAt;

  ForumQuestion({
    required this.id,
    required this.title,
    required this.body,
    required this.authorId,
    required this.authorName,
    this.authorAvatar,
    this.subjectName,
    required this.tags,
    required this.voteCount,
    required this.answerCount,
    required this.hasAcceptedAnswer,
    required this.createdAt,
  });

  factory ForumQuestion.fromJson(Map<String, dynamic> json) {
    return ForumQuestion(
      id: json['id'] as String,
      title: json['title'] as String,
      body: json['body'] as String,
      authorId: json['authorId'] as String,
      authorName: json['authorName'] as String,
      authorAvatar: json['authorAvatar'] as String?,
      subjectName: json['subjectName'] as String?,
      tags: (json['tags'] as List?)?.cast<String>() ?? [],
      voteCount: json['voteCount'] as int? ?? 0,
      answerCount: json['answerCount'] as int? ?? 0,
      hasAcceptedAnswer: json['hasAcceptedAnswer'] as bool? ?? false,
      createdAt: DateTime.parse(json['createdAt'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'body': body,
      'authorId': authorId,
      'authorName': authorName,
      if (authorAvatar != null) 'authorAvatar': authorAvatar,
      if (subjectName != null) 'subjectName': subjectName,
      'tags': tags,
      'voteCount': voteCount,
      'answerCount': answerCount,
      'hasAcceptedAnswer': hasAcceptedAnswer,
      'createdAt': createdAt.toIso8601String(),
    };
  }
}

/// Forum question detail model (with answers)
class ForumQuestionDetail extends ForumQuestion {
  final List<ForumAnswer> answers;

  ForumQuestionDetail({
    required super.id,
    required super.title,
    required super.body,
    required super.authorId,
    required super.authorName,
    super.authorAvatar,
    super.subjectName,
    required super.tags,
    required super.voteCount,
    required super.answerCount,
    required super.hasAcceptedAnswer,
    required super.createdAt,
    required this.answers,
  });

  factory ForumQuestionDetail.fromJson(Map<String, dynamic> json) {
    return ForumQuestionDetail(
      id: json['id'] as String,
      title: json['title'] as String,
      body: json['body'] as String,
      authorId: json['authorId'] as String,
      authorName: json['authorName'] as String,
      authorAvatar: json['authorAvatar'] as String?,
      subjectName: json['subjectName'] as String?,
      tags: (json['tags'] as List?)?.cast<String>() ?? [],
      voteCount: json['voteCount'] as int? ?? 0,
      answerCount: json['answerCount'] as int? ?? 0,
      hasAcceptedAnswer: json['hasAcceptedAnswer'] as bool? ?? false,
      createdAt: DateTime.parse(json['createdAt'] as String),
      answers: (json['answers'] as List?)
              ?.map((a) => ForumAnswer.fromJson(a))
              .toList() ??
          [],
    );
  }

  @override
  Map<String, dynamic> toJson() {
    final json = super.toJson();
    json['answers'] = answers.map((a) => a.toJson()).toList();
    return json;
  }
}

/// Forum answer model
class ForumAnswer {
  final String id;
  final String body;
  final String authorId;
  final String authorName;
  final String? authorAvatar;
  final int voteCount;
  final bool isAccepted;
  final DateTime createdAt;

  ForumAnswer({
    required this.id,
    required this.body,
    required this.authorId,
    required this.authorName,
    this.authorAvatar,
    required this.voteCount,
    required this.isAccepted,
    required this.createdAt,
  });

  factory ForumAnswer.fromJson(Map<String, dynamic> json) {
    return ForumAnswer(
      id: json['id'] as String,
      body: json['body'] as String,
      authorId: json['authorId'] as String,
      authorName: json['authorName'] as String,
      authorAvatar: json['authorAvatar'] as String?,
      voteCount: json['voteCount'] as int? ?? 0,
      isAccepted: json['isAccepted'] as bool? ?? false,
      createdAt: DateTime.parse(json['createdAt'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'body': body,
      'authorId': authorId,
      'authorName': authorName,
      if (authorAvatar != null) 'authorAvatar': authorAvatar,
      'voteCount': voteCount,
      'isAccepted': isAccepted,
      'createdAt': createdAt.toIso8601String(),
    };
  }
}

/// Paginated forum questions model
class PaginatedForumQuestions {
  final List<ForumQuestion> questions;
  final int total;
  final int page;
  final int limit;
  final int totalPages;

  PaginatedForumQuestions({
    required this.questions,
    required this.total,
    required this.page,
    required this.limit,
    required this.totalPages,
  });

  factory PaginatedForumQuestions.fromJson(Map<String, dynamic> json) {
    return PaginatedForumQuestions(
      questions: (json['questions'] as List)
          .map((q) => ForumQuestion.fromJson(q))
          .toList(),
      total: json['total'] as int,
      page: json['page'] as int,
      limit: json['limit'] as int,
      totalPages: json['totalPages'] as int,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'questions': questions.map((q) => q.toJson()).toList(),
      'total': total,
      'page': page,
      'limit': limit,
      'totalPages': totalPages,
    };
  }

  bool get hasNextPage => page < totalPages;
  bool get hasPreviousPage => page > 1;
}

/// Live room model (v1.1 feature)
class LiveRoom {
  final String id;
  final String title;
  final String hostName;
  final String? subjectName;
  final DateTime scheduledAt;
  final int participantCount;
  final int maxParticipants;

  LiveRoom({
    required this.id,
    required this.title,
    required this.hostName,
    this.subjectName,
    required this.scheduledAt,
    required this.participantCount,
    required this.maxParticipants,
  });

  factory LiveRoom.fromJson(Map<String, dynamic> json) {
    return LiveRoom(
      id: json['id'] as String,
      title: json['title'] as String,
      hostName: json['hostName'] as String,
      subjectName: json['subjectName'] as String?,
      scheduledAt: DateTime.parse(json['scheduledAt'] as String),
      participantCount: json['participantCount'] as int? ?? 0,
      maxParticipants: json['maxParticipants'] as int? ?? 50,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'hostName': hostName,
      if (subjectName != null) 'subjectName': subjectName,
      'scheduledAt': scheduledAt.toIso8601String(),
      'participantCount': participantCount,
      'maxParticipants': maxParticipants,
    };
  }

  bool get isFull => participantCount >= maxParticipants;
}
