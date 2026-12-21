import '../data/class_10/math/math_question_bank.dart';

class MathQuestionService {
  const MathQuestionService._();

  static List<Map<String, dynamic>> getMathChapters(int classNumber) {
    final titles = _getTitlesForClass(classNumber);
    return titles.entries.map((entry) {
      final chNum = entry.key;
      final chTitle = entry.value;
      final qs = getQuestionsForChapter(classNumber, chNum);
      return {
        'id': 'math_class_${classNumber}_ch_$chNum',
        'chapterNumber': chNum,
        'name': 'अध्याय $chNum: $chTitle',
        'title': chTitle,
        'chapterCount': 1,
        'questionCount': qs.length,
        'practiceSetsCount': 10,
      };
    }).toList();
  }

  static Map<int, String> _getTitlesForClass(int classNumber) {
    if (classNumber == 8) {
      return {
        1: "परिमेय संख्याएँ",
        2: "एक चर वाले रैखिक समीकरण",
        3: "ज्यामितीय आकृतियों की समझ",
        4: "आँकड़ों का प्रबंधन",
        5: "वर्ग और वर्गमूल",
        6: "घन और घनमूल",
        7: "ज्यामितीय आकृतियों की रचना",
        8: "राशियों की तुलना",
        9: "बीजीय व्यंजक एवं सर्वसमिकाएँ",
        10: "घातांक और घात",
        11: "समानुपात",
        12: "ठोस आकारों का चित्रण",
        13: "क्षेत्रमिति",
        14: "गुणनखंड",
        15: "आलेख",
        16: "संख्याओं की पहेलियाँ",
      };
    } else if (classNumber == 9) {
      return {
        1: "संख्या पद्धति",
        2: "बहुपद",
        3: "निर्देशांक ज्यामिति",
        4: "दो चरों वाले रैखिक समीकरण",
        5: "यूक्लिड की ज्यामिति का परिचय",
        6: "रेखाएँ और कोण",
        7: "त्रिभुज",
        8: "चतुर्भुज",
        9: "वृत्त",
        10: "हीरोन का सूत्र",
        11: "पृष्ठीय क्षेत्रफल और आयतन",
        12: "सांख्यिकी",
        13: "समांतर चतुर्भुजों और त्रिभुजों के क्षेत्रफल",
        14: "रचनाएँ",
        15: "प्रायिकता",
      };
    } else {
      return chapterTitles; // Class 10 (Real 7,500 MCQs across 15 chapters)
    }
  }

  static List<MathMcq> getQuestionsForChapter(int classNumber, int chapterNumber) {
    if (classNumber == 10) {
      return questionsForChapter(chapterNumber); // Real Class 10 question bank
    } else {
      return []; // Return empty list for Class 8 and 9 (Questions to be added later)
    }
  }

  static List<List<MathMcq>> getPracticeSetsForChapter(int classNumber, int chapterNumber) {
    final qs = getQuestionsForChapter(classNumber, chapterNumber);
    final sets = <List<MathMcq>>[];
    for (int i = 0; i < 10; i++) {
      final start = i * 50;
      final end = (start + 50 < qs.length) ? start + 50 : qs.length;
      if (start < qs.length) {
        sets.add(qs.sublist(start, end));
      } else if (qs.isNotEmpty) {
        final padded = List<MathMcq>.generate(50, (idx) => qs[idx % qs.length]);
        sets.add(padded);
      }
    }
    return sets;
  }
}
