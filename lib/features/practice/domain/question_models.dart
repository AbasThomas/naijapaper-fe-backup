/// Question models that match the backend API response
/// 
/// These models are used throughout the practice features
library;

/// Question difficulty levels
enum QuestionDifficulty {
  
  easy,
  
  medium,
  
  hard,
}

/// Question types
enum QuestionType {
  
  mcq,
  
  theory,
}

/// Exam types
enum ExamType {
  
  waec,
  
  jamb,
  
  neco,
  
  postUtme,
  
  ican,
  
  cfa,
  
  cipm,
  
  nim,
  
  custom,
}

/// Subject model

class Subject {
  final String id;
  final String name;
  final List<ExamType> examTypes;
  final int questionCount;
  final double downloadSizeMb;
  final String? versionHash;
  final bool isActive;

  Subject({
    required this.id,
    required this.name,
    required this.examTypes,
    required this.questionCount,
    required this.downloadSizeMb,
    this.versionHash,
    required this.isActive,
  });

  factory Subject.fromJson(Map<String, dynamic> json) {
    return Subject(
      id: json['id'] as String,
      name: json['name'] as String,
      examTypes: (json['examTypes'] as List<dynamic>)
          .map((e) => ExamType.values.byName(e as String))
          .toList(),
      questionCount: json['questionCount'] as int,
      downloadSizeMb: (json['downloadSizeMb'] as num).toDouble(),
      versionHash: json['versionHash'] as String?,
      isActive: json['isActive'] as bool,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'examTypes': examTypes.map((e) => e.name).toList(),
      'questionCount': questionCount,
      'downloadSizeMb': downloadSizeMb,
      if (versionHash != null) 'versionHash': versionHash,
      'isActive': isActive,
    };
  }
}

/// Topic model

class Topic {
  final String id;
  final String subjectId;
  final String name;
  final int syllabusPosition;

  Topic({
    required this.id,
    required this.subjectId,
    required this.name,
    required this.syllabusPosition,
  });

  factory Topic.fromJson(Map<String, dynamic> json) {
    return Topic(
      id: json['id'] as String,
      subjectId: json['subjectId'] as String,
      name: json['name'] as String,
      syllabusPosition: json['syllabusPosition'] as int? ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'subjectId': subjectId,
      'name': name,
      'syllabusPosition': syllabusPosition,
    };
  }
}

/// Question model

class Question {
  final String id;
  final String subjectId;
  final String? topicId;
  final int? year;
  final QuestionDifficulty difficulty;
  final QuestionType type;
  final String questionText;
  final String? optionA;
  final String? optionB;
  final String? optionC;
  final String? optionD;
  final String correctAnswer;
  final String? explanationEn;
  final String? explanationPidgin;
  final String? imageUrl;
  final bool isActive;
  
  // Nested relations (optional, included when requested)
  final Subject? subject;
  final Topic? topic;

  Question({
    required this.id,
    required this.subjectId,
    this.topicId,
    this.year,
    required this.difficulty,
    required this.type,
    required this.questionText,
    this.optionA,
    this.optionB,
    this.optionC,
    this.optionD,
    required this.correctAnswer,
    this.explanationEn,
    this.explanationPidgin,
    this.imageUrl,
    required this.isActive,
    this.subject,
    this.topic,
  });

