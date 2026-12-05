import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/question.dart';
import '../models/quiz_result.dart';

/// Handles local persistence of custom questions and quiz score history
/// using [SharedPreferences].
class LocalStorageService {
  static const String _customQuestionsKey = 'pulse_quiz_custom_questions_v1';
  static const String _quizScoresKey = 'pulse_quiz_scores_v1';

  /// Loads all user-created questions saved on this device.
  Future<List<QuizQuestion>> loadCustomQuestions() async {
    final prefs = await SharedPreferences.getInstance();
    final rawList = prefs.getStringList(_customQuestionsKey) ?? const [];

    final questions = <QuizQuestion>[];
    for (final item in rawList) {
      try {
        final decoded = jsonDecode(item) as Map<String, dynamic>;
        questions.add(QuizQuestion.fromJson(decoded));
      } catch (_) {
        // Ignore malformed entries gracefully instead of crashing.
      }
    }
    return questions;
  }

  /// Appends a new custom question and persists the updated list.
  Future<void> saveCustomQuestion(QuizQuestion question) async {
    final existing = await loadCustomQuestions();
    final updated = [question, ...existing];
    await _writeQuestions(updated);
  }

  /// Removes a custom question by [id].
  Future<void> deleteCustomQuestion(String id) async {
    final existing = await loadCustomQuestions();
    final updated = existing.where((q) => q.id != id).toList();
    await _writeQuestions(updated);
  }

  Future<void> _writeQuestions(List<QuizQuestion> questions) async {
    final prefs = await SharedPreferences.getInstance();
    final encoded = questions.map((q) => jsonEncode(q.toJson())).toList();
    await prefs.setStringList(_customQuestionsKey, encoded);
  }

  /// Loads all recorded quiz results, sorted newest first.
  Future<List<QuizResult>> loadQuizResults() async {
    final prefs = await SharedPreferences.getInstance();
    final rawList = prefs.getStringList(_quizScoresKey) ?? const [];

    final results = <QuizResult>[];
    for (final item in rawList) {
      try {
        final decoded = jsonDecode(item) as Map<String, dynamic>;
        results.add(QuizResult.fromJson(decoded));
      } catch (_) {
        // Ignore corrupted entries safely.
      }
    }
    results.sort((a, b) => b.completedAt.compareTo(a.completedAt));
    return results;
  }

  /// Saves a completed quiz result to persistent storage.
  Future<void> saveQuizResult(QuizResult result) async {
    final existing = await loadQuizResults();
    final updated = [result, ...existing];
    final prefs = await SharedPreferences.getInstance();
    final encoded = updated.map((r) => jsonEncode(r.toJson())).toList();
    await prefs.setStringList(_quizScoresKey, encoded);
  }

  /// Clears all saved score history.
  Future<void> clearQuizResults() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_quizScoresKey);
  }
}
