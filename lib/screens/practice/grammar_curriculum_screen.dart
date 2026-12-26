import 'package:material_ui/material_ui.dart';

import '../../data/class_10/sanskrit_grammar/chapter_01.dart';
import '../../data/class_10/sanskrit_grammar/chapter_02.dart';
import '../../data/class_10/sanskrit_grammar/chapter_03.dart';
import '../../data/class_10/sanskrit_grammar/chapter_04.dart';
import '../../data/class_10/sanskrit_grammar/chapter_05.dart';
import '../../data/class_10/sanskrit_grammar/chapter_06.dart';
import '../../data/class_10/sanskrit_grammar/chapter_07.dart';
import '../../design_system/vision_components.dart';
import 'mcq_practice_page.dart';
import 'practice_collections_screen.dart';

const _sanskritChapters = [
  (Class10SanskritGrammarCh01.title, Class10SanskritGrammarCh01.questions),
  (Class10SanskritGrammarCh02.title, Class10SanskritGrammarCh02.questions),
  (Class10SanskritGrammarCh03.title, Class10SanskritGrammarCh03.questions),
  (Class10SanskritGrammarCh04.title, Class10SanskritGrammarCh04.questions),
  (Class10SanskritGrammarCh05.title, Class10SanskritGrammarCh05.questions),
  (Class10SanskritGrammarCh06.title, Class10SanskritGrammarCh06.questions),
  (Class10SanskritGrammarCh07.title, Class10SanskritGrammarCh07.questions),
];

enum GrammarCurriculum {
  sanskrit('Sanskrit Grammar', [
    "वर्णमाला · स्वर एवं व्यंजन",
    "उच्चारण स्थान · कण्ठ, तालु, मूर्धा, दन्त, ओष्ठ",
    "शब्दरूप · अकारान्त, आकारान्त, इकारान्त, ईकारान्त, उकारान्त",
    "सर्वनाम शब्दरूप · अस्मद्, युष्मद्, तत्, एतत्, किम्, इदम्",
    "धातुरूप · पठ्, गम्, भू, कृ, अस्, लिख्, दृश् आदि",
    "लकार · लट्, लङ्, लृट्, लोट्, विधिलिङ्",
    "पुरुष · प्रथम, मध्यम, उत्तम",
    "वचन · एकवचन, द्विवचन, बहुवचन",
    "लिंग · पुल्लिंग, स्त्रीलिंग, नपुंसकलिंग",
    "विभक्ति · प्रथमा से सप्तमी एवं सम्बोधन",
    "कारक · कर्ता, कर्म, करण, सम्प्रदान, अपादान, अधिकरण",
    "उपपद विभक्ति · विशेष शब्दों के साथ विभक्ति प्रयोग",
    "स्वर संधि · दीर्घ, गुण, वृद्धि, यण्, अयादि",
    "व्यंजन संधि · प्रमुख व्यंजन संधि नियम",
    "विसर्ग संधि · विसर्ग के परिवर्तन",
    "समास · तत्पुरुष, कर्मधारय, द्विगु, द्वंद्व, बहुव्रीहि, अव्ययीभाव",
    "उपसर्ग · प्र, परा, अप, सम्, अनु, अव, नि आदि",
    "कृत प्रत्यय · क्त्वा, ल्यप्, तुमुन्, क्त, क्तवतु, शतृ, शानच्",
    "तद्धित प्रत्यय · मतुप्, ठक्, त्व, तल् आदि",
    "स्त्री प्रत्यय · टाप्, ङीप् आदि",
    "अव्यय · च, अपि, एव, अत्र, तत्र, यदा, तदा आदि",
    "संख्यावाचक शब्द · संस्कृत में 1 से 100 तक गिनती",
    "समय लेखन · संस्कृत में समय बताना",
    "वाच्य परिवर्तन · कर्तृवाच्य, कर्मवाच्य, भाववाच्य",
    "अशुद्धि संशोधन · लिंग, वचन, पुरुष एवं विभक्ति",
    "पर्यायवाची शब्द · समानार्थक शब्द",
    "विपर्यय शब्द · विलोम शब्द",
    "प्रश्न निर्माण · कः, का, किम्, कुत्र, कदा, कथम्",
    "अन्वय · श्लोकों का गद्यक्रम",
    "भावार्थ · श्लोक का अर्थ",
    "संस्कृत से हिंदी अनुवाद · वाक्य एवं गद्यांश",
    "हिंदी से संस्कृत अनुवाद · सरल एवं संयुक्त वाक्य",
    "अपठित अवबोधनम् · गद्यांश आधारित प्रश्न",
    "पत्र लेखनम् · संस्कृत में पत्र",
    "चित्र वर्णनम् · चित्र आधारित वाक्य",
    "अनुच्छेद लेखनम् · संस्कृत में अनुच्छेद",
    "संवाद लेखनम् · संस्कृत संवाद",
    "कथा पूर्तिः · रिक्त स्थान द्वारा कहानी पूर्ण करना",
    "श्लोक अध्ययन · अर्थ, अन्वय एवं व्याख्या",
    "वाक्य निर्माण · व्याकरण आधारित वाक्य",
  ]),
  english('English Grammar', [
    "Parts of Speech",
    "Noun",
    "Pronoun",
    "Adjective",
    "Verb",
    "Adverb",
    "Preposition",
    "Conjunction",
    "Interjection",
    "Articles",
    "Tenses",
    "Active and Passive Voice",
    "Direct and Indirect Speech",
    "Modals",
    "Subject-Verb Agreement",
    "Determiners",
    "Clauses",
    "Phrases",
    "Transformation of Sentences",
    "Question Tags",
    "Synonyms",
    "Antonyms",
    "One Word Substitution",
    "Idioms and Phrases",
    "Error Correction",
    "Punctuation",
    "Translation",
    "Letter Writing",
    "Application Writing",
    "Essay Writing",
    "Paragraph Writing",
    "Story Writing",
    "Unseen Passage",
  ]);

