import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/question.dart';
import '../models/quiz_category.dart';
import '../providers/quiz_provider.dart';
import '../widgets/category_card.dart';

/// Allows the user to select a category, question count, and difficulty level.
class CategoryScreen extends StatefulWidget {
  const CategoryScreen({super.key});

  @override
  State<CategoryScreen> createState() => _CategoryScreenState();
}

class _CategoryScreenState extends State<CategoryScreen> {
  late QuizCategory _selectedCategory;
  QuizDifficulty _selectedDifficulty = QuizDifficulty.easy;
  int _questionCount = 10;
  bool _initializedFromArgs = false;
  bool _isLaunching = false;

  static const List<int> _questionCounts = [5, 10, 15];

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_initializedFromArgs) {
      final args = ModalRoute.of(context)?.settings.arguments;
      if (args is QuizCategory) {
        _selectedCategory = args;
      } else {
        _selectedCategory = QuizCategory.catalog.first;
      }
      _initializedFromArgs = true;
    }
  }

  Future<void> _launchQuiz() async {
    if (_isLaunching) return;
    _isLaunching = true;
    try {
      final provider = context.read<QuizProvider>();
      // Kick off quiz loading and navigate immediately so QuizScreen shows
      // its dedicated loading, error/retry, empty, or data states.
      provider.startQuiz(
        category: _selectedCategory,
        difficulty: _selectedDifficulty,
        questionCount: _questionCount,
      );
      await Navigator.pushNamed(context, '/quiz');
    } finally {
      if (mounted) {
        _isLaunching = false;
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final provider = context.watch<QuizProvider>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Configure Quiz'),
      ),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final isWide = constraints.maxWidth >= 640;
            return Column(
              children: [
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '1. Select Category',
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(height: 12),
                        GridView.builder(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          itemCount: QuizCategory.catalog.length,
                          gridDelegate:
                              SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: isWide ? 3 : 2,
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
                              isSelected: _selectedCategory.id == category.id,
                              onTap: () {
                                setState(() {
                                  _selectedCategory = category;
                                });
                              },
                            );
                          },
                        ),
                        const SizedBox(height: 24),
                        Text(
                          '2. Difficulty Level',
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(height: 10),
                        SizedBox(
                          width: double.infinity,
                          child: SegmentedButton<QuizDifficulty>(
                            segments: QuizDifficulty.values
                                .map(
                                  (difficulty) => ButtonSegment<QuizDifficulty>(
                                    value: difficulty,
                                    label: Text(difficulty.label),
                                  ),
                                )
                                .toList(),
                            selected: {_selectedDifficulty},
                            onSelectionChanged: (selection) {
                              setState(() {
                                _selectedDifficulty = selection.first;
                              });
                            },
                          ),
                        ),
                        const SizedBox(height: 24),
                        Text(
                          '3. Number of Questions',
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(height: 10),
                        SizedBox(
                          width: double.infinity,
                          child: SegmentedButton<int>(
                            segments: _questionCounts
                                .map(
                                  (count) => ButtonSegment<int>(
                                    value: count,
                                    label: Text('$count Questions'),
                                  ),
                                )
                                .toList(),
                            selected: {_questionCount},
                            onSelectionChanged: (selection) {
                              setState(() {
                                _questionCount = selection.first;
                              });
                            },
                          ),
                        ),
                        const SizedBox(height: 18),
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: const Color(0xFF131B33),
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(
                              color: Colors.white.withValues(alpha: 0.08),
                            ),
                          ),
                          child: Row(
                            children: [
                              Icon(
                                Icons.info_outline_rounded,
                                color: theme.colorScheme.primary,
                                size: 20,
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Text(
                                  'Local questions (${provider.customCountForCategory(_selectedCategory.id)}) are prioritized first, then complemented by ${_selectedCategory.apiLabel}.',
                                  style: theme.textTheme.bodySmall?.copyWith(
                                    color: Colors.white70,
                                    height: 1.35,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
                  decoration: BoxDecoration(
                    color: const Color(0xFF0A0F1F),
                    border: Border(
                      top: BorderSide(
                        color: Colors.white.withValues(alpha: 0.08),
                      ),
                    ),
                  ),
                  child: SizedBox(
                    width: double.infinity,
                    height: 52,
                    child: FilledButton.icon(
                      onPressed: _launchQuiz,
                      icon: const Icon(Icons.rocket_launch_rounded),
                      label: Text(
                        'Start ${_selectedCategory.name} Quiz',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
