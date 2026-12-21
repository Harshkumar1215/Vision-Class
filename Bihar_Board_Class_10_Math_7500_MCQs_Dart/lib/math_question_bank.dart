import 'math_mcq.dart';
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

export 'math_mcq.dart';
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

const Map<int, String> chapterTitles = {
  1: "वास्तविक संख्याएँ",
  2: "बहुपद",
  3: "दो चर वाले रैखिक समीकरण युग्म",
  4: "द्विघात समीकरण",
  5: "समांतर श्रेढ़ियाँ",
  6: "त्रिभुज",
  7: "निर्देशांक ज्यामिति",
  8: "त्रिकोणमिति का परिचय",
  9: "त्रिकोणमिति के कुछ अनुप्रयोग",
  10: "वृत्त",
  11: "रचनाएँ",
  12: "वृत्तों से संबंधित क्षेत्रफल",
  13: "पृष्ठीय क्षेत्रफल और आयतन",
  14: "सांख्यिकी",
  15: "प्रायिकता",
};

const Map<int, List<MathMcq>> questionsByChapter = {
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
};

List<MathMcq> get allMathQuestions => List.unmodifiable(questionsByChapter.values.expand((items) => items));

List<MathMcq> questionsForChapter(int chapter) => questionsByChapter[chapter] ?? const <MathMcq>[];