  const GrammarCurriculum(this.title, this.topics);

  final String title;
  final List<String> topics;
}

class GrammarCurriculumScreen extends StatelessWidget {
  const GrammarCurriculumScreen({
    super.key,
    required this.selectedClass,
    required this.curriculum,
  });

  final int selectedClass;
  final GrammarCurriculum curriculum;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(curriculum.title)),
      body: VisionScreenBody(
        children: [
          VisionPremiumBanner(
            title: curriculum.title,
            description: 'Shared grammar study outline',
            icon: Icons.translate_outlined,
          ),
          const SizedBox(height: 16),
          if (curriculum == GrammarCurriculum.english)
            const Text('English Grammar MCQs are not available yet.')
          else
            FilledButton.icon(
              icon: const Icon(Icons.play_arrow_rounded),
              label: const Text('Open practice sets'),
              onPressed: () => Navigator.of(context).push<void>(
                MaterialPageRoute(
                  builder: (_) => const PracticeCollectionsScreen(
                    title: 'Sanskrit Grammar',
                    subjectFilter: 'Sanskrit Grammar',
                  ),
                ),
              ),
            ),
          const SizedBox(height: 16),
          if (curriculum == GrammarCurriculum.sanskrit && selectedClass == 10)
            ..._sanskritChapterTiles(context),
          const VisionSectionTitle('Study Topics'),
          const SizedBox(height: 8),
          for (final topic in curriculum.topics)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: VisionCard(
                child: ListTile(
                  leading: const Icon(Icons.menu_book_outlined),
                  title: Text(topic.split(' · ').first),
                  subtitle: topic.contains(' · ')
                      ? Text(topic.split(' · ').last)
                      : null,
                ),
              ),
            ),
        ],
      ),
    );
  }

  List<Widget> _sanskritChapterTiles(BuildContext context) {
    const setSize = 100;
    return [
      const VisionSectionTitle('Chapter Practice'),
      for (final (title, questions) in _sanskritChapters)
        ExpansionTile(
          title: Text(title),
          subtitle: Text('${questions.length} MCQs'),
          children: [
            for (var start = 0; start < questions.length; start += setSize)
              ListTile(
                title: Text('Set ${start ~/ setSize + 1}'),
                trailing: const Icon(Icons.chevron_right),
                onTap: () {
                  final set = [
                    for (final question in questions.skip(start).take(setSize))
                      MCQQuestion(
                        id: question.id,
                        question: question.question,
                        options: question.options,
                        correctIndex: question.correctIndex,
                        explanation: question.explanation,
                      ),
                  ];
                  Navigator.of(context).push<void>(
                    MaterialPageRoute(
                      builder: (_) => MCQPracticePage(
                        subject: curriculum.title,
                        chapter: title,
                        classNumber: selectedClass,
                        setNumber: start ~/ setSize + 1,
                        questions: set,
                        showClassLabel: false,
                      ),
                    ),
                  );
                },
              ),
          ],
        ),
      const SizedBox(height: 16),
    ];
  }
}
