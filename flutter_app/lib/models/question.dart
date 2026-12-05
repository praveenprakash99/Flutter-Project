import 'dart:math';

import 'package:html_unescape/html_unescape.dart';

/// Difficulty tiers supported across API requests and local questions.
enum QuizDifficulty {
  easy('Easy', 'easy'),
  medium('Medium', 'medium'),
  hard('Hard', 'hard');

  const QuizDifficulty(this.label, this.apiValue);

  final String label;
  final String apiValue;

  static QuizDifficulty fromString(String value) {
    return QuizDifficulty.values.firstWhere(
      (d) => d.apiValue == value.toLowerCase() || d.label.toLowerCase() == value.toLowerCase(),
      orElse: () => QuizDifficulty.easy,
    );
  }
}

/// Represents a single multiple-choice question with four options.
class QuizQuestion {
  const QuizQuestion({
    required this.id,
    required this.question,
    required this.options,
    required this.correctIndex,
    required this.categoryId,
    required this.difficulty,
    this.isCustom = false,
  }) : assert(options.length == 4, 'QuizQuestion must contain exactly 4 options');

  final String id;
  final String question;
  final List<String> options;
  final int correctIndex;
  final String categoryId;
  final QuizDifficulty difficulty;
  final bool isCustom;

  String get correctAnswer => options[correctIndex];

  /// Builds a [QuizQuestion] from an Open Trivia Database JSON object.
  factory QuizQuestion.fromOpenTdbJson(
    Map<String, dynamic> json, {
    required String categoryId,
    Random? random,
  }) {
    final unescape = HtmlUnescape();
    final correct = unescape.convert(json['correct_answer'] as String? ?? '');
    final incorrectRaw = (json['incorrect_answers'] as List<dynamic>? ?? [])
        .map((item) => unescape.convert(item.toString()))
        .take(3)
        .toList();

    while (incorrectRaw.length < 3) {
      incorrectRaw.add('Option ${incorrectRaw.length + 1}');
    }

    final combined = <String>[correct, ...incorrectRaw];
    combined.shuffle(random ?? Random());
    final correctIdx = combined.indexOf(correct);

    final rawQuestion = unescape.convert(json['question'] as String? ?? '');
    final difficulty = QuizDifficulty.fromString(
      json['difficulty'] as String? ?? 'easy',
    );

    return QuizQuestion(
      id: 'api_${rawQuestion.hashCode}_${DateTime.now().microsecondsSinceEpoch}',
      question: rawQuestion,
      options: combined,
      correctIndex: correctIdx,
      categoryId: categoryId,
      difficulty: difficulty,
      isCustom: false,
    );
  }

  /// Deserializes a locally persisted custom question.
  factory QuizQuestion.fromJson(Map<String, dynamic> json) {
    final rawOptions = (json['options'] as List<dynamic>? ?? [])
        .map((e) => e.toString())
        .toList();
    final safeOptions = List<String>.generate(
      4,
      (index) => index < rawOptions.length ? rawOptions[index] : 'Option ${index + 1}',
    );
    final rawIndex = json['correctIndex'] as int? ?? 0;
    final clampedIndex = rawIndex.clamp(0, 3);

    return QuizQuestion(
      id: json['id'] as String? ?? 'local_${DateTime.now().millisecondsSinceEpoch}',
      question: json['question'] as String? ?? '',
      options: safeOptions,
      correctIndex: clampedIndex,
      categoryId: json['categoryId'] as String? ?? 'general_knowledge',
      difficulty: QuizDifficulty.fromString(json['difficulty'] as String? ?? 'easy'),
      isCustom: json['isCustom'] as bool? ?? true,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'question': question,
      'options': options,
      'correctIndex': correctIndex,
      'categoryId': categoryId,
      'difficulty': difficulty.apiValue,
      'isCustom': isCustom,
    };
  }
}
