import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/question.dart';
import '../models/quiz_category.dart';
import '../providers/quiz_provider.dart';

/// Validated form screen for creating and storing custom local questions.
class AddQuestionScreen extends StatefulWidget {
  const AddQuestionScreen({super.key});

  @override
  State<AddQuestionScreen> createState() => _AddQuestionScreenState();
}

class _AddQuestionScreenState extends State<AddQuestionScreen> {
  final _formKey = GlobalKey<FormState>();
  final _questionController = TextEditingController();
  final _optionAController = TextEditingController();
  final _optionBController = TextEditingController();
  final _optionCController = TextEditingController();
  final _optionDController = TextEditingController();

  String _selectedCategoryId = QuizCategory.catalog.first.id;
  QuizDifficulty _selectedDifficulty = QuizDifficulty.easy;
  int _correctOptionIndex = 0;
  bool _isSaving = false;

  @override
  void dispose() {
    _questionController.dispose();
    _optionAController.dispose();
    _optionBController.dispose();
    _optionCController.dispose();
    _optionDController.dispose();
    super.dispose();
  }

  String? _validateQuestion(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) {
      return 'Question text is required.';
    }
    if (trimmed.length < 8) {
      return 'Question must be at least 8 characters long.';
    }
    return null;
  }

  String? _validateOption(String? value, String label, int currentIndex) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) {
      return '$label cannot be empty.';
    }
    final allValues = [
      _optionAController.text.trim().toLowerCase(),
      _optionBController.text.trim().toLowerCase(),
      _optionCController.text.trim().toLowerCase(),
      _optionDController.text.trim().toLowerCase(),
    ];
    for (int i = 0; i < allValues.length; i++) {
      if (i != currentIndex &&
          allValues[i].isNotEmpty &&
          allValues[i] == trimmed.toLowerCase()) {
        return 'Options must be distinct from each other.';
      }
    }
    return null;
  }

  Future<void> _saveQuestion() async {
    if (_isSaving) return;
    final isValid = _formKey.currentState?.validate() ?? false;
    if (!isValid) return;

    setState(() {
      _isSaving = true;
    });

    try {
      final newQuestion = QuizQuestion(
        id: 'local_${DateTime.now().millisecondsSinceEpoch}',
        question: _questionController.text.trim(),
        options: [
          _optionAController.text.trim(),
          _optionBController.text.trim(),
          _optionCController.text.trim(),
          _optionDController.text.trim(),
        ],
        correctIndex: _correctOptionIndex,
        categoryId: _selectedCategoryId,
        difficulty: _selectedDifficulty,
        isCustom: true,
      );

      await context.read<QuizProvider>().addCustomQuestion(newQuestion);

      if (!mounted) return;
      _questionController.clear();
      _optionAController.clear();
      _optionBController.clear();
      _optionCController.clear();
      _optionDController.clear();
      setState(() {
        _correctOptionIndex = 0;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Custom question saved locally!'),
          behavior: SnackBarBehavior.floating,
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isSaving = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final provider = context.watch<QuizProvider>();
    final savedQuestions = provider.customQuestions;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Add Custom Question'),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Question Prompt',
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 8),
                    TextFormField(
                      controller: _questionController,
                      maxLines: 3,
                      maxLength: 260,
                      validator: _validateQuestion,
                      decoration: const InputDecoration(
                        hintText: 'Enter your quiz question...',
                      ),
                    ),
                    const SizedBox(height: 16),

                    Text(
                      'Answer Options',
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 8),
                    TextFormField(
                      controller: _optionAController,
                      validator: (v) => _validateOption(v, 'Option A', 0),
                      decoration: const InputDecoration(labelText: 'Option A'),
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _optionBController,
                      validator: (v) => _validateOption(v, 'Option B', 1),
                      decoration: const InputDecoration(labelText: 'Option B'),
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _optionCController,
                      validator: (v) => _validateOption(v, 'Option C', 2),
                      decoration: const InputDecoration(labelText: 'Option C'),
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _optionDController,
                      validator: (v) => _validateOption(v, 'Option D', 3),
                      decoration: const InputDecoration(labelText: 'Option D'),
                    ),
                    const SizedBox(height: 18),

                    DropdownButtonFormField<int>(
                      initialValue: _correctOptionIndex,
                      decoration: const InputDecoration(
                        labelText: 'Correct Answer',
                      ),
                      items: const [
                        DropdownMenuItem(value: 0, child: Text('Option A')),
                        DropdownMenuItem(value: 1, child: Text('Option B')),
                        DropdownMenuItem(value: 2, child: Text('Option C')),
                        DropdownMenuItem(value: 3, child: Text('Option D')),
                      ],
                      onChanged: (value) {
                        if (value != null) {
                          setState(() {
                            _correctOptionIndex = value;
                          });
                        }
                      },
                    ),
                    const SizedBox(height: 14),

                    DropdownButtonFormField<String>(
                      initialValue: _selectedCategoryId,
                      decoration: const InputDecoration(
                        labelText: 'Category',
                      ),
                      items: QuizCategory.catalog
                          .map(
                            (category) => DropdownMenuItem<String>(
                              value: category.id,
                              child: Text(category.name),
                            ),
                          )
                          .toList(),
                      onChanged: (value) {
                        if (value != null) {
                          setState(() {
                            _selectedCategoryId = value;
                          });
                        }
                      },
                    ),
                    const SizedBox(height: 16),

                    Text(
                      'Difficulty',
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 8),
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
                    const SizedBox(height: 22),

                    SizedBox(
                      width: double.infinity,
                      height: 52,
                      child: FilledButton.icon(
                        onPressed: _isSaving ? null : _saveQuestion,
                        icon: _isSaving
                            ? const SizedBox(
                                width: 18,
                                height: 18,
                                child: CircularProgressIndicator(strokeWidth: 2),
                              )
                            : const Icon(Icons.save_rounded),
                        label: Text(
                          _isSaving ? 'Saving...' : 'Save Question Locally',
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              if (savedQuestions.isNotEmpty) ...[
                const SizedBox(height: 30),
                Text(
                  'Saved Local Questions (${savedQuestions.length})',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 10),
                ...savedQuestions.map((q) {
                  final cat = QuizCategory.findById(q.categoryId);
                  return Container(
                    margin: const EdgeInsets.only(bottom: 10),
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: const Color(0xFF131B33),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: Colors.white.withValues(alpha: 0.08),
                      ),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                '${cat.name} · ${q.difficulty.label}',
                                style: theme.textTheme.labelSmall?.copyWith(
                                  color: cat.accentColor,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                q.question,
                                style: theme.textTheme.bodyMedium?.copyWith(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                'Answer: ${q.correctAnswer}',
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: const Color(0xFF34D399),
                                ),
                              ),
                            ],
                          ),
                        ),
                        IconButton(
                          tooltip: 'Delete question',
                          onPressed: () => provider.deleteCustomQuestion(q.id),
                          icon: const Icon(
                            Icons.delete_outline_rounded,
                            color: Colors.white60,
                          ),
                        ),
                      ],
                    ),
                  );
                }),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
