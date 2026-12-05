import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/quiz_category.dart';
import '../providers/quiz_provider.dart';
import '../widgets/category_card.dart';
import '../widgets/stat_card.dart';
import '../widgets/state_views.dart';

/// Main landing screen displaying welcome header, stats, categories, and recent activity.
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  bool _isNavigating = false;

  Future<void> _navigateTo(String routeName, {Object? arguments}) async {
    if (_isNavigating) return;
    _isNavigating = true;
    try {
      await Navigator.pushNamed(context, routeName, arguments: arguments);
    } finally {
      if (mounted) {
        _isNavigating = false;
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final provider = context.watch<QuizProvider>();

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'PulseQuiz',
          style: TextStyle(fontWeight: FontWeight.w800, letterSpacing: -0.3),
        ),
        actions: [
          IconButton(
            tooltip: 'Best Scores',
            onPressed: () => _navigateTo('/best-scores'),
            icon: const Icon(Icons.emoji_events_rounded),
          ),
          IconButton(
            tooltip: 'Add Question',
            onPressed: () => _navigateTo('/add-question'),
            icon: const Icon(Icons.add_circle_outline_rounded),
          ),
        ],
      ),
      body: SafeArea(
        child: _buildBody(context, theme, provider),
      ),
    );
  }

  Widget _buildBody(
    BuildContext context,
    ThemeData theme,
    QuizProvider provider,
  ) {
    if (provider.isBootstrapping && !provider.isInitialized) {
      return const LoadingStateView(message: 'Loading your quiz workspace...');
    }

    if (provider.bootstrapError != null && !provider.isInitialized) {
      return ErrorStateView(
        message: provider.bootstrapError!,
        onRetry: provider.initialize,
      );
    }

    final best = provider.bestResult;
    final recent = provider.recentResults;

    return RefreshIndicator(
      onRefresh: provider.refreshScores,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final isWide = constraints.maxWidth >= 640;
          final crossAxisCount = isWide ? 3 : 2;

          return SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Welcome banner
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0xFF311B6B), Color(0xFF1A1F3D)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(
                      color: theme.colorScheme.primary.withValues(alpha: 0.35),
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Welcome back, Learner',
                        style: theme.textTheme.headlineSmall?.copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'Test your engineering instincts with live trivia and your own saved questions.',
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: Colors.white70,
                          height: 1.4,
                        ),
                      ),
                      const SizedBox(height: 16),
                      Wrap(
                        spacing: 10,
                        runSpacing: 10,
                        children: [
                          FilledButton.icon(
                            onPressed: () => _navigateTo('/categories'),
                            icon: const Icon(Icons.play_arrow_rounded),
                            label: const Text('Choose Quiz'),
                          ),
                          OutlinedButton.icon(
                            onPressed: () => _navigateTo('/add-question'),
                            icon: const Icon(Icons.edit_note_rounded),
                            label: const Text('Add Question'),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 20),

                // Best Score & Activity Summary Row
                Row(
                  children: [
                    Expanded(
                      child: StatCard(
                        label: 'Best Score',
                        value: best != null
                            ? '${best.percentage.toStringAsFixed(0)}%'
                            : '--',
                        subtitle: best != null
                            ? '${best.categoryName} (${best.score}/${best.totalQuestions})'
                            : 'No quizzes yet',
                        icon: Icons.emoji_events_rounded,
                        accentColor: const Color(0xFFFBBF24),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: StatCard(
                        label: 'Saved Questions',
                        value: '${provider.customQuestions.length}',
                        subtitle: '${provider.scoreHistory.length} quizzes completed',
                        icon: Icons.library_books_rounded,
                        accentColor: const Color(0xFFA78BFA),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 24),

                // Categories Section
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Quiz Categories',
                      style: theme.textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                      ),
                    ),
                    TextButton(
                      onPressed: () => _navigateTo('/categories'),
                      child: const Text('Configure'),
                    ),
                  ],
                ),
                const SizedBox(height: 12),

                GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: QuizCategory.catalog.length,
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: crossAxisCount,
                    mainAxisSpacing: 12,
                    crossAxisSpacing: 12,
                    childAspectRatio: isWide ? 1.15 : 0.96,
                  ),
                  itemBuilder: (context, index) {
                    final category = QuizCategory.catalog[index];
                    return CategoryCard(
                      category: category,
                      customQuestionCount:
                          provider.customCountForCategory(category.id),
                      onTap: () => _navigateTo(
                        '/categories',
                        arguments: category,
                      ),
                    );
                  },
                ),

                const SizedBox(height: 28),

                // Recent Quiz Activity Section
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Recent Quiz Activity',
                      style: theme.textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                      ),
                    ),
                    if (provider.scoreHistory.isNotEmpty)
                      TextButton(
                        onPressed: () => _navigateTo('/best-scores'),
                        child: const Text('View All'),
                      ),
                  ],
                ),
                const SizedBox(height: 10),

                if (recent.isEmpty)
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: const Color(0xFF131B33),
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(
                        color: Colors.white.withValues(alpha: 0.08),
                      ),
                    ),
                    child: Column(
                      children: [
                        const Icon(
                          Icons.history_rounded,
                          color: Colors.white54,
                          size: 32,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'No recent attempts yet',
                          style: theme.textTheme.titleMedium?.copyWith(
                            color: Colors.white,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Select any category above to start your first quiz.',
                          textAlign: TextAlign.center,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: Colors.white60,
                          ),
                        ),
                      ],
                    ),
                  )
                else
                  Column(
                    children: recent.map((result) {
                      final category = QuizCategory.findById(result.categoryId);
                      return Container(
                        margin: const EdgeInsets.only(bottom: 10),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 14,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFF131B33),
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: Colors.white.withValues(alpha: 0.08),
                          ),
                        ),
                        child: Row(
                          children: [
                            Container(
                              width: 40,
                              height: 40,
                              decoration: BoxDecoration(
                                color: category.accentColor.withValues(
                                  alpha: 0.16,
                                ),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Icon(
                                category.icon,
                                color: category.accentColor,
                                size: 22,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    result.categoryName,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: theme.textTheme.titleSmall?.copyWith(
                                      color: Colors.white,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    '${result.difficulty.label} · ${result.formattedDuration} · ${result.score}/${result.totalQuestions}',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: theme.textTheme.bodySmall?.copyWith(
                                      color: Colors.white60,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 12),
                            Text(
                              '${result.percentage.toStringAsFixed(0)}%',
                              style: theme.textTheme.titleMedium?.copyWith(
                                color: result.percentage >= 70
                                    ? const Color(0xFF34D399)
                                    : const Color(0xFFA78BFA),
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                      );
                    }).toList(),
                  ),
              ],
            ),
          );
        },
      ),
    );
  }
}
