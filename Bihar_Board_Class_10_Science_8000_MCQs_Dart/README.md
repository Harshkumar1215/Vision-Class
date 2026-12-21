# Bihar Board Class 10 Science – Hindi MCQ Bank

- 16 chapters × 500 = 8,000 MCQ records.
- Hindi medium, based on the full 16-chapter Bihar Board NCERT-based science chapter list.
- Four options per question; one key, answer text and short explanation.
- Pure Dart 3; no Flutter or third-party dependencies.
- The records are static Dart const lists, not generated at app runtime.

## Flutter integration

Copy the contents of lib/ into your Flutter project's lib/science/ folder.

```dart
import 'science/science_question_bank.dart';

final questions = questionsForChapter(1);
final q = questions.first;
print(q.question);
print(q.options);
print(q.correctIndex); // 0=A, 1=B, 2=C, 3=D
print(q.answer);
print(q.explanation);
final isCorrect = q.isCorrect(0);
```

All chapters are also available via `questionsByChapter`, `chapterTitles`, and `allScienceQuestions`.
Each record exports a JSON-compatible map using `toJson()`.

## Content and validation

Original practice-question wording, not an official BSEB question paper or previous-year question collection.
Each chapter uses 48 curated concept/fact pairs, combined into recall, reverse recall, incorrect-match, two- and three-concept matching questions. Some chapters include calculated numerical variants. The records have unique question text within a chapter, but related knowledge and similar question formats are intentionally repeated; they are not 8,000 independently authored concepts.
Explanations are concise correct relationships or calculation steps.
Chapter list references:
- https://scert.bihar.gov.in/textbooks
- https://www.pw.live/bseb/exams/bihar-board-class-10-science-syllabus
- https://byjus.com/bihar-board/class-10-science-textbook/

The generation checks confirmed 500 records per chapter, unique question stems within each chapter, exactly four distinct options, valid correct index, matching answer and nonempty explanation. See validation_summary.json.

A Dart runtime was not installed in the creation environment, so compilation has not been verified. With Dart 3 installed, run:

```sh
dart run bin/validate.dart
```

Please have the questions checked by a science teacher before using them as a scored exam or publishing them to students. The content has not received independent subject-matter review.
