# Vision Class

Vision Class is an offline-first Flutter education application for Bihar Board Class 10 students. It provides chapter-based learning, local MCQ practice, syllabus and examination information, bookmarks, mistakes, practice history, themes, and device-local progress storage.

The app has no login or registration requirement and does not require a Firebase backend, API, or remote database.

## Features

- Bihar Board Class 10-focused interface
- Hindi and English navigation labels
- Splash screen and direct Home dashboard
- Light, dark, and system theme modes
- Offline MCQ practice
- Chapter-wise practice sets
- Daily challenge
- Bookmark and mistake revision
- Local practice progress and history
- Examination information module
- OMR practice
- Percentage calculator
- Preparation checklist
- Subject-wise syllabus and chapter information
- Motivational quote carousel on Home
- Local settings and learning-data reset controls
- Android launcher icon and native splash screen

## Supported Subjects

### Practice subjects

- Mathematics
- Science
- Hindi
- English
- Sanskrit
- History
- Geography
- Political Science / Civics
- Economics
- Disaster Management

### Subject structure

| Subject | Chapter count |
| --- | ---: |
| Mathematics | 15 |
| Science | 16 |
| Hindi | 34 |
| English | 20 |
| Sanskrit | 14 |
| History | 8 |
| Geography | 6 |
| Political Science | 5 |
| Economics | 7 |
| Disaster Management | 6 |

## Bottom Navigation

- **Home** - welcome banner, motivational quotes, and quick practice actions
- **Subjects** - subject list and chapter navigation
- **Exam** - Bihar Board examination information and learning tools
- **Settings** - appearance, practice feedback, storage, and local data controls

## Examination Module

The Exam section includes:

- Examination introduction
- Subject and subject-code information
- Complete subject syllabi
- Subject-wise examination patterns
- Marks distribution
- MCQ pattern
- Short-answer and long-answer patterns
- OMR sheet practice
- Passing rules and percentage calculator
- Practical and internal examination information
- Model-paper information
- Other and optional subject lists
- Examination preparation checklist
- Frequently asked questions

The exam information is based on the supplied project blueprint and available model patterns. Official syllabus or rule changes can be updated locally as needed.

## Offline Data

Learning data is stored on the device using:

- `shared_preferences` for selected class, settings, and cached profile values
- Application-support JSON files for practice progress, bookmarks, mistakes, statistics, and history

The local learning store supports atomic JSON writes with temporary and backup files. The app does not currently synchronize data with Firebase or a remote server.

## Project Structure

```text
lib/
  app.dart                       # MaterialApp, theme, and routes
  main.dart                      # Application entry point
  config/                        # Application configuration
  connectivity/                  # Internet connectivity handling
  data/
    class_8/                     # Class 8 chapter content
    class_9/                     # Class 9 chapter content
    class_10/                    # Class 10 chapter content
      math/
      science/
      hindi/
      history/
      geography/
      political_science/
      economics/
      disaster_management/
  design_system/                 # Colors, themes, components, typography, motion
  navigation/
    student_navigation_shell.dart
  screens/
    exam/
    practice/
    all_subjects_screen.dart
    student_home_page.dart
    settings_screen.dart
    welcome_screen.dart
    social_studies_subject_screen.dart
  services/
    local_learning_store.dart
    math_question_service.dart
    science_question_service.dart
    hindi_question_service.dart
test/
```

## Main Packages

- `flutter`
- `material_ui`
- `shared_preferences`
- `path_provider`
- `cupertino_icons`
- `flutter_launcher_icons`
- `flutter_lints`
- `flutter_test`

## Android Configuration

- Application ID: `com.harsh.vision_class`
- Namespace: `com.harsh.vision_class`
- Minimum SDK is provided by the Flutter project configuration
- Debug APK output: `build/app/outputs/flutter-apk/app-debug.apk`
- App label: Vision Class
- Launcher icon generated from `lib/logo.png`

## Requirements

- Windows with Flutter SDK
- Android SDK
- Android device or emulator
- Dart SDK managed by Flutter

## Setup

From the project root:

```powershell
flutter pub get
flutter run
```

For a debug Android build:

```powershell
flutter build apk --debug
```

The APK is created at:

```text
build/app/outputs/flutter-apk/app-debug.apk
```

## Install on a Connected Android Device

```powershell
adb -s <DEVICE_ID> install -r build\app\outputs\flutter-apk\app-debug.apk
adb -s <DEVICE_ID> shell am start -n com.harsh.vision_class/.MainActivity
```

List connected devices:

```powershell
flutter devices
```

## Testing

Run the complete test suite:

```powershell
flutter test
```

Run static analysis:

```powershell
flutter analyze
```

Current test coverage includes:

- Welcome screen behavior
- Class 10 Math and Science content boundaries
- Hindi shared-grammar behavior
- Snackbar feedback behavior

## Data and Content Notes

- Chapter and MCQ content is stored as local Dart data under `lib/data/`.
- The project is offline-first.
- Practice estimates, exercise distributions, and model patterns should not be presented as guaranteed official board distributions until validated against current Bihar Board materials.
- Optional and language-subject content should be verified against the official syllabus before public release.

## Version

- Application version: `1.0.0+1`
