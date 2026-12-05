import 'question.dart';

/// Persisted summary of a completed quiz session.
class QuizResult {
  const QuizResult({
    required this.id,
    required this.categoryId,
    required this.categoryName,
    required this.difficulty,
    required this.totalQuestions,
    required this.correctAnswers,
    required this.wrongAnswers,
    required this.score,
    required this.percentage,
    required this.timeTakenSeconds,
    required this.completedAt,
  });

  final String id;
  final String categoryId;
  final String categoryName;
  final QuizDifficulty difficulty;
  final int totalQuestions;
  final int correctAnswers;
  final int wrongAnswers;
  final int score;
  final double percentage;
  final int timeTakenSeconds;
  final DateTime completedAt;

  String get formattedDuration {
    final minutes = (timeTakenSeconds ~/ 60).toString().padLeft(2, '0');
    final seconds = (timeTakenSeconds % 60).toString().padLeft(2, '0');
    return '$minutes:$seconds';
  }

  String get performanceMessage {
    if (percentage >= 90) {
      return 'Outstanding mastery! You nailed almost every concept.';
    } else if (percentage >= 75) {
      return 'Great job! Solid command over this topic.';
    } else if (percentage >= 50) {
      return 'Good effort! A quick review will push your score higher.';
    } else {
      return 'Keep practicing! Every attempt builds sharper instincts.';
    }
  }

  factory QuizResult.fromJson(Map<String, dynamic> json) {
    return QuizResult(
      id: json['id'] as String? ?? '',
      categoryId: json['categoryId'] as String? ?? 'general_knowledge',
      categoryName: json['categoryName'] as String? ?? 'General Knowledge',
      difficulty: QuizDifficulty.fromString(json['difficulty'] as String? ?? 'easy'),
      totalQuestions: json['totalQuestions'] as int? ?? 0,
      correctAnswers: json['correctAnswers'] as int? ?? 0,
      wrongAnswers: json['wrongAnswers'] as int? ?? 0,
      score: json['score'] as int? ?? 0,
      percentage: (json['percentage'] as num?)?.toDouble() ?? 0.0,
      timeTakenSeconds: json['timeTakenSeconds'] as int? ?? 0,
      completedAt: DateTime.tryParse(json['completedAt'] as String? ?? '') ??
          DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'categoryId': categoryId,
      'categoryName': categoryName,
      'difficulty': difficulty.apiValue,
      'totalQuestions': totalQuestions,
      'correctAnswers': correctAnswers,
      'wrongAnswers': wrongAnswers,
      'score': score,
      'percentage': percentage,
      'timeTakenSeconds': timeTakenSeconds,
      'completedAt': completedAt.toIso8601String(),
    };
  }
}
