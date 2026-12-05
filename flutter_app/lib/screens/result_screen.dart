import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/quiz_category.dart';
import '../models/quiz_result.dart';
import '../providers/quiz_provider.dart';
import '../widgets/stat_card.dart';

/// Displays completed quiz metrics with Retry and Home actions.
class ResultScreen extends StatefulWidget {
  const ResultScreen({super.key});

  @override
  State<ResultScreen> createState() => _ResultScreenState();
}

class _ResultScreenState extends State<ResultScreen> {
  bool _isRetrying = false;

  Future<void> _retryQuiz(QuizResult result) async {
    if (_isRetrying) return;
    _isRetrying = true;
    try {
      final provider = context.read<QuizProvider>();
      final category = QuizCategory.findById(result.categoryId);
      provider.startQuiz(
        category: category,
        difficulty: result.difficulty,
        questionCount: result.totalQuestions,
      );
      await Navigator.pushReplacementNamed(context, '/quiz');
    } finally {
      if (mounted) {
        _isRetrying = false;
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final args = ModalRoute.of(context)?.settings.arguments;
    final result = args is QuizResult
        ? args
        : context.read<QuizProvider>().scoreHistory.firstOrNull;

    if (result == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Quiz Result')),
        body: Center(
          child: FilledButton(
            onPressed: () =>
                Navigator.pushNamedAndRemoveUntil(context, '/', (_) => false),
            child: const Text('Return Home'),
          ),
        ),
      );
    }

    final passed = result.percentage >= 50;

    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        title: const Text('Quiz Summary'),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: passed
                        ? const [Color(0xFF311B6B), Color(0xFF131B33)]
                        : const [Color(0xFF4C1D24), Color(0xFF131B33)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(
                    color: Colors.white.withValues(alpha: 0.12),
                  ),
                ),
                child: Column(
                  children: [
                    Icon(
                      passed
                          ? Icons.emoji_events_rounded
                          : Icons.psychology_rounded,
                      size: 56,
                      color: passed
                          ? const Color(0xFFFBBF24)
                          : const Color(0xFFA78BFA),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      '${result.percentage.toStringAsFixed(1)}%',
                      style: theme.textTheme.displaySmall?.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      '${result.categoryName} · ${result.difficulty.label}',
                      style: theme.textTheme.titleSmall?.copyWith(
                        color: const Color(0xFFA78BFA),
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      result.performanceMessage,
                      textAlign: TextAlign.center,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: Colors.white70,
                        height: 1.45,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              Row(
                children: [
                  Expanded(
                    child: StatCard(
                      label: 'Total Score',
                      value: '${result.score} / ${result.totalQuestions}',
                      icon: Icons.star_rounded,
                      accentColor: const Color(0xFFA78BFA),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: StatCard(
                      label: 'Time Taken',
                      value: result.formattedDuration,
                      icon: Icons.timer_rounded,
                      accentColor: const Color(0xFF38BDF8),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: StatCard(
                      label: 'Correct Answers',
                      value: '${result.correctAnswers}',
                      icon: Icons.check_circle_rounded,
                      accentColor: const Color(0xFF34D399),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: StatCard(
                      label: 'Wrong Answers',
                      value: '${result.wrongAnswers}',
                      icon: Icons.cancel_rounded,
                      accentColor: const Color(0xFFF87171),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 28),
              SizedBox(
                width: double.infinity,
                height: 52,
                child: FilledButton.icon(
                  onPressed: () => _retryQuiz(result),
                  icon: const Icon(Icons.refresh_rounded),
                  label: const Text('Retry Quiz'),
                ),
              ),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                height: 52,
                child: OutlinedButton.icon(
                  onPressed: () {
                    Navigator.pushNamedAndRemoveUntil(
                      context,
                      '/',
                      (route) => false,
                    );
                  },
                  icon: const Icon(Icons.home_rounded),
                  label: const Text('Back to Home'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
