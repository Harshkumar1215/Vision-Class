import '../data/class_10/science/science_question_bank.dart';

class ScienceQuestionService {
  const ScienceQuestionService._();

  static List<Map<String, dynamic>> getScienceChapters(int classNumber) {
    final titles = _getTitlesForClass(classNumber);
    return titles.entries.map((entry) {
      final chNum = entry.key;
      final chTitle = entry.value;
      final qs = getQuestionsForChapter(classNumber, chNum);
      return {
        'id': 'science_class_${classNumber}_ch_$chNum',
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
        1: "फसल उत्पादन एवं प्रबंधन",
        2: "सूक्ष्मजीव : मित्र एवं शत्रु",
        3: "संश्लेषित रेशे और प्लास्टिक",
        4: "धातु एवं अधातु",
        5: "कोयला और पेट्रोलियम",
        6: "दहन और ज्वाला",
        7: "पौधों एवं जंतुओं का संरक्षण",
        8: "कोशिका : संरचना एवं प्रकार्य",
        9: "जंतुओं में जनन",
        10: "किशोरावस्था की ओर",
        11: "बल तथा दाब",
        12: "घर्षण",
        13: "ध्वनि",
        14: "विद्युत धारा के रासायनिक प्रभाव",
        15: "कुछ प्राकृतिक परिघटनाएँ",
        16: "प्रकाश",
        17: "तारे एवं सौर परिवार",
        18: "वायु तथा जल प्रदूषण",
      };
    } else if (classNumber == 9) {
      return {
        1: "हमारे आस-पास के पदार्थ",
        2: "क्या हमारे आस-पास के पदार्थ शुद्ध हैं?",
        3: "परमाणु एवं अणु",
        4: "परमाणु की संरचना",
        5: "जीवन की मौलिक इकाई",
        6: "ऊतक",
        7: "जीवों में विविधता",
        8: "गति",
        9: "बल तथा गति के नियम",
        10: "गुरुत्वाकर्षण",
        11: "कार्य तथा ऊर्जा",
        12: "ध्वनि",
        13: "हम बीमार क्यों होते हैं?",
        14: "प्राकृतिक संपदा",
        15: "खाद्य संसाधनों में सुधार",
      };
    } else if (classNumber == 10) {
      return chapterTitles;
    }
    return const {};
  }

  static List<ScienceMcq> getQuestionsForChapter(
    int classNumber,
    int chapterNumber,
  ) {
    if (classNumber == 10) {
      return questionsForChapter(chapterNumber); // Real Class 10 question bank
    } else {
      return []; // Return empty list for Class 8 and 9 (Questions to be added later)
    }
  }

  static List<List<ScienceMcq>> getPracticeSetsForChapter(
    int classNumber,
    int chapterNumber,
  ) {
    final qs = getQuestionsForChapter(classNumber, chapterNumber);
    final sets = <List<ScienceMcq>>[];
    for (int i = 0; i < 10; i++) {
      final start = i * 50;
      final end = (start + 50 < qs.length) ? start + 50 : qs.length;
      if (start < qs.length) {
        sets.add(qs.sublist(start, end));
      } else if (qs.isNotEmpty) {
        final padded = List<ScienceMcq>.generate(
          50,
          (idx) => qs[idx % qs.length],
        );
        sets.add(padded);
      }
    }
    return sets;
  }
}
