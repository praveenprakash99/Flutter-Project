import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/question.dart';
import '../models/quiz_result.dart';
import '../providers/quiz_provider.dart';
import '../widgets/option_tile.dart';
import '../widgets/state_views.dart';

/// Displays one question at a time with timer, progress bar, score tracking,
/// and anti-double-submission guards.
class QuizScreen extends StatefulWidget {
  const QuizScreen({super.key});

  @override
  State<QuizScreen> createState() => _QuizScreenState();
}

class _QuizScreenState extends State<QuizScreen> {
  static const int _secondsPerQuestion = 20;

  int _currentIndex = 0;
  int _score = 0;
  int? _selectedOptionIndex;
  bool _hasAnswered = false;
  bool _isAdvancing = false;
  int _remainingSeconds = _secondsPerQuestion;
  int _totalElapsedSeconds = 0;

  Timer? _questionTimer;
  LoadStatus? _lastObservedStatus;

  @override
  void dispose() {
    _questionTimer?.cancel();
    super.dispose();
  }

  void _syncTimerWithProvider(QuizProvider provider) {
    if (_lastObservedStatus != provider.quizStatus) {
      _lastObservedStatus = provider.quizStatus;
      if (provider.quizStatus == LoadStatus.data) {
        _resetSessionCounters();
        _startQuestionTimer();
      } else {
        _questionTimer?.cancel();
      }
    }
  }

  void _resetSessionCounters() {
    _currentIndex = 0;
    _score = 0;
    _selectedOptionIndex = null;
    _hasAnswered = false;
    _isAdvancing = false;
    _remainingSeconds = _secondsPerQuestion;
    _totalElapsedSeconds = 0;
  }

