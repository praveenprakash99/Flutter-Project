import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/quiz_category.dart';
import '../models/quiz_result.dart';
import '../providers/quiz_provider.dart';
import '../widgets/state_views.dart';

enum _ScoreSort { highest, recent }

/// Displays persisted quiz score history across app restarts.
class BestScoresScreen extends StatefulWidget {
  const BestScoresScreen({super.key});

  @override
  State<BestScoresScreen> createState() => _BestScoresScreenState();
}

class _BestScoresScreenState extends State<BestScoresScreen> {
  String _categoryFilter = 'all';
  _ScoreSort _sortMode = _ScoreSort.highest;

  Future<void> _confirmClearHistory(QuizProvider provider) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Clear Score History?'),
        content: const Text(
          'This will permanently remove all saved quiz scores from this device.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Clear'),
          ),
        ],
      ),
    );
    if (confirm == true) {
      await provider.clearScoreHistory();
    }
  }

  String _formatDate(DateTime date) {
    final month = date.month.toString().padLeft(2, '0');
    final day = date.day.toString().padLeft(2, '0');
    final hour = date.hour.toString().padLeft(2, '0');
    final min = date.minute.toString().padLeft(2, '0');
    return '${date.year}-$month-$day $hour:$min';
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final provider = context.watch<QuizProvider>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Best Scores'),
        actions: [
          if (provider.scoreHistory.isNotEmpty)
            IconButton(
              tooltip: 'Clear History',
              onPressed: () => _confirmClearHistory(provider),
              icon: const Icon(Icons.delete_sweep_rounded),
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
      return const LoadingStateView(message: 'Loading saved scores...');
    }

    if (provider.scoreHistory.isEmpty) {
      return EmptyStateView(
        icon: Icons.emoji_events_outlined,
        title: 'No Scores Recorded Yet',
        message:
            'Complete your first quiz to save scores locally and track your personal bests.',
        actionLabel: 'Start a Quiz',
        onAction: () => Navigator.pushReplacementNamed(context, '/categories'),
      );
    }

    final filtered = provider.scoreHistory.where((item) {
      if (_categoryFilter == 'all') return true;
      return item.categoryId == _categoryFilter;
    }).toList();

    if (_sortMode == _ScoreSort.highest) {
      filtered.sort((a, b) {
        final cmp = b.percentage.compareTo(a.percentage);
        if (cmp != 0) return cmp;
        return b.score.compareTo(a.score);
      });
    } else {
      filtered.sort((a, b) => b.completedAt.compareTo(a.completedAt));
    }

    final topResult = provider.bestResult;

    return RefreshIndicator(
      onRefresh: provider.refreshScores,
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (topResult != null)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFF311B6B), Color(0xFF131B33)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(22),
                  border: Border.all(
                    color: theme.colorScheme.primary.withValues(alpha: 0.4),
                  ),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 52,
                      height: 52,
                      decoration: BoxDecoration(
                        color: const Color(0xFFFBBF24).withValues(alpha: 0.16),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: const Icon(
                        Icons.emoji_events_rounded,
                        color: Color(0xFFFBBF24),
                        size: 28,
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'All-Time Personal Best',
                            style: theme.textTheme.labelMedium?.copyWith(
                              color: Colors.white70,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            '${topResult.percentage.toStringAsFixed(0)}% · ${topResult.categoryName}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.titleLarge?.copyWith(
                              color: Colors.white,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          Text(
                            '${topResult.score}/${topResult.totalQuestions} correct in ${topResult.formattedDuration}',
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: Colors.white60,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            const SizedBox(height: 18),

            // Filter and sort controls
            Row(
              children: [
                Expanded(
                  child: DropdownButtonFormField<String>(
                    initialValue: _categoryFilter,
                    decoration: const InputDecoration(
                      labelText: 'Filter Category',
                      contentPadding: EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 10,
                      ),
                    ),
                    items: [
                      const DropdownMenuItem(
                        value: 'all',
                        child: Text('All Categories'),
                      ),
                      ...QuizCategory.catalog.map(
                        (cat) => DropdownMenuItem(
                          value: cat.id,
                          child: Text(cat.name),
                        ),
                      ),
                    ],
                    onChanged: (value) {
                      if (value != null) {
                        setState(() {
                          _categoryFilter = value;
                        });
                      }
                    },
                  ),
                ),
                const SizedBox(width: 12),
                SegmentedButton<_ScoreSort>(
                  segments: const [
                    ButtonSegment(
                      value: _ScoreSort.highest,
                      label: Text('Top'),
                    ),
                    ButtonSegment(
                      value: _ScoreSort.recent,
                      label: Text('New'),
                    ),
                  ],
                  selected: {_sortMode},
                  onSelectionChanged: (selection) {
                    setState(() {
                      _sortMode = selection.first;
                    });
                  },
                ),
              ],
            ),
            const SizedBox(height: 16),

            if (filtered.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 32),
                child: Center(
                  child: Text(
                    'No scores recorded for this category yet.',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: Colors.white60,
                    ),
                  ),
                ),
              )
            else
              ...List.generate(filtered.length, (index) {
                final QuizResult item = filtered[index];
                final cat = QuizCategory.findById(item.categoryId);
                return Container(
                  margin: const EdgeInsets.only(bottom: 10),
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: const Color(0xFF131B33),
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(
                      color: Colors.white.withValues(alpha: 0.08),
                    ),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 40,
                        height: 40,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: cat.accentColor.withValues(alpha: 0.16),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          '#${index + 1}',
                          style: TextStyle(
                            color: cat.accentColor,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              item.categoryName,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: theme.textTheme.titleMedium?.copyWith(
                                color: Colors.white,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              '${item.difficulty.label} · ${item.score}/${item.totalQuestions} · ${item.formattedDuration}',
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: Colors.white70,
                              ),
                            ),
                            Text(
                              _formatDate(item.completedAt),
                              style: theme.textTheme.labelSmall?.copyWith(
                                color: Colors.white54,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 12),
                      Text(
                        '${item.percentage.toStringAsFixed(0)}%',
                        style: theme.textTheme.titleLarge?.copyWith(
                          color: item.percentage >= 70
                              ? const Color(0xFF34D399)
                              : const Color(0xFFA78BFA),
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ],
                  ),
                );
              }),
          ],
        ),
      ),
    );
  }
}