  factory Question.fromJson(Map<String, dynamic> json) {
    return Question(
      id: json['id'] as String,
      subjectId: json['subjectId'] as String,
      topicId: json['topicId'] as String?,
      year: json['year'] as int?,
      difficulty: QuestionDifficulty.values.byName(json['difficulty'] as String),
      type: QuestionType.values.byName(json['type'] as String),
      questionText: json['questionText'] as String,
      optionA: json['optionA'] as String?,
      optionB: json['optionB'] as String?,
      optionC: json['optionC'] as String?,
      optionD: json['optionD'] as String?,
      correctAnswer: json['correctAnswer'] as String,
      explanationEn: json['explanationEn'] as String?,
      explanationPidgin: json['explanationPidgin'] as String?,
      imageUrl: json['imageUrl'] as String?,
      isActive: json['isActive'] as bool,
      subject: json['subject'] != null ? Subject.fromJson(json['subject']) : null,
      topic: json['topic'] != null ? Topic.fromJson(json['topic']) : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'subjectId': subjectId,
      if (topicId != null) 'topicId': topicId,
      if (year != null) 'year': year,
      'difficulty': difficulty.name,
      'type': type.name,
      'questionText': questionText,
      if (optionA != null) 'optionA': optionA,
      if (optionB != null) 'optionB': optionB,
      if (optionC != null) 'optionC': optionC,
      if (optionD != null) 'optionD': optionD,
      'correctAnswer': correctAnswer,
      if (explanationEn != null) 'explanationEn': explanationEn,
      if (explanationPidgin != null) 'explanationPidgin': explanationPidgin,
      if (imageUrl != null) 'imageUrl': imageUrl,
      'isActive': isActive,
      if (subject != null) 'subject': subject!.toJson(),
      if (topic != null) 'topic': topic!.toJson(),
    };
  }

  /// Get subject name (from nested relation or fallback)
  String get subjectName => subject?.name ?? 'Unknown Subject';

  /// Get topic name (from nested relation or fallback)
  String get topicName => topic?.name ?? 'General';

  /// Get options as a map
  Map<String, String> get optionsMap => {
        if (optionA != null) 'A': optionA!,
        if (optionB != null) 'B': optionB!,
        if (optionC != null) 'C': optionC!,
        if (optionD != null) 'D': optionD!,
      };

  /// Get difficulty as string
  String get difficultyString {
    switch (difficulty) {
      case QuestionDifficulty.easy:
        return 'EASY';
      case QuestionDifficulty.medium:
        return 'MEDIUM';
      case QuestionDifficulty.hard:
        return 'HARD';
    }
  }

  /// Get exam type from subject (if available)
  ExamType? get examType {
    if (subject != null && subject!.examTypes.isNotEmpty) {
      return subject!.examTypes.first;
    }
    return null;
  }
}

/// Questions list response from API

class QuestionsResponse {
  final List<Question> questions;
  final int total;
  final int page;
  final int limit;
  final int totalPages;

  QuestionsResponse({
    required this.questions,
    required this.total,
    required this.page,
    required this.limit,
    required this.totalPages,
  });

  factory QuestionsResponse.fromJson(Map<String, dynamic> json) {
    return QuestionsResponse(
      questions: (json['questions'] as List<dynamic>)
          .map((e) => Question.fromJson(e as Map<String, dynamic>))
          .toList(),
      total: json['total'] as int,
      page: json['page'] as int,
      limit: json['limit'] as int,
      totalPages: json['totalPages'] as int,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'questions': questions.map((e) => e.toJson()).toList(),
      'total': total,
      'page': page,
      'limit': limit,
      'totalPages': totalPages,
    };
  }
}

/// Exam session model

class ExamSession {
  final String id;
  final String userId;
  final ExamType examType;
  final Map<String, dynamic> examConfigJson;
  final List<dynamic> questionsJson;
  final DateTime startedAt;
  final DateTime? submittedAt;
  final double? score;
  final double? percentile;
  final int totalQuestions;
  final int correctCount;
  final int? timeTakenS;
  final String status;
  final bool aiProctorOn;

  ExamSession({
    required this.id,
    required this.userId,
    required this.examType,
    required this.examConfigJson,
    required this.questionsJson,
    required this.startedAt,
    this.submittedAt,
    this.score,
    this.percentile,
    required this.totalQuestions,
    required this.correctCount,
    this.timeTakenS,
    required this.status,
    required this.aiProctorOn,
  });

