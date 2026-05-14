/// DailyDrill — Represents a daily drill challenge
class DailyDrill {
  final String id;
  final DateTime date;
  final List<String> questionIds;
  final bool isCompleted;
  final int? score;
  final int xpReward;
  final bool streakBonus;

  DailyDrill({
    required this.id,
    required this.date,
    required this.questionIds,
    required this.isCompleted,
    this.score,
    required this.xpReward,
    required this.streakBonus,
  });

  factory DailyDrill.fromJson(Map<String, dynamic> json) {
    return DailyDrill(
      id: json['id'] as String,
      date: DateTime.parse(json['date'] as String),
      questionIds: (json['questionIds'] as List).map((id) => id as String).toList(),
      isCompleted: json['isCompleted'] as bool? ?? false,
      score: json['score'] as int?,
      xpReward: json['xpReward'] as int,
      streakBonus: json['streakBonus'] as bool? ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'date': date.toIso8601String(),
      'questionIds': questionIds,
      'isCompleted': isCompleted,
      'score': score,
      'xpReward': xpReward,
      'streakBonus': streakBonus,
    };
  }

  int get totalQuestions => questionIds.length;
  double get accuracy => score != null && totalQuestions > 0
      ? (score! / totalQuestions) * 100
      : 0;
}
