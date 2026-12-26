import 'chapter_01.dart';
import 'chapter_02.dart';
import 'chapter_03.dart';
import 'chapter_04.dart';
import 'chapter_05.dart';
import 'chapter_06.dart';
import 'chapter_07.dart';
import 'chapter_08.dart';
import 'chapter_09.dart';
import 'chapter_10.dart';
import 'chapter_11.dart';
import 'chapter_12.dart';
import 'chapter_13.dart';
import 'chapter_14.dart';
import 'chapter_15.dart';
import 'chapter_16.dart';
import 'chapter_17.dart';
import 'chapter_18.dart';
import 'english_grammar_mcq.dart';

const class10EnglishGrammarChapters = <(String, List<EnglishGrammarMcq>)>[
  (chapter01Title, chapter01Questions),
  (chapter02Title, chapter02Questions),
  (chapter03Title, chapter03Questions),
  (chapter04Title, chapter04Questions),
  (chapter05Title, chapter05Questions),
  (chapter06Title, chapter06Questions),
  (chapter07Title, chapter07Questions),
  (chapter08Title, chapter08Questions),
  (chapter09Title, chapter09Questions),
  (chapter10Title, chapter10Questions),
  (chapter11Title, chapter11Questions),
  (chapter12Title, chapter12Questions),
  (chapter13Title, chapter13Questions),
  (chapter14Title, chapter14Questions),
  (chapter15Title, chapter15Questions),
  (chapter16Title, chapter16Questions),
  (chapter17Title, chapter17Questions),
  (chapter18Title, chapter18Questions),
];

int get class10EnglishGrammarQuestionCount => class10EnglishGrammarChapters
    .fold(0, (total, chapter) => total + chapter.$2.length);