  factory ExamSession.fromJson(Map<String, dynamic> json) {
    return ExamSession(
      id: json['id'] as String,
      userId: json['userId'] as String,
      examType: ExamType.values.byName(json['examType'] as String),
      examConfigJson: json['examConfigJson'] as Map<String, dynamic>,
      questionsJson: json['questionsJson'] as List<dynamic>,
      startedAt: DateTime.parse(json['startedAt'] as String),
      submittedAt: json['submittedAt'] != null 
          ? DateTime.parse(json['submittedAt'] as String) 
          : null,
      score: json['score'] as double?,
      percentile: json['percentile'] as double?,
      totalQuestions: json['totalQuestions'] as int,
      correctCount: json['correctCount'] as int,
      timeTakenS: json['timeTakenS'] as int?,
      status: json['status'] as String,
      aiProctorOn: json['aiProctorOn'] as bool,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'userId': userId,
      'examType': examType.name,
      'examConfigJson': examConfigJson,
      'questionsJson': questionsJson,
      'startedAt': startedAt.toIso8601String(),
      if (submittedAt != null) 'submittedAt': submittedAt!.toIso8601String(),
      if (score != null) 'score': score,
      if (percentile != null) 'percentile': percentile,
      'totalQuestions': totalQuestions,
      'correctCount': correctCount,
      if (timeTakenS != null) 'timeTakenS': timeTakenS,
      'status': status,
      'aiProctorOn': aiProctorOn,
    };
  }
}

/// Flashcard model

class Flashcard {
  final String id;
  final String deckId;
  final String? questionId;
  final String frontText;
  final String backText;
  final int intervalDays;
  final double easeFactor;
  final DateTime dueDate;
  final int repetitions;

  Flashcard({
    required this.id,
    required this.deckId,
    this.questionId,
    required this.frontText,
    required this.backText,
    required this.intervalDays,
    required this.easeFactor,
    required this.dueDate,
    required this.repetitions,
  });

  factory Flashcard.fromJson(Map<String, dynamic> json) {
    return Flashcard(
      id: json['id'] as String,
      deckId: json['deckId'] as String,
      questionId: json['questionId'] as String?,
      frontText: json['frontText'] as String,
      backText: json['backText'] as String,
      intervalDays: json['intervalDays'] as int,
      easeFactor: (json['easeFactor'] as num).toDouble(),
      dueDate: DateTime.parse(json['dueDate'] as String),
      repetitions: json['repetitions'] as int,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'deckId': deckId,
      if (questionId != null) 'questionId': questionId,
      'frontText': frontText,
      'backText': backText,
      'intervalDays': intervalDays,
      'easeFactor': easeFactor,
      'dueDate': dueDate.toIso8601String(),
      'repetitions': repetitions,
    };
  }

  /// Check if card is due for review
  bool get isDue => DateTime.now().isAfter(dueDate);
}

/// Flashcard deck model

class FlashcardDeck {
  final String id;
  final String userId;
  final String? subjectId;
  final String name;
  final bool isAiGenerated;
  final DateTime createdAt;
  final List<Flashcard>? cards;

  FlashcardDeck({
    required this.id,
    required this.userId,
    this.subjectId,
    required this.name,
    required this.isAiGenerated,
    required this.createdAt,
    this.cards,
  });

  factory FlashcardDeck.fromJson(Map<String, dynamic> json) {
    return FlashcardDeck(
      id: json['id'] as String,
      userId: json['userId'] as String,
      subjectId: json['subjectId'] as String?,
      name: json['name'] as String,
      isAiGenerated: json['isAiGenerated'] as bool,
      createdAt: DateTime.parse(json['createdAt'] as String),
      cards: json['cards'] != null
          ? (json['cards'] as List<dynamic>)
              .map((e) => Flashcard.fromJson(e as Map<String, dynamic>))
              .toList()
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'userId': userId,
      if (subjectId != null) 'subjectId': subjectId,
      'name': name,
      'isAiGenerated': isAiGenerated,
      'createdAt': createdAt.toIso8601String(),
      if (cards != null) 'cards': cards!.map((e) => e.toJson()).toList(),
    };
  }
}

/// Flashcards due today response

class FlashcardsDueResponse {
  final List<Flashcard> cards;
  final int totalDue;

  FlashcardsDueResponse({
    required this.cards,
    required this.totalDue,
  });

  factory FlashcardsDueResponse.fromJson(Map<String, dynamic> json) {
    return FlashcardsDueResponse(
      cards: (json['cards'] as List<dynamic>)
          .map((e) => Flashcard.fromJson(e as Map<String, dynamic>))
          .toList(),
      totalDue: json['totalDue'] as int,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'cards': cards.map((e) => e.toJson()).toList(),
      'totalDue': totalDue,
    };
  }
}