  void _startQuestionTimer() {
    _questionTimer?.cancel();
    _remainingSeconds = _secondsPerQuestion;
    _questionTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      if (_hasAnswered) {
        timer.cancel();
        return;
      }
      setState(() {
        _totalElapsedSeconds += 1;
        if (_remainingSeconds > 1) {
          _remainingSeconds -= 1;
        } else {
          _remainingSeconds = 0;
          _hasAnswered = true;
          _selectedOptionIndex = null;
          timer.cancel();
        }
      });
    });
  }

  void _selectOption(int index, QuizQuestion question) {
    // Prevent multiple submissions or tapping after timeout.
    if (_hasAnswered || _isAdvancing) return;

    _questionTimer?.cancel();
    setState(() {
      _selectedOptionIndex = index;
      _hasAnswered = true;
      if (index == question.correctIndex) {
        _score += 1;
      }
    });
  }

  Future<void> _goToNext(QuizProvider provider) async {
    if (!_hasAnswered || _isAdvancing) return;
    _isAdvancing = true;

    final questions = provider.activeQuestions;
    final isLastQuestion = _currentIndex >= questions.length - 1;

    if (!isLastQuestion) {
      setState(() {
        _currentIndex += 1;
        _selectedOptionIndex = null;
        _hasAnswered = false;
        _isAdvancing = false;
      });
      _startQuestionTimer();
      return;
    }

    // Complete quiz, persist result, and navigate to ResultScreen.
    _questionTimer?.cancel();
    final total = questions.length;
    final percentage = total > 0 ? (_score / total) * 100.0 : 0.0;
    final result = QuizResult(
      id: 'res_${DateTime.now().millisecondsSinceEpoch}',
      categoryId: provider.activeCategory.id,
      categoryName: provider.activeCategory.name,
      difficulty: provider.activeDifficulty,
      totalQuestions: total,
      correctAnswers: _score,
      wrongAnswers: total - _score,
      score: _score,
      percentage: percentage,
      timeTakenSeconds: _totalElapsedSeconds == 0 ? 1 : _totalElapsedSeconds,
      completedAt: DateTime.now(),
    );

    await provider.recordQuizResult(result);
    if (!mounted) return;
    Navigator.pushReplacementNamed(context, '/result', arguments: result);
  }

  Future<bool> _confirmExit() async {
    final shouldLeave = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Leave Quiz?'),
        content: const Text(
          'Your current quiz progress will be lost if you exit now.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Stay'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Exit'),
          ),
        ],
      ),
    );
    return shouldLeave ?? false;
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<QuizProvider>();
    _syncTimerWithProvider(provider);

    final isQuizActive = provider.quizStatus == LoadStatus.data &&
        provider.activeQuestions.isNotEmpty;

    return PopScope(
      canPop: !isQuizActive,
      onPopInvokedWithResult: (didPop, _) async {
        if (didPop) return;
        final navigator = Navigator.of(context);
        final leave = await _confirmExit();
        if (leave && mounted) {
          _questionTimer?.cancel();
          navigator.pop();
        }
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text(
            provider.activeCategory.name,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          actions: [
            if (isQuizActive)
              Padding(
                padding: const EdgeInsets.only(right: 16),
                child: Center(
                  child: Text(
                    'Score: $_score',
                    style: const TextStyle(
                      fontWeight: FontWeight.w700,
                      color: Color(0xFFA78BFA),
                    ),
                  ),
                ),
              ),
          ],
        ),
        body: SafeArea(
          child: _buildBody(context, provider),
        ),
      ),
    );
  }

  Widget _buildBody(BuildContext context, QuizProvider provider) {
    final theme = Theme.of(context);

    switch (provider.quizStatus) {
      case LoadStatus.idle:
      case LoadStatus.loading:
        return LoadingStateView(
          message:
              'Preparing ${provider.activeCategory.name} (${provider.activeDifficulty.label}) questions...',
        );

      case LoadStatus.error:
        return ErrorStateView(
          message: provider.quizErrorMessage ??
              'Could not load quiz questions. Please check your connection.',
          onRetry: () {
            provider.startQuiz(
              category: provider.activeCategory,
              difficulty: provider.activeDifficulty,
              questionCount: provider.requestedCount,
            );
          },
          secondaryLabel: 'Add Custom Question',
          onSecondary: () {
            Navigator.pushReplacementNamed(context, '/add-question');
          },
        );

      case LoadStatus.empty:
        return EmptyStateView(
          icon: Icons.quiz_outlined,
          title: 'No Questions Available',
          message: provider.quizErrorMessage ??
              'No questions matched this filter. Add a custom question or pick another category.',
          actionLabel: 'Add Custom Question',
          onAction: () {
            Navigator.pushReplacementNamed(context, '/add-question');
          },
        );

      case LoadStatus.data:
        final questions = provider.activeQuestions;
        if (questions.isEmpty) {
          return EmptyStateView(
            icon: Icons.quiz_outlined,
            title: 'No Questions Available',
            message: 'Try selecting another category or adding your own questions.',
            actionLabel: 'Go Back',
            onAction: () => Navigator.pop(context),
          );
        }

        final question = questions[_currentIndex.clamp(0, questions.length - 1)];
        final progress = (_currentIndex + 1) / questions.length;
        final isLast = _currentIndex >= questions.length - 1;
        final timedOut = _hasAnswered && _selectedOptionIndex == null;

        return Column(
          children: [
            if (provider.isOfflineFallback)
              Container(
                width: double.infinity,
                color: const Color(0xFF312E81),
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: const Row(
                  children: [
                    Icon(Icons.offline_pin_rounded, size: 18, color: Colors.white),
                    SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Offline mode: playing your locally saved questions.',
                        style: TextStyle(fontSize: 12, color: Colors.white),
                      ),
                    ),
                  ],
                ),
              ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(16, 14, 16, 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Counter + Timer row
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Question ${_currentIndex + 1} of ${questions.length}',
                          style: theme.textTheme.titleSmall?.copyWith(
                            color: Colors.white70,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: _remainingSeconds <= 5
                                ? const Color(0xFF7F1D1D)
                                : const Color(0xFF1D2747),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.timer_rounded,
                                size: 16,
                                color: _remainingSeconds <= 5
                                    ? const Color(0xFFFCA5A5)
                                    : const Color(0xFFA78BFA),
                              ),
                              const SizedBox(width: 6),
                              Text(
                                '${_remainingSeconds}s',
                                style: TextStyle(
                                  fontWeight: FontWeight.w700,
                                  color: _remainingSeconds <= 5
                                      ? const Color(0xFFFCA5A5)
                                      : Colors.white,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: LinearProgressIndicator(
                        value: progress,
                        minHeight: 8,
                        backgroundColor: const Color(0xFF1D2747),
                      ),
                    ),
                    const SizedBox(height: 18),

                    // Question Card
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: const Color(0xFF131B33),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: Colors.white.withValues(alpha: 0.08),
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '${question.difficulty.label} · ${question.isCustom ? "Local Question" : "OpenTDB"}',
                            style: theme.textTheme.labelMedium?.copyWith(
                              color: const Color(0xFFA78BFA),
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 10),
                          Text(
                            question.question,
                            softWrap: true,
                            style: theme.textTheme.titleLarge?.copyWith(
                              color: Colors.white,
                              fontWeight: FontWeight.w700,
                              height: 1.38,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 18),

                    // Four multiple-choice options
                    ...List.generate(question.options.length, (index) {
                      return OptionTile(
                        index: index,
                        text: question.options[index],
                        isSelected: _selectedOptionIndex == index,
                        isCorrect: index == question.correctIndex,
                        isRevealed: _hasAnswered,
                        onTap: () => _selectOption(index, question),
                      );
                    }),

                    if (_hasAnswered) ...[
                      const SizedBox(height: 4),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: timedOut
                              ? const Color(0xFF78350F).withValues(alpha: 0.4)
                              : (_selectedOptionIndex == question.correctIndex
                                  ? const Color(0xFF064E3B).withValues(alpha: 0.4)
                                  : const Color(0xFF7F1D1D).withValues(alpha: 0.4)),
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Text(
                          timedOut
                              ? 'Time is up! Correct answer: ${question.correctAnswer}'
                              : (_selectedOptionIndex == question.correctIndex
                                  ? 'Correct! Well done.'
                                  : 'Incorrect. Correct answer: ${question.correctAnswer}'),
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: Colors.white,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),

            // Bottom Next / Finish action bar
            Container(
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 16),
              decoration: BoxDecoration(
                color: const Color(0xFF0A0F1F),
                border: Border(
                  top: BorderSide(color: Colors.white.withValues(alpha: 0.08)),
                ),
              ),
              child: SizedBox(
                width: double.infinity,
                height: 52,
                child: FilledButton(
                  onPressed: _hasAnswered ? () => _goToNext(provider) : null,
                  child: Text(
                    isLast ? 'Finish Quiz' : 'Next Question',
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                ),
              ),
            ),
          ],
        );
    }
  }
}
