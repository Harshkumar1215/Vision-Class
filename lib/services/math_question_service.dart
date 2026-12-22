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
        3: "चतुर्भुजों को समझना",
        4: "प्रायोगिक ज्यामिति",
        5: "आँकड़ों का प्रबंधन",
        6: "वर्ग और वर्गमूल",
        7: "घन और घनमूल",
        8: "राशियों की तुलना",
        9: "बीजीय व्यंजक एवं सर्वसमिकाएँ",
        10: "ठोस आकारों का चित्रण",
        11: "क्षेत्रमिति",
        12: "घातांक और घात",
        13: "प्रत्यक्ष एवं प्रतिलोम समानुपात",
        14: "गुणनखंडन",
        15: "आलेखों से परिचय",
        16: "संख्याओं के साथ खेलना",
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
        9: "समांतर चतुर्भुजों और त्रिभुजों के क्षेत्रफल",
        10: "वृत्त",
        11: "रचनाएँ",
        12: "हीरोन का सूत्र",
        13: "पृष्ठीय क्षेत्रफल एवं आयतन",
        14: "सांख्यिकी",
        15: "प्रायिकता",
      };
    } else if (classNumber == 10) {
      return chapterTitles;
    }
    return const {};
  }

  static List<MathMcq> getQuestionsForChapter(
    int classNumber,
    int chapterNumber,
  ) {
    if (classNumber == 10) {
      return questionsForChapter(chapterNumber); // Real Class 10 question bank
    } else {
      return []; // Return empty list for Class 8 and 9 (Questions to be added later)
    }
  }

  static List<List<MathMcq>> getPracticeSetsForChapter(
    int classNumber,
    int chapterNumber,
  ) {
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
