import 'package:material_ui/material_ui.dart';

import '../../design_system/vision_components.dart';
import '../hindi_chapter_list_screen.dart';
import 'practice_collections_screen.dart';

enum GrammarCurriculum {
  hindi('Hindi Grammar', [
    "भाषा · भाषा, बोली, लिपि एवं व्याकरण",
    "वर्ण विचार · स्वर, व्यंजन, वर्णमाला",
    "शब्द विचार · शब्द एवं पद",
    "शब्दों का वर्गीकरण · तत्सम, तद्भव, देशज, विदेशी",
    "संज्ञा · परिभाषा एवं भेद",
    "सर्वनाम · परिभाषा एवं भेद",
    "विशेषण · विशेषण एवं विशेष्य",
    "क्रिया · सकर्मक, अकर्मक, सहायक क्रिया",
    "क्रिया विशेषण · प्रकार एवं प्रयोग",
    "अव्यय · संबंधबोधक, समुच्चयबोधक, विस्मयादिबोधक",
    "लिंग · पुल्लिंग एवं स्त्रीलिंग",
    "वचन · एकवचन एवं बहुवचन",
    "कारक · आठ कारक एवं विभक्ति",
    "काल · वर्तमान, भूत एवं भविष्यत्",
    "वाच्य · कर्तृवाच्य, कर्मवाच्य, भाववाच्य",
    "पुरुष · उत्तम, मध्यम एवं अन्य पुरुष",
    "उपसर्ग · हिंदी एवं संस्कृत उपसर्ग",
    "प्रत्यय · कृत एवं तद्धित",
    "संधि · स्वर, व्यंजन एवं विसर्ग संधि",
    "समास · अव्ययीभाव, तत्पुरुष, कर्मधारय, द्विगु, द्वंद्व, बहुव्रीहि",
    "पर्यायवाची शब्द · समान अर्थ वाले शब्द",
    "विलोम शब्द · विपरीतार्थक शब्द",
    "अनेकार्थी शब्द · एक शब्द के अनेक अर्थ",
    "अनेक शब्दों के लिए एक शब्द · वाक्यांश का एक शब्द",
    "श्रुतिसम भिन्नार्थक शब्द · समान उच्चारण, अलग अर्थ",
    "मुहावरे · अर्थ एवं वाक्य प्रयोग",
    "लोकोक्तियाँ · अर्थ एवं प्रयोग",
    "वाक्य विचार · वाक्य की संरचना एवं भेद",
    "वाक्य परिवर्तन · सरल, संयुक्त एवं मिश्र वाक्य",
    "पद परिचय · शब्दों का व्याकरणिक परिचय",
    "अशुद्धि शोधन · शब्द एवं वाक्य शुद्धि",
    "विराम चिह्न · पूर्णविराम, अल्पविराम आदि",
    "रस · रस के प्रकार एवं उदाहरण",
    "अलंकार · शब्दालंकार एवं अर्थालंकार",
    "छंद · दोहा, चौपाई, सोरठा आदि",
    "अपठित गद्यांश · प्रश्नोत्तर एवं शीर्षक",
    "अपठित पद्यांश · भावार्थ एवं प्रश्नोत्तर",
    "निबंध लेखन · सामाजिक, वैज्ञानिक, राष्ट्रीय विषय",
    "पत्र लेखन · औपचारिक एवं अनौपचारिक पत्र",
    "आवेदन पत्र · विद्यालय एवं कार्यालय संबंधी",
    "अनुच्छेद लेखन · विषय आधारित लेखन",
    "संवाद लेखन · संवाद निर्माण",
    "कहानी लेखन · संकेत आधारित कहानी",
    "सारांश लेखन · संक्षेपण",
    "सूचना एवं विज्ञापन लेखन · रचनात्मक लेखन",
  ]),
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
            description: 'Shared study outline for Classes 8, 9 and 10',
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
                  builder: (_) => curriculum == GrammarCurriculum.hindi
                      ? HindiChapterListScreen(
                          selectedClass: selectedClass,
                          grammarOnly: true,
                        )
                      : const PracticeCollectionsScreen(
                          title: 'Sanskrit Grammar',
                          subjectFilter: 'Sanskrit Grammar',
                        ),
                ),
              ),
            ),
          const SizedBox(height: 16),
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
}
}
