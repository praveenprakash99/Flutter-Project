# PulseQuiz — Flutter 3.35+ Android Quiz Application

A modern, responsive Android Quiz Application built with **Flutter 3.35+**, **Dart null safety**, **Provider**, **Open Trivia Database (OpenTDB) API**, and **SharedPreferences** local persistence.

## Project Structure

```text
flutter_app/
├── pubspec.yaml
├── analysis_options.yaml
├── lib/
│   ├── main.dart
│   ├── models/
│   │   ├── question.dart
│   │   ├── quiz_category.dart
│   │   └── quiz_result.dart
│   ├── providers/
│   │   └── quiz_provider.dart
│   ├── screens/
│   │   ├── add_question_screen.dart
│   │   ├── best_scores_screen.dart
│   │   ├── category_screen.dart
│   │   ├── home_screen.dart
│   │   ├── quiz_screen.dart
│   │   └── result_screen.dart
│   ├── services/
│   │   ├── local_storage_service.dart
│   │   └── quiz_api_service.dart
│   └── widgets/
│       ├── category_card.dart
│       ├── option_tile.dart
│       ├── stat_card.dart
│       └── state_views.dart
└── test/
    └── widget_test.dart
```

## Public Quiz API Integration

- Uses the keyless **Open Trivia Database REST API**: `https://opentdb.com/api.php`
- Query parameters: `amount`, `category` (`9` for General Knowledge, `18` for Science: Computers), `difficulty` (`easy | medium | hard`), and `type=multiple`.
- HTML entities returned by OpenTDB are decoded via `html_unescape`.
- User-created custom questions saved via `AddQuestionScreen` in `SharedPreferences` are prioritized first for each category and also allow offline play if no network is available.

## Fresh Clone Setup & Run Commands

1. **Generate Android platform runner files** (if not already present):
   ```bash
   flutter create . --platforms=android
   ```
2. **Enable Internet permission** in `android/app/src/main/AndroidManifest.xml` inside `<manifest>`:
   ```xml
   <uses-permission android:name="android.permission.INTERNET" />
   ```
3. **Install dependencies, analyze, and run tests**:
   ```bash
   flutter pub get
   flutter analyze
   flutter test
   ```
4. **Run on an Android emulator or connected device**:
   ```bash
   flutter run
   ```
5. **Build a release APK**:
   ```bash
   flutter build apk --release
   ```
   Output APK path: `build/app/outputs/flutter-apk/app-release.apk`