/// Create flashcard request

class CreateFlashcardRequest {
  final String deckId;
  final String? questionId;
  final String frontText;
  final String backText;

  CreateFlashcardRequest({
    required this.deckId,
    this.questionId,
    required this.frontText,
    required this.backText,
  });

  factory CreateFlashcardRequest.fromJson(Map<String, dynamic> json) {
    return CreateFlashcardRequest(
      deckId: json['deckId'] as String,
      questionId: json['questionId'] as String?,
      frontText: json['frontText'] as String,
      backText: json['backText'] as String,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'deckId': deckId,
      if (questionId != null) 'questionId': questionId,
      'frontText': frontText,
      'backText': backText,
    };
  }
}

/// Update flashcard review request (Leitner system)

class UpdateFlashcardReviewRequest {
  final int rating; // 1=Again, 2=Hard, 3=Good, 4=Easy

  UpdateFlashcardReviewRequest({
    required this.rating,
  });

  factory UpdateFlashcardReviewRequest.fromJson(Map<String, dynamic> json) {
    return UpdateFlashcardReviewRequest(
      rating: json['rating'] as int,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'rating': rating,
    };
  }
}

/// User profile update request

class UpdateUserProfileRequest {
  final String? name;
  final String? school;
  final String? state;
  final ExamType? examTarget;
  final DateTime? examDate;
  final String? languagePref; // ENGLISH, PIDGIN, BOTH

  UpdateUserProfileRequest({
    this.name,
    this.school,
    this.state,
    this.examTarget,
    this.examDate,
    this.languagePref,
  });

  factory UpdateUserProfileRequest.fromJson(Map<String, dynamic> json) {
    return UpdateUserProfileRequest(
      name: json['name'] as String?,
      school: json['school'] as String?,
      state: json['state'] as String?,
      examTarget: json['examTarget'] != null 
          ? ExamType.values.byName(json['examTarget'] as String)
          : null,
      examDate: json['examDate'] != null 
          ? DateTime.parse(json['examDate'] as String)
          : null,
      languagePref: json['languagePref'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      if (name != null) 'name': name,
      if (school != null) 'school': school,
      if (state != null) 'state': state,
      if (examTarget != null) 'examTarget': examTarget!.name,
      if (examDate != null) 'examDate': examDate!.toIso8601String(),
      if (languagePref != null) 'languagePref': languagePref,
    };
  }
}

/// Leaderboard entry

class LeaderboardEntry {
  final String userId;
  final String name;
  final String? avatarUrl;
  final int xpTotal;
  final int rank;
  final String? school;

  LeaderboardEntry({
    required this.userId,
    required this.name,
    this.avatarUrl,
    required this.xpTotal,
    required this.rank,
    this.school,
  });

  factory LeaderboardEntry.fromJson(Map<String, dynamic> json) {
    return LeaderboardEntry(
      userId: json['userId'] as String,
      name: json['name'] as String,
      avatarUrl: json['avatarUrl'] as String?,
      xpTotal: json['xpTotal'] as int,
      rank: json['rank'] as int,
      school: json['school'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'userId': userId,
      'name': name,
      if (avatarUrl != null) 'avatarUrl': avatarUrl,
      'xpTotal': xpTotal,
      'rank': rank,
      if (school != null) 'school': school,
    };
  }
}

/// Leaderboard response

class LeaderboardResponse {
  final List<LeaderboardEntry> entries;
  final LeaderboardEntry? currentUser;

  LeaderboardResponse({
    required this.entries,
    this.currentUser,
  });

  factory LeaderboardResponse.fromJson(Map<String, dynamic> json) {
    return LeaderboardResponse(
      entries: (json['entries'] as List<dynamic>)
          .map((e) => LeaderboardEntry.fromJson(e as Map<String, dynamic>))
          .toList(),
      currentUser: json['currentUser'] != null
          ? LeaderboardEntry.fromJson(json['currentUser'] as Map<String, dynamic>)
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'entries': entries.map((e) => e.toJson()).toList(),
      if (currentUser != null) 'currentUser': currentUser!.toJson(),
    };
  }
}
