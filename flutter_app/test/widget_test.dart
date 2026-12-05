import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:pulse_quiz/main.dart';
import 'package:pulse_quiz/providers/quiz_provider.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('Home screen displays app name, categories, and empty activity',
      (WidgetTester tester) async {
    final provider = QuizProvider();
    await provider.initialize();

    await tester.pumpWidget(PulseQuizApp(quizProvider: provider));
    await tester.pumpAndSettle();

    expect(find.text('PulseQuiz'), findsOneWidget);
    expect(find.text('Welcome back, Learner'), findsOneWidget);
    expect(find.text('Flutter'), findsOneWidget);
    expect(find.text('General Knowledge'), findsOneWidget);
    expect(find.text('No recent attempts yet'), findsOneWidget);
  });

  testWidgets('Add Question screen validates fields and saves locally',
      (WidgetTester tester) async {
    final provider = QuizProvider();
    await provider.initialize();

    await tester.pumpWidget(PulseQuizApp(quizProvider: provider));
    await tester.pumpAndSettle();

    // Navigate to Add Question screen via the welcome banner button
    await tester.tap(find.text('Add Question'));
    await tester.pumpAndSettle();

    expect(find.text('Add Custom Question'), findsOneWidget);

    // Attempt empty submission -> expect validation error messages
    final saveButton = find.text('Save Question Locally');
    await tester.ensureVisible(saveButton);
    await tester.tap(saveButton);
    await tester.pumpAndSettle();

    expect(find.text('Question text is required.'), findsOneWidget);
    expect(find.text('Option A cannot be empty.'), findsOneWidget);

    // Fill out valid question and options
    final fields = find.byType(TextFormField);
    await tester.enterText(
      fields.at(0),
      'Which widget is used to manage immutable configuration in Flutter?',
    );
    await tester.enterText(fields.at(1), 'StatelessWidget');
    await tester.enterText(fields.at(2), 'RenderObject');
    await tester.enterText(fields.at(3), 'BuildOwner');
    await tester.enterText(fields.at(4), 'TickerProvider');

    await tester.ensureVisible(saveButton);
    await tester.tap(saveButton);
    await tester.pumpAndSettle();

    // Verify question was saved locally
    expect(find.text('Saved Local Questions (1)'), findsOneWidget);
    expect(provider.customQuestions.length, 1);
  });
}
