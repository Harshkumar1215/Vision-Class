# Bihar Board Class 10 Hindi (मातृभाषा) – MCQ Bank

- 12 गोधूलि गद्य पाठ × 500 = 6,000
- 12 गोधूलि काव्य पाठ × 500 = 6,000
- 5 वर्णिका पाठ × 500 = 2,500
- 5 supplementary grammar practice units × 500 = 2,500
- Total 17,000 MCQ records.

All questions use four distinct text options, a zero-based correctIndex (0=A, 1=B, 2=C, 3=D), correct answer text and a short explanation. Pure Dart 3; records are static const lists. The first three sections follow the 29 literary lessons in the Bihar Board Hindi syllabus. The grammar units are an editorial grouping of common grammar topics, not five official textbook chapters. Writing skills/अनुच्छेद, पत्र, निबंध and unseen passage practice are not included.

## Flutter integration

Copy lib/ into your app's lib/hindi/ folder.

```dart
import 'hindi/hindi_question_bank.dart' as hindi;
final questions = hindi.questionsForChapter(1);
final q = questions.first;
print(q.question);
print(q.options);
print(q.correctIndex);
print(q.answer);
print(q.explanation);
final isCorrect = q.isCorrect(0);
```

Use hindi.questionsForSection('गद्य'), hindi.questionsForSection('काव्य'), hindi.questionsForSection('वर्णिका') or hindi.questionsForSection('व्याकरण'). Other exports: allHindiQuestions, questionsByChapter, chapterTitles and chapterSections. Each MCQ has toJson().

## Content and accuracy

The literary bank uses a curated set of chapter-specific facts, author/genre metadata, themes and vocabulary, checked against syllabus listings and chapter summaries. The grammar bank uses example pairs and definitions. The questions are original practice wording and do not reproduce full textbook passages or official previous-year questions. Questions use direct recall, incorrect-match, two- and three-part matching, and two-statement formats. There are 500 distinct stems in each unit, but the underlying concepts necessarily recur as different combinations. This is not a collection of 17,000 independently authored facts.

All records were checked for four distinct text options, answer-index consistency, nonempty explanations, chapter ID and duplicate stems. These automated checks do not prove factual accuracy or eliminate every possible ambiguity in literary interpretation. The facts and explanations should be independently reviewed by a Hindi teacher before publishing or scoring students. A Dart SDK was unavailable during creation; with Dart 3 installed, run:

```sh
dart run bin/validate.dart
```

See validation_summary.json for counts, and review/ for the reference fact sets used by the generator.

## References
- SCERT Bihar textbook listing: https://scert.bihar.gov.in/textbooks
- Bihar Education Project Council गोधूलि: https://bepclots.bihar.gov.in/class-x-godhuli/
- 2026–27 syllabus overview: https://www.shiksha.com/boards/bseb-10th-board-syllabus
- Chapter list and author names: https://bsebexamguide.com/class-10-hindi-notes/
- वर्णिका contents: https://biharboardbook.com/pdf/Bihar-Board-Class-10th-Books-Varnika-BhagII-Varnika-BhagII.pdf
- Supplementary thematic verification: https://gyanghar.in/ncert-class-10/bihar-class-10-hindi-medium/bihar-class-10-hindi-medium-hindi/bihar-class-10-hindi-summary/gadya-khand-summary
- Supplementary poetry summaries: https://gyanghar.in/ncert-class-10/bihar-class-10-hindi-medium/bihar-class-10-hindi-medium-hindi/bihar-class-10-hindi-summary/kavya-khand-summary
