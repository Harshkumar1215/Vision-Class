import 'chapter_01.dart';
import 'chapter_02.dart';
import 'chapter_03.dart';
import 'chapter_04.dart';
import 'chapter_05.dart';
import 'chapter_06.dart';
import 'chapter_07.dart';

const class10SanskritGrammarChapters = [
  (Class10SanskritGrammarCh01.title, Class10SanskritGrammarCh01.questions),
  (Class10SanskritGrammarCh02.title, Class10SanskritGrammarCh02.questions),
  (Class10SanskritGrammarCh03.title, Class10SanskritGrammarCh03.questions),
  (Class10SanskritGrammarCh04.title, Class10SanskritGrammarCh04.questions),
  (Class10SanskritGrammarCh05.title, Class10SanskritGrammarCh05.questions),
  (Class10SanskritGrammarCh06.title, Class10SanskritGrammarCh06.questions),
  (Class10SanskritGrammarCh07.title, Class10SanskritGrammarCh07.questions),
];

final int class10SanskritGrammarQuestionCount =
    class10SanskritGrammarChapters.fold<int>(
      0,
      (total, chapter) => total + chapter.$2.length,
    );
