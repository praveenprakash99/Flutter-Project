import pubspecYaml from '../flutter_app/pubspec.yaml?raw';
import analysisOptions from '../flutter_app/analysis_options.yaml?raw';
import readmeMd from '../flutter_app/README.md?raw';
import mainDart from '../flutter_app/lib/main.dart?raw';
import quizCategoryDart from '../flutter_app/lib/models/quiz_category.dart?raw';
import questionDart from '../flutter_app/lib/models/question.dart?raw';
import quizResultDart from '../flutter_app/lib/models/quiz_result.dart?raw';
import localStorageServiceDart from '../flutter_app/lib/services/local_storage_service.dart?raw';
import quizApiServiceDart from '../flutter_app/lib/services/quiz_api_service.dart?raw';
import quizProviderDart from '../flutter_app/lib/providers/quiz_provider.dart?raw';
import homeScreenDart from '../flutter_app/lib/screens/home_screen.dart?raw';
import categoryScreenDart from '../flutter_app/lib/screens/category_screen.dart?raw';
import quizScreenDart from '../flutter_app/lib/screens/quiz_screen.dart?raw';
import resultScreenDart from '../flutter_app/lib/screens/result_screen.dart?raw';
import addQuestionScreenDart from '../flutter_app/lib/screens/add_question_screen.dart?raw';
import bestScoresScreenDart from '../flutter_app/lib/screens/best_scores_screen.dart?raw';
import categoryCardDart from '../flutter_app/lib/widgets/category_card.dart?raw';
import optionTileDart from '../flutter_app/lib/widgets/option_tile.dart?raw';
import statCardDart from '../flutter_app/lib/widgets/stat_card.dart?raw';
import stateViewsDart from '../flutter_app/lib/widgets/state_views.dart?raw';
import widgetTestDart from '../flutter_app/test/widget_test.dart?raw';

export interface FlutterProjectFile {
  path: string;
  folder: string;
  language: 'dart' | 'yaml' | 'markdown';
  summary: string;
  content: string;
}

export const FLUTTER_PROJECT_FILES: FlutterProjectFile[] = [
  {
    path: 'pubspec.yaml',
    folder: 'Root',
    language: 'yaml',
    summary: 'Flutter 3.35+ SDK constraint and dependencies (provider, http, shared_preferences, html_unescape)',
    content: pubspecYaml,
  },
  {
    path: 'analysis_options.yaml',
    folder: 'Root',
    language: 'yaml',
    summary: 'Strict Dart analyzer rules extending package:flutter_lints/flutter.yaml',
    content: analysisOptions,
  },
  {
    path: 'lib/main.dart',
    folder: 'lib',
    language: 'dart',
    summary: 'Single-seed dark navy & purple ThemeData, ChangeNotifierProvider, and named routes',
    content: mainDart,
  },
  {
    path: 'lib/models/quiz_category.dart',
    folder: 'lib/models',
    language: 'dart',
    summary: 'Catalog of 7 categories (Flutter, Java, Python, C Programming, Computer Networks, DBMS, General Knowledge)',
    content: quizCategoryDart,
  },
  {
    path: 'lib/models/question.dart',
    folder: 'lib/models',
    language: 'dart',
    summary: 'Null-safe QuizQuestion & QuizDifficulty models with OpenTDB HTML decoding and JSON serialization',
    content: questionDart,
  },
  {
    path: 'lib/models/quiz_result.dart',
    folder: 'lib/models',
    language: 'dart',
    summary: 'QuizResult model with duration formatting, percentage, and tiered performance message',
    content: quizResultDart,
  },
  {
    path: 'lib/services/quiz_api_service.dart',
    folder: 'lib/services',
    language: 'dart',
    summary: 'Open Trivia Database REST client with timeout, SocketException, and rate-limit error handling',
    content: quizApiServiceDart,
  },
  {
    path: 'lib/services/local_storage_service.dart',
    folder: 'lib/services',
    language: 'dart',
    summary: 'SharedPreferences persistence for user-created questions and quiz score history',
    content: localStorageServiceDart,
  },
  {
    path: 'lib/providers/quiz_provider.dart',
    folder: 'lib/providers',
    language: 'dart',
    summary: 'ChangeNotifier managing loading/error/empty/data states, offline fallback, and persistence',
    content: quizProviderDart,
  },
  {
    path: 'lib/screens/home_screen.dart',
    folder: 'lib/screens',
    language: 'dart',
    summary: 'Welcome banner, best score summary, 7 category cards, and recent quiz activity',
    content: homeScreenDart,
  },
  {
    path: 'lib/screens/category_screen.dart',
    folder: 'lib/screens',
    language: 'dart',
    summary: 'Category picker, Easy/Medium/Hard difficulty selector, and question count selector',
    content: categoryScreenDart,
  },
  {
    path: 'lib/screens/quiz_screen.dart',
    folder: 'lib/screens',
    language: 'dart',
    summary: 'One-question-at-a-time quiz player with 20s timer, progress bar, and rapid-tap protection',
    content: quizScreenDart,
  },
  {
    path: 'lib/screens/result_screen.dart',
    folder: 'lib/screens',
    language: 'dart',
    summary: 'Score breakdown, accuracy percentage, time taken, and Retry / Home navigation',
    content: resultScreenDart,
  },
  {
    path: 'lib/screens/add_question_screen.dart',
    folder: 'lib/screens',
    language: 'dart',
    summary: 'Validated form to create, store locally, and manage custom quiz questions',
    content: addQuestionScreenDart,
  },
  {
    path: 'lib/screens/best_scores_screen.dart',
    folder: 'lib/screens',
    language: 'dart',
    summary: 'Persistent score history with category filter, sort toggle, and clear-history confirmation',
    content: bestScoresScreenDart,
  },
  {
    path: 'lib/widgets/category_card.dart',
    folder: 'lib/widgets',
    language: 'dart',
    summary: 'Responsive category card with icon, local count, and selection highlight',
    content: categoryCardDart,
  },
  {
    path: 'lib/widgets/option_tile.dart',
    folder: 'lib/widgets',
    language: 'dart',
    summary: 'Accessible multiple-choice option tile with icon feedback and long-text wrapping',
    content: optionTileDart,
  },
  {
    path: 'lib/widgets/stat_card.dart',
    folder: 'lib/widgets',
    language: 'dart',
    summary: 'Compact metric tile used across Home and Result screens',
    content: statCardDart,
  },
  {
    path: 'lib/widgets/state_views.dart',
    folder: 'lib/widgets',
    language: 'dart',
    summary: 'Reusable LoadingStateView, ErrorStateView with Retry, and EmptyStateView',
    content: stateViewsDart,
  },
  {
    path: 'test/widget_test.dart',
    folder: 'test',
    language: 'dart',
    summary: 'Flutter widget tests for Home screen rendering and Add Question form validation',
    content: widgetTestDart,
  },
  {
    path: 'README.md',
    folder: 'Root',
    language: 'markdown',
    summary: 'Setup, API integration, run, test, and release APK build guide',
    content: readmeMd,
  },
];
