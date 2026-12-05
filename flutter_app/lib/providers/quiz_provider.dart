import 'package:flutter/foundation.dart';

import '../models/question.dart';
import '../models/quiz_category.dart';
import '../models/quiz_result.dart';
import '../services/local_storage_service.dart';
import '../services/quiz_api_service.dart';

enum LoadStatus { idle, loading, data, empty, error }

/// Central application state managed via [ChangeNotifier] and Provider.
class QuizProvider extends ChangeNotifier {
  QuizProvider({
    LocalStorageService? storageService,
    QuizApiService? apiService,
  })  : _storageService = storageService ?? LocalStorageService(),
        _apiService = apiService ?? QuizApiService();

  final LocalStorageService _storageService;
  final QuizApiService _apiService;

  bool _isInitialized = false;
  bool _isBootstrapping = false;
  String? _bootstrapError;

  List<QuizQuestion> _customQuestions = [];
  List<QuizResult> _scoreHistory = [];

  // Active quiz session state
  LoadStatus _quizStatus = LoadStatus.idle;
  String? _quizErrorMessage;
  bool _isOfflineFallback = false;
  QuizCategory _activeCategory = QuizCategory.catalog.first;
  QuizDifficulty _activeDifficulty = QuizDifficulty.easy;
  int _requestedCount = 10;
  List<QuizQuestion> _activeQuestions = [];

  bool get isInitialized => _isInitialized;
  bool get isBootstrapping => _isBootstrapping;
  String? get bootstrapError => _bootstrapError;

  List<QuizQuestion> get customQuestions => List.unmodifiable(_customQuestions);
  List<QuizResult> get scoreHistory => List.unmodifiable(_scoreHistory);

  LoadStatus get quizStatus => _quizStatus;
  String? get quizErrorMessage => _quizErrorMessage;
  bool get isOfflineFallback => _isOfflineFallback;
  QuizCategory get activeCategory => _activeCategory;
  QuizDifficulty get activeDifficulty => _activeDifficulty;
  int get requestedCount => _requestedCount;
  List<QuizQuestion> get activeQuestions => List.unmodifiable(_activeQuestions);

  /// Highest score recorded across all completed quizzes.
  QuizResult? get bestResult {
    if (_scoreHistory.isEmpty) return null;
    return _scoreHistory.reduce((best, current) {
      if (current.percentage > best.percentage) return current;
      if (current.percentage == best.percentage && current.score > best.score) {
        return current;
      }
      return best;
    });
  }

  /// Most recent quiz attempts (up to 5) for the Home screen.
  List<QuizResult> get recentResults => _scoreHistory.take(5).toList();

  /// Number of locally saved custom questions for [categoryId].
  int customCountForCategory(String categoryId) {
    return _customQuestions.where((q) => q.categoryId == categoryId).length;
  }

  /// Loads persisted custom questions and score history once at startup.
  Future<void> initialize() async {
    if (_isBootstrapping) return;
    _isBootstrapping = true;
    _bootstrapError = null;
    notifyListeners();

    try {
      final results = await Future.wait([
        _storageService.loadCustomQuestions(),
        _storageService.loadQuizResults(),
      ]);
      _customQuestions = results[0] as List<QuizQuestion>;
      _scoreHistory = results[1] as List<QuizResult>;
      _isInitialized = true;
    } catch (e) {
      _bootstrapError = 'Failed to load local quiz data: $e';
    } finally {
      _isBootstrapping = false;
      notifyListeners();
    }
  }

  /// Reloads score history from disk (used on Best Scores pull-to-refresh).
  Future<void> refreshScores() async {
    _scoreHistory = await _storageService.loadQuizResults();
    notifyListeners();
  }

  /// Starts or retries loading questions for a quiz session.
  /// Combines matching local custom questions with live OpenTDB API questions.
  Future<void> startQuiz({
    required QuizCategory category,
    required QuizDifficulty difficulty,
    required int questionCount,
  }) async {
    _activeCategory = category;
    _activeDifficulty = difficulty;
    _requestedCount = questionCount;
    _quizStatus = LoadStatus.loading;
    _quizErrorMessage = null;
    _isOfflineFallback = false;
    _activeQuestions = [];
    notifyListeners();

    // 1. Gather user-created local questions matching this category & difficulty,
    //    or same category with any difficulty if needed.
    final exactLocal = _customQuestions
        .where((q) => q.categoryId == category.id && q.difficulty == difficulty)
        .toList();
    final otherLocal = _customQuestions
        .where((q) => q.categoryId == category.id && q.difficulty != difficulty)
        .toList();
    final localPool = [...exactLocal, ...otherLocal]..shuffle();

    final selectedLocal = localPool.take(questionCount).toList();
    final remainingNeeded = questionCount - selectedLocal.length;

    if (remainingNeeded <= 0) {
      _activeQuestions = selectedLocal;
      _quizStatus = LoadStatus.data;
      notifyListeners();
      return;
    }

    // 2. Fetch remaining questions from Open Trivia Database API.
    try {
      final apiQuestions = await _apiService.fetchQuestions(
        category: category,
        difficulty: difficulty,
        amount: remainingNeeded,
      );

      final combined = [...selectedLocal, ...apiQuestions];
      if (combined.isEmpty) {
        _quizStatus = LoadStatus.empty;
        _quizErrorMessage =
            'No questions found for ${category.name} (${difficulty.label}). Try another difficulty or add custom questions.';
      } else {
        _activeQuestions = combined;
        _quizStatus = LoadStatus.data;
      }
    } on QuizApiException catch (e) {
      // If offline/API failed, still play local custom questions if any exist.
      if (selectedLocal.isNotEmpty) {
        _activeQuestions = selectedLocal;
        _isOfflineFallback = true;
        _quizStatus = LoadStatus.data;
      } else {
        _quizStatus = LoadStatus.error;
        _quizErrorMessage = e.message;
      }
    } catch (e) {
      if (selectedLocal.isNotEmpty) {
        _activeQuestions = selectedLocal;
        _isOfflineFallback = true;
        _quizStatus = LoadStatus.data;
      } else {
        _quizStatus = LoadStatus.error;
        _quizErrorMessage = 'Unexpected error loading quiz: $e';
      }
    }

    notifyListeners();
  }

  /// Adds and persists a validated user-created question.
  Future<void> addCustomQuestion(QuizQuestion question) async {
    await _storageService.saveCustomQuestion(question);
    _customQuestions = [question, ..._customQuestions];
    notifyListeners();
  }

  /// Deletes a custom question from local storage.
  Future<void> deleteCustomQuestion(String id) async {
    await _storageService.deleteCustomQuestion(id);
    _customQuestions = _customQuestions.where((q) => q.id != id).toList();
    notifyListeners();
  }

  /// Saves a completed quiz result and updates recent/best scores.
  Future<void> recordQuizResult(QuizResult result) async {
    await _storageService.saveQuizResult(result);
    _scoreHistory = [result, ..._scoreHistory];
    notifyListeners();
  }

  /// Clears all saved score history.
  Future<void> clearScoreHistory() async {
    await _storageService.clearQuizResults();
    _scoreHistory = [];
    notifyListeners();
  }
}
