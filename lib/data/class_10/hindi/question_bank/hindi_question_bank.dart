import 'hindi_mcq.dart';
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
import 'chapters/chapter_17.dart';
import 'chapters/chapter_18.dart';
import 'chapters/chapter_19.dart';
import 'chapters/chapter_20.dart';
import 'chapters/chapter_21.dart';
import 'chapters/chapter_22.dart';
import 'chapters/chapter_23.dart';
import 'chapters/chapter_24.dart';
import 'chapters/chapter_25.dart';
import 'chapters/chapter_26.dart';
import 'chapters/chapter_27.dart';
import 'chapters/chapter_28.dart';
import 'chapters/chapter_29.dart';
import '../../hindi_grammar/chapter_30.dart';
import '../../hindi_grammar/chapter_31.dart';
import '../../hindi_grammar/chapter_32.dart';
import '../../hindi_grammar/chapter_33.dart';
import '../../hindi_grammar/chapter_34.dart';

export 'hindi_mcq.dart';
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
export 'chapters/chapter_17.dart';
export 'chapters/chapter_18.dart';
export 'chapters/chapter_19.dart';
export 'chapters/chapter_20.dart';
export 'chapters/chapter_21.dart';
export 'chapters/chapter_22.dart';
export 'chapters/chapter_23.dart';
export 'chapters/chapter_24.dart';
export 'chapters/chapter_25.dart';
export 'chapters/chapter_26.dart';
export 'chapters/chapter_27.dart';
export 'chapters/chapter_28.dart';
export 'chapters/chapter_29.dart';
export '../../hindi_grammar/chapter_30.dart';
export '../../hindi_grammar/chapter_31.dart';
export '../../hindi_grammar/chapter_32.dart';
export '../../hindi_grammar/chapter_33.dart';
export '../../hindi_grammar/chapter_34.dart';

const Map<int, String> chapterTitles = {
  1: "श्रम विभाजन और जाति प्रथा",
  2: "विष के दाँत",
  3: "भारत से हम क्या सीखें",
  4: "नाखून क्यों बढ़ते हैं",
  5: "नागरी लिपि",
  6: "बहादुर",
  7: "परंपरा का मूल्यांकन",
  8: "जित-जित मैं निरखत हूँ",
  9: "आविन्यों",
  10: "मछली",
  11: "नौबतखाने में इबादत",
  12: "शिक्षा और संस्कृति",
  13: "राम नाम बिनु बिरथे जगि जनमा / जो नर दुख में दुख नहिं मानै",
  14: "प्रेम अयनि श्री राधिका / करील के कुंजन ऊपर वारौं",
  15: "अति सूधो सनेह को मारग है / मो अँसुवानिहिं लै बरसौ",
  16: "स्वदेशी",
  17: "भारतमाता",
  18: "जनतंत्र का जन्म",
  19: "हिरोशिमा",
  20: "एक वृक्ष की हत्या",
  21: "हमारी नींद",
  22: "अक्षर-ज्ञान",
  23: "लौटकर आऊँगा फिर",
  24: "मेरे बिना तुम प्रभु",
  25: "दही वाली मंगम्मा",
  26: "ढहते विश्वास",
  27: "माँ",
  28: "नगर",
  29: "धरती कब तक घूमेगी",
  30: "वर्ण, वर्तनी और संधि",
  31: "समास, उपसर्ग और प्रत्यय",
  32: "शब्द-भेद, लिंग, वचन, कारक और काल",
  33: "शब्द-भंडार",
  34: "वाक्य, मुहावरे, अलंकार और रस",
};

const Map<int, String> chapterSections = {
  1: "गद्य",
  2: "गद्य",
  3: "गद्य",
  4: "गद्य",
  5: "गद्य",
  6: "गद्य",
  7: "गद्य",
  8: "गद्य",
  9: "गद्य",
  10: "गद्य",
  11: "गद्य",
  12: "गद्य",
  13: "काव्य",
  14: "काव्य",
  15: "काव्य",
  16: "काव्य",
  17: "काव्य",
  18: "काव्य",
  19: "काव्य",
  20: "काव्य",
  21: "काव्य",
  22: "काव्य",
  23: "काव्य",
  24: "काव्य",
  25: "वर्णिका",
  26: "वर्णिका",
  27: "वर्णिका",
  28: "वर्णिका",
  29: "वर्णिका",
  30: "व्याकरण",
  31: "व्याकरण",
  32: "व्याकरण",
  33: "व्याकरण",
  34: "व्याकरण",
};

const Map<int, List<HindiMcq>> questionsByChapter = {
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
  17: chapter17Questions,
  18: chapter18Questions,
  19: chapter19Questions,
  20: chapter20Questions,
  21: chapter21Questions,
  22: chapter22Questions,
  23: chapter23Questions,
  24: chapter24Questions,
  25: chapter25Questions,
  26: chapter26Questions,
  27: chapter27Questions,
  28: chapter28Questions,
  29: chapter29Questions,
  30: chapter30Questions,
  31: chapter31Questions,
  32: chapter32Questions,
  33: chapter33Questions,
  34: chapter34Questions,
};

List<HindiMcq> get allHindiQuestions => List.unmodifiable(questionsByChapter.values.expand((items) => items));

List<HindiMcq> questionsForChapter(int chapter) => questionsByChapter[chapter] ?? const <HindiMcq>[];

List<HindiMcq> questionsForSection(String section) => List.unmodifiable(questionsByChapter.entries.where((entry) => chapterSections[entry.key] == section).expand((entry) => entry.value));
