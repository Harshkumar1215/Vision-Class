import 'science_mcq.dart';
import 'chapters/chapter_01.dart';
import 'chapters/chapter_02.dart';
import 'chapters/chapter_03.dart';
import 'chapters/chapter_04.dart';
import 'chapters/chapter_05.dart';
import 'chapters/chapter_06.dart';
import 'chapters/chapter_07.dart';
import 'chapters/chapter_08.dart';
import 'chapters/chapter_09.dart';
import 'chapters/chapter_10.dart';
import 'chapters/chapter_11.dart';
import 'chapters/chapter_12.dart';
import 'chapters/chapter_13.dart';
import 'chapters/chapter_14.dart';
import 'chapters/chapter_15.dart';
import 'chapters/chapter_16.dart';

export 'science_mcq.dart';
export 'chapters/chapter_01.dart';
export 'chapters/chapter_02.dart';
export 'chapters/chapter_03.dart';
export 'chapters/chapter_04.dart';
export 'chapters/chapter_05.dart';
export 'chapters/chapter_06.dart';
export 'chapters/chapter_07.dart';
export 'chapters/chapter_08.dart';
export 'chapters/chapter_09.dart';
export 'chapters/chapter_10.dart';
export 'chapters/chapter_11.dart';
export 'chapters/chapter_12.dart';
export 'chapters/chapter_13.dart';
export 'chapters/chapter_14.dart';
export 'chapters/chapter_15.dart';
export 'chapters/chapter_16.dart';

const Map<int, String> chapterTitles = {
  1: "रासायनिक अभिक्रियाएँ एवं समीकरण",
  2: "अम्ल, क्षारक एवं लवण",
  3: "धातु एवं अधातु",
  4: "कार्बन एवं उसके यौगिक",
  5: "तत्वों का आवर्त वर्गीकरण",
  6: "जैव प्रक्रम",
  7: "नियंत्रण एवं समन्वय",
  8: "जीव जनन कैसे करते हैं?",
  9: "आनुवंशिकता एवं जैव विकास",
  10: "प्रकाश – परावर्तन तथा अपवर्तन",
  11: "मानव नेत्र तथा रंग-बिरंगा संसार",
  12: "विद्युत",
  13: "विद्युत धारा के चुंबकीय प्रभाव",
  14: "ऊर्जा के स्रोत",
  15: "हमारा पर्यावरण",
  16: "प्राकृतिक संसाधनों का संपोषित प्रबंधन",
};

const Map<int, List<ScienceMcq>> questionsByChapter = {
  1: chapter01Questions,
  2: chapter02Questions,
  3: chapter03Questions,
  4: chapter04Questions,
  5: chapter05Questions,
  6: chapter06Questions,
  7: chapter07Questions,
  8: chapter08Questions,
  9: chapter09Questions,
  10: chapter10Questions,
  11: chapter11Questions,
  12: chapter12Questions,
  13: chapter13Questions,
  14: chapter14Questions,
  15: chapter15Questions,
  16: chapter16Questions,
};

List<ScienceMcq> get allScienceQuestions =>
    List.unmodifiable(questionsByChapter.values.expand((items) => items));

List<ScienceMcq> questionsForChapter(int chapter) =>
    questionsByChapter[chapter] ?? const <ScienceMcq>[];
