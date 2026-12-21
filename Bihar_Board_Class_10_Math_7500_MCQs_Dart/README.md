# Bihar Board Class 10 Mathematics – Hindi MCQ Bank

- 15 chapters × 500 = 7,500 Hindi MCQ records.
- Includes the full 15-chapter syllabus described by BSEB syllabus guides, including chapter 11 (रचनाएँ). The rationalized SCERT PDF has a different chapter count; confirm the edition your students follow.
- Four options per question with zero-based correctIndex (0=A, 1=B, 2=C, 3=D), answer and a short worked explanation.
- Pure Dart 3. All records are static const lists with no runtime generation or external dependencies.

## Integration in Flutter

Copy the contents of lib/ into your app's lib/math/ folder.

```dart
import 'math/math_question_bank.dart' as math;

final questions = math.questionsForChapter(1);
final q = questions.first;
print(q.question);
print(q.options);
print(q.correctIndex);
print(q.answer);
print(q.explanation);
final isCorrect = q.isCorrect(0);
```

All chapters: math.questionsByChapter; names: math.chapterTitles; all questions: math.allMathQuestions.
The import prefix avoids overlap with the Science question bank's field names. Each record has toJson() for app storage.

## Coverage and validation

Questions are programmatically authored from chapter-specific question types using varied numerical parameters; they are not official BSEB PYQs or 7,500 independent concepts. Some problems are closely related practice variants. Values are calculated with exact rational arithmetic wherever relevant; fractions are shown in simplest form. Text options on conceptual questions represent distinct choices. Constructions questions use dimensions, ratios, construction steps and tangent geometry rather than requiring diagrams.

Structural validation confirmed precisely 500 records per chapter, unique stems within each chapter, four text-distinct options (exact numeric choices are canonicalized), correct answer index and nonempty explanation. See validation_summary.json. A Dart SDK was not available during creation, so compiling the code and independent teacher review are still recommended. If Dart is installed run:

```sh
dart run bin/validate.dart
```

Syllabus references:
- https://www.pw.live/bseb/exams/bihar-board-class-10-maths-syllabus (full 15-chapter list)
- https://school.careers360.com/hi/articles/bihar-board-10th-syllabus
- https://scert.bihar.gov.in/public/uploads/eresources/Math-10th.pdf (rationalized textbook edition)
