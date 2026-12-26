import 'chapter_01.dart';
import 'chapter_02.dart';
import 'chapter_03.dart';
import 'chapter_04.dart';
import 'chapter_05.dart';
import 'chapter_06.dart';
import 'chapter_07.dart';

export 'english_grammar_mcq.dart';
export 'chapter_01.dart';
export 'chapter_02.dart';
export 'chapter_03.dart';
export 'chapter_04.dart';
export 'chapter_05.dart';
export 'chapter_06.dart';
export 'chapter_07.dart';

const class10EnglishGrammarChapters = [
  (Class10EnglishGrammarCh01.title, Class10EnglishGrammarCh01.questions),
  (Class10EnglishGrammarCh02.title, Class10EnglishGrammarCh02.questions),
  (Class10EnglishGrammarCh03.title, Class10EnglishGrammarCh03.questions),
  (Class10EnglishGrammarCh04.title, Class10EnglishGrammarCh04.questions),
  (Class10EnglishGrammarCh05.title, Class10EnglishGrammarCh05.questions),
  (Class10EnglishGrammarCh06.title, Class10EnglishGrammarCh06.questions),
  (Class10EnglishGrammarCh07.title, Class10EnglishGrammarCh07.questions),
];

final int class10EnglishGrammarQuestionCount =
    class10EnglishGrammarChapters.fold<int>(
      0,
      (total, chapter) => total + chapter.$2.length,
    );
