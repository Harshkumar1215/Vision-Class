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
import 'chapter_19.dart';
import 'chapter_20.dart';
import 'english_chapters.dart';
import 'english_literature_mcq.dart';

const _chapterQuestions = <List<EnglishLiteratureMcq>>[
  englishChapter01Questions,
  englishChapter02Questions,
  englishChapter03Questions,
  englishChapter04Questions,
  englishChapter05Questions,
  englishChapter06Questions,
  englishChapter07Questions,
  englishChapter08Questions,
  englishChapter09Questions,
  englishChapter10Questions,
  englishChapter11Questions,
  englishChapter12Questions,
  englishChapter13Questions,
  englishChapter14Questions,
  englishChapter15Questions,
  englishChapter16Questions,
  englishChapter17Questions,
  englishChapter18Questions,
  englishChapter19Questions,
  englishChapter20Questions,
];

final class10EnglishLiteratureQuestions =
    Map<String, List<EnglishLiteratureMcq>>.unmodifiable(
      Map.fromIterables(
        class10EnglishChapters.values.expand((titles) => titles),
        _chapterQuestions,
      ),
    );
