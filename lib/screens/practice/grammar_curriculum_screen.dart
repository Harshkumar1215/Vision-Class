import 'package:material_ui/material_ui.dart';

import '../../data/class_10/english_grammar/english_grammar_question_bank.dart';
import '../../data/class_10/sanskrit_grammar/sanskrit_grammar_question_bank.dart';
import '../../design_system/practice_sets_gui.dart';
import '../../design_system/vision_colors.dart';
import '../../design_system/vision_components.dart';
import '../../design_system/vision_spacing.dart';
import '../../design_system/vision_typography.dart';
import '../history_chapter_list_screen.dart';
import 'mcq_practice_page.dart';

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
    if (curriculum == GrammarCurriculum.english && selectedClass == 10) {
      return _englishPractice(context);
    }
    return Scaffold(
      appBar: AppBar(title: Text(curriculum.title)),
      body: VisionScreenBody(
        children: [
          VisionPremiumBanner(
            title: curriculum.title,
            description:
                curriculum == GrammarCurriculum.sanskrit && selectedClass == 10
                ? '$class10SanskritGrammarQuestionCount MCQs across '
                      '${class10SanskritGrammarChapters.length} chapters'
                : 'Shared grammar study outline',
            icon: Icons.translate_outlined,
          ),
          const SizedBox(height: 16),
          if (curriculum == GrammarCurriculum.english)
            const Text('English Grammar MCQs are not available yet.'),
          const SizedBox(height: 16),
          if (curriculum == GrammarCurriculum.sanskrit && selectedClass == 10)
            ..._sanskritChapterTiles(context),
          if (curriculum == GrammarCurriculum.english) ...[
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
        ],
      ),
    );
  }

  Widget _englishPractice(BuildContext context) {
    const setSize = SocialStudiesPracticeSetListScreen.questionsPerSet;
    return Scaffold(
      appBar: AppBar(title: Text(curriculum.title)),
      body: VisionScreenBody(
        children: [
          VisionPremiumBanner(
            title: curriculum.title,
            description:
                '$class10EnglishGrammarQuestionCount MCQs across '
                '${class10EnglishGrammarChapters.length} chapters',
            icon: Icons.translate_outlined,
          ),
          const SizedBox(height: VisionSpacing.section),
          const VisionSectionTitle('Chapter Practice'),
          const SizedBox(height: VisionSpacing.item),
          for (final (index, (title, questions))
              in class10EnglishGrammarChapters.indexed)
            Padding(
              padding: const EdgeInsets.only(bottom: VisionSpacing.item),
              child: VisionCard(
                child: ListTile(
                  leading: CircleAvatar(child: Text('${index + 1}')),
                  title: Text(
                    title,
                    style: VisionTypography.chapterTitle(context),
                  ),
                  subtitle: Text(
                    '${questions.length} MCQs · '
                    '${(questions.length + setSize - 1) ~/ setSize} Sets',
                  ),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => Navigator.of(context).push<void>(
                    MaterialPageRoute(
                      builder: (_) => SocialStudiesPracticeSetListScreen(
                        classNumber: selectedClass,
                        chapterName: title,
                        subject: curriculum.title,
                        showClassLabel: false,
                        questions: [
                          for (final question in questions)
                            MCQQuestion(
                              id: question.id,
                              question: question.question,
                              options: question.options,
                              correctIndex: question.correctIndex,
                              explanation: question.explanation,
                            ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  List<Widget> _sanskritChapterTiles(BuildContext context) {
    const setSize = 50;
    return [
      const VisionSectionTitle('Chapter Practice'),
      const SizedBox(height: VisionSpacing.item),
      for (final (index, (title, questions))
          in class10SanskritGrammarChapters.indexed)
        if (questions.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(bottom: VisionSpacing.item),
            child: VisionCard(
              onTap: () {
                final sets = [
                  for (
                    var start = 0;
                    start < questions.length;
                    start += setSize
                  )
                    questions.skip(start).take(setSize).toList(),
                ];
                Navigator.of(context).push<void>(
                  MaterialPageRoute(
                    builder: (context) => Scaffold(
                      appBar: AppBar(title: Text(title)),
                      body: VisionScreenBody(
                        children: [
                          VisionPremiumBanner(
                            title: title,
                            description: 'व्याकरण · ${questions.length} MCQs',
                            icon: Icons.assignment_outlined,
                          ),
                          const SizedBox(height: VisionSpacing.section),
                          const VisionSectionTitle('Practice Sets'),
                          const SizedBox(height: VisionSpacing.item),
                          PracticeSetsGUI(
                            questionCounts: [
                              for (final set in sets) set.length,
                            ],
                            classNumber: selectedClass,
                            subject: curriculum.title,
                            chapter: title,
                            onSetTap: (setNumber) => Navigator.of(context)
                                .push<void>(
                                  PageRouteBuilder<void>(
                                    transitionDuration: Duration.zero,
                                    reverseTransitionDuration: Duration.zero,
                                    pageBuilder: (_, _, _) => MCQPracticePage(
                                      subject: curriculum.title,
                                      chapter: title,
                                      classNumber: selectedClass,
                                      setNumber: setNumber,
                                      showClassLabel: false,
                                      questions: [
                                        for (final question
                                            in sets[setNumber - 1])
                                          MCQQuestion(
                                            id: question.id,
                                            question: question.question,
                                            options: question.options,
                                            correctIndex: question.correctIndex,
                                            explanation: question.explanation,
                                          ),
                                      ],
                                    ),
                                  ),
                                ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
              child: Row(
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: VisionColors.crimsonRed.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      '${index + 1}',
                      style: const TextStyle(
                        color: VisionColors.crimsonRed,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  const SizedBox(width: VisionSpacing.item),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          title,
                          style: VisionTypography.chapterTitle(context),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'व्याकरण · ${questions.length} MCQs · ${(questions.length + setSize - 1) ~/ setSize} Sets',
                          style: Theme.of(context).textTheme.bodySmall
                              ?.copyWith(color: VisionColors.secondaryText),
                        ),
                      ],
                    ),
                  ),
                  const Icon(Icons.chevron_right),
                ],
              ),
            ),
          ),
    ];
  }
}
