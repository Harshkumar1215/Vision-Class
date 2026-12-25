import 'package:material_ui/material_ui.dart';

import '../../design_system/vision_colors.dart';
import '../../design_system/vision_components.dart';
import '../../design_system/vision_spacing.dart';
import '../../services/rewarded_hint_ad_manager.dart';
import '../../widgets/settings_ad_placements.dart';
import 'exam_ad_section.dart';

Widget _withExamReadableText(BuildContext context, Widget child) {
  final theme = Theme.of(context);
  return Theme(
    data: theme.copyWith(
      textTheme: theme.textTheme.apply(fontSizeFactor: 1.15),
      primaryTextTheme: theme.primaryTextTheme.apply(fontSizeFactor: 1.15),
    ),
    child: child,
  );
}

class _ExamReadableScreenBody extends StatelessWidget {
  const _ExamReadableScreenBody({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) =>
      _withExamReadableText(context, VisionScreenBody(children: children));
}

class ExamDashboardScreen extends StatelessWidget {
  const ExamDashboardScreen({super.key, this.isSelected = true});

  final bool isSelected;

  @override
  Widget build(BuildContext context) {
    final showAds = isSelected && (ModalRoute.of(context)?.isCurrent ?? true);
    return Scaffold(
      appBar: AppBar(title: const Text('परीक्षा')),
      body: _ExamReadableScreenBody(
        children: [
          const VisionPremiumBanner(
            title: 'अपनी परीक्षा को समझें',
            description: 'बिहार बोर्ड कक्षा 10वीं की सम्पूर्ण परीक्षा जानकारी',
            icon: Icons.assignment_outlined,
          ),
          const SizedBox(height: VisionSpacing.section),
          LayoutBuilder(
            builder: (context, constraints) {
              final compact = constraints.maxWidth < 420;
              final items = const [
                (
                  'परीक्षा परिचय',
                  'बोर्ड और मैट्रिक परीक्षा की जानकारी',
                  Icons.info_outline,
                ),
                (
                  'सभी विषय',
                  'अनिवार्य, मातृभाषा और ऐच्छिक विषय',
                  Icons.grid_view_rounded,
                ),
                (
                  'सम्पूर्ण पाठ्यक्रम',
                  'विषय एवं अध्यायवार पाठ्यक्रम',
                  Icons.menu_book_outlined,
                ),
                (
                  'परीक्षा पैटर्न',
                  'प्रश्नपत्र की संरचना',
                  Icons.article_outlined,
                ),
                (
                  'अंक विभाजन',
                  'अध्यायवार एवं विषयवार अंक',
                  Icons.pie_chart_outline,
                ),
                (
                  'MCQ पैटर्न',
                  'वस्तुनिष्ठ प्रश्नों की जानकारी',
                  Icons.quiz_outlined,
                ),
                (
                  'OMR शीट',
                  'उत्तर भरने का अभ्यास और नियम',
                  Icons.ballot_outlined,
                ),
                (
                  'उत्तीर्णता एवं श्रेणी',
                  'पास होने के नियम और कैलकुलेटर',
                  Icons.emoji_events_outlined,
                ),
                (
                  'लघु उत्तरीय प्रश्न',
                  'संक्षिप्त उत्तर का अंक और संरचना',
                  Icons.short_text,
                ),
                (
                  'दीर्घ उत्तरीय प्रश्न',
                  'विस्तृत उत्तर का अंक और संरचना',
                  Icons.menu_book_outlined,
                ),
                (
                  'मॉडल प्रश्नपत्र',
                  'प्रश्नपत्र का स्वरूप और खंड',
                  Icons.description_outlined,
                ),
                (
                  'अन्य एवं ऐच्छिक विषय',
                  'भाषा और वैकल्पिक विषयों की सूची',
                  Icons.category_outlined,
                ),
                (
                  'प्रायोगिक परीक्षा',
                  'प्रैक्टिकल और प्रोजेक्ट की जानकारी',
                  Icons.science_outlined,
                ),
                (
                  'परीक्षा के नियम',
                  'क्या करें और क्या नहीं',
                  Icons.rule_outlined,
                ),
                (
                  'परीक्षा की तैयारी',
                  'तैयारी की checklist',
                  Icons.checklist_rtl,
                ),
                (
                  'सामान्य प्रश्न',
                  'विद्यार्थियों के प्रश्न और उत्तर',
                  Icons.help_outline,
                ),
              ];
              final adUnitIds = AdMobConfiguration.activeExamBannerAdUnitIds;

              Widget buildCard(int index) {
                final item = items[index];
                final card = compact
                    ? VisionCard(
                        onTap: () =>
                            Navigator.pushNamed(context, '/exam/${item.$1}'),
                        child: ListTile(
                          leading: Icon(
                            item.$3,
                            color: Theme.of(context).colorScheme.primary,
                          ),
                          title: Text(
                            item.$1,
                            style: const TextStyle(fontWeight: FontWeight.w700),
                          ),
                          subtitle: Text(item.$2),
                          trailing: const Icon(Icons.chevron_right),
                        ),
                      )
                    : VisionCard(
                        onTap: () =>
                            Navigator.pushNamed(context, '/exam/${item.$1}'),
                        child: Row(
                          children: [
                            Container(
                              width: 44,
                              height: 44,
                              decoration: BoxDecoration(
                                color:
                                    Theme.of(context).brightness ==
                                        Brightness.dark
                                    ? VisionColors.darkSelectedOption
                                    : VisionColors.softBlue,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Icon(
                                item.$3,
                                color: Theme.of(context).colorScheme.primary,
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    item.$1,
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w800,
                                      fontSize: 16,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    item.$2,
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    style: Theme.of(context)
                                        .textTheme
                                        .bodySmall,
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      );
                return compact
                    ? Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: card,
                      )
                    : card;
              }

              Widget buildBanner(int index) => InlineBannerAd(
                key: ValueKey('exam-banner-$index'),
                adUnitId: adUnitIds[index],
                margin: const EdgeInsets.symmetric(
                  vertical: VisionSpacing.section,
                ),
              );

              if (compact) {
                final children = <Widget>[];
                for (var index = 0; index < items.length; index++) {
                  children.add(buildCard(index));
                  if (showAds &&
                      (index + 1) % 3 == 0 &&
                      index + 1 < items.length) {
                    children.add(buildBanner((index + 1) ~/ 3 - 1));
                  }
                }
                return Column(children: children);
              }

              final children = <Widget>[];
              for (var start = 0; start < items.length; start += 3) {
                final groupStart = start;
                final end = start + 3 < items.length ? start + 3 : items.length;
                children.add(
                  GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: end - start,
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          mainAxisSpacing: 10,
                          crossAxisSpacing: 10,
                          mainAxisExtent: 130,
                        ),
                    itemBuilder: (context, index) =>
                        buildCard(groupStart + index),
                  ),
                );
                if (showAds && end < items.length) {
                  children.add(buildBanner(end ~/ 3 - 1));
                }
              }
              return Column(children: children);
            },
          ),
          if (showAds)
            InlineNativeAd(
              key: const ValueKey('exam-dashboard-native'),
              adUnitId: AdMobConfiguration.activeExamSectionNativeAdUnitId,
              margin: const EdgeInsets.only(top: VisionSpacing.section),
            ),
        ],
      ),
    );
  }
}

class ExamInfoScreen extends StatelessWidget {
  const ExamInfoScreen({super.key, required this.title, required this.items});

  final String title;
  final List<(String, String)> items;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(title)),
    body: _ExamReadableScreenBody(
      children: [
        ExamAdSection(
          sectionId: 'info-$title',
          children: [
            for (final item in items)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: VisionCard(
                  child: ListTile(
                    title: Text(item.$1),
                    subtitle: Text(item.$2),
                  ),
                ),
              ),
          ],
        ),
      ],
    ),
  );
}

class ExamSubjectsScreen extends StatelessWidget {
  const ExamSubjectsScreen({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('सभी विषय')),
    body: _ExamReadableScreenBody(
      children: [
        const VisionSectionTitle('अनिवार्य विषय'),
        const SizedBox(height: VisionSpacing.item),
        ExamAdSection(
          sectionId: 'subjects-compulsory',
          children: [
            for (final subject in const [
              ('110', 'गणित', '100'),
              ('112', 'विज्ञान', '100'),
              ('113', 'अंग्रेजी', '100'),
              ('101', 'हिन्दी', '100'),
              ('105', 'संस्कृत', '100'),
            ])
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: VisionCard(
                  child: ListTile(
                    leading: CircleAvatar(
                      backgroundColor:
                          Theme.of(context).brightness == Brightness.dark
                          ? VisionColors.darkSelectedOption
                          : VisionColors.softBlue,
                      foregroundColor: Theme.of(context).colorScheme.primary,
                      child: Text(subject.$1),
                    ),
                    title: Text(subject.$2),
                    trailing: Text('${subject.$3} अंक'),
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: VisionSpacing.section),
        const VisionSectionTitle('मातृभाषा'),
        const SizedBox(height: VisionSpacing.item),
        const ExamAdSection(
          sectionId: 'subjects-mother-tongue',
          children: [VisionCard(child: Text('हिन्दी • बांग्ला • मैथिली'))],
        ),
        const SizedBox(height: VisionSpacing.section),
        const VisionSectionTitle('द्वितीय भारतीय भाषा'),
        const SizedBox(height: VisionSpacing.item),
        const ExamAdSection(
          sectionId: 'subjects-second-language',
          children: [
            VisionCard(
              child: Text(
                'संस्कृत • राष्ट्रभाषा हिन्दी • अरबी • फारसी • भोजपुरी',
              ),
            ),
          ],
        ),
        const SizedBox(height: VisionSpacing.section),
        const VisionSectionTitle('ऐच्छिक विषय'),
        const SizedBox(height: VisionSpacing.item),
        const ExamAdSection(
          sectionId: 'subjects-elective',
          children: [
            VisionCard(
              child: Text(
                'उच्च गणित • वाणिज्य • अर्थशास्त्र • ललित कला • गृह विज्ञान • नृत्य • संगीत',
              ),
            ),
          ],
        ),
      ],
    ),
  );
}

class ExamPatternScreen extends StatelessWidget {
  const ExamPatternScreen({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('विषयवार परीक्षा पैटर्न')),
    body: _ExamReadableScreenBody(
      children: [
        const VisionPremiumBanner(
          title: 'प्रश्नपत्र की संरचना',
          description: 'उपलब्ध मॉडल पैटर्न पर आधारित सामान्य जानकारी',
          icon: Icons.article_outlined,
        ),
        const SizedBox(height: VisionSpacing.section),
        ExamAdSection(
          sectionId: 'exam-pattern',
          children: [
            for (final row in const [
              ('गणित', 'लिखित 100', 'MCQ 100 / हल 50'),
              ('विज्ञान', 'लिखित 80 + प्रायोगिक 20', 'MCQ 80 / हल 40'),
              ('हिन्दी', 'लिखित 100', 'MCQ 100 / हल 50'),
              ('अंग्रेजी', 'लिखित 100', 'MCQ 100 / हल 50'),
              ('संस्कृत', 'लिखित 100', 'MCQ 100 / हल 50'),
            ])
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: VisionCard(
                  child: LayoutBuilder(
                    builder: (context, constraints) {
                      final compact = constraints.maxWidth < 330;
                      final title = Text(
                        row.$1,
                        style: const TextStyle(
                          fontWeight: FontWeight.w800,
                          fontSize: 18,
                        ),
                      );
                      final details = Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(row.$2),
                          const SizedBox(height: 4),
                          Text(
                            row.$3,
                            style: const TextStyle(
                              color: Theme.of(context).colorScheme.primary,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      );
                      if (compact) {
                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [title, const SizedBox(height: 8), details],
                        );
                      }
                      return Row(
                        children: [
                          Expanded(flex: 2, child: title),
                          const SizedBox(width: 8),
                          Expanded(flex: 3, child: details),
                        ],
                      );
                    },
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: 8),
        const Text(
          'यह मॉडल प्रश्नपत्रों पर आधारित प्रस्तावित संरचना है। आधिकारिक नियमों की पुष्टि के बाद अद्यतन करें।',
          style: Theme.of(context).textTheme.bodyMedium,
        ),
      ],
    ),
  );
}

class McqPatternScreen extends StatelessWidget {
  const McqPatternScreen({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('MCQ पैटर्न')),
    body: _ExamReadableScreenBody(
      children: [
        const VisionPremiumBanner(
          title: 'वस्तुनिष्ठ प्रश्न',
          description: 'प्रत्येक प्रश्न के चार विकल्प और एक सही उत्तर',
          icon: Icons.quiz_outlined,
        ),
        const SizedBox(height: VisionSpacing.section),
        const VisionSectionTitle('MCQ की सामान्य जानकारी'),
        const SizedBox(height: VisionSpacing.item),
        const ExamAdSection(
          sectionId: 'mcq-pattern',
          children: [
            VisionCard(
              child: ListTile(
                title: Text('100 अंक का प्रश्नपत्र'),
                subtitle: Text('100 MCQ • 50 प्रश्न हल करें • 50 अंक'),
              ),
            ),
            VisionCard(
              child: ListTile(
                title: Text('80 अंक का प्रश्नपत्र'),
                subtitle: Text('80 MCQ • 40 प्रश्न हल करें • 40 अंक'),
              ),
            ),
            VisionCard(
              child: ListTile(
                title: Text('उदाहरण'),
                subtitle: Text(
                  '12 और 18 का महत्तम समापवर्तक (HCF) क्या है?\nA. 2  B. 3  C. 6  D. 9',
                ),
              ),
            ),
          ],
        ),
      ],
    ),
  );
}

class OmrPracticeScreen extends StatefulWidget {
  const OmrPracticeScreen({super.key});

  @override
  State<OmrPracticeScreen> createState() => _OmrPracticeScreenState();
}

class _OmrPracticeScreenState extends State<OmrPracticeScreen> {
  final Map<int, int> _answers = {};

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('OMR शीट अभ्यास')),
    body: _ExamReadableScreenBody(
      children: [
        VisionPremiumBanner(
          title: 'गोले भरने का अभ्यास',
          description: 'भरे गए उत्तर: ${_answers.length}/10',
          icon: Icons.ballot_outlined,
        ),
        const SizedBox(height: VisionSpacing.section),
        ExamAdSection(
          sectionId: 'omr-practice',
          footer: const [
            SizedBox(height: VisionSpacing.item),
            Text(
              'काला या नीला बॉल पेन उपयोग करें। सही गोला भरें और किसी गोले में व्हाइटनर न लगाएँ।',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          ],
          children: [
            for (var question = 1; question <= 10; question++)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: VisionCard(
                  child: Row(
                    children: [
                      SizedBox(
                        width: 28,
                        child: Text(
                          question.toString().padLeft(2, '0'),
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                      ),
                      for (var option = 0; option < 4; option++)
                        Expanded(
                          child: IconButton(
                            tooltip: ['क', 'ख', 'ग', 'घ'][option],
                            onPressed: () =>
                                setState(() => _answers[question] = option),
                            icon: Icon(
                              _answers[question] == option
                                  ? Icons.circle
                                  : Icons.circle_outlined,
                              color: _answers[question] == option
                                  ? Theme.of(context).colorScheme.primary
                                  : Theme.of(context)
                                        .colorScheme
                                        .onSurfaceVariant,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            OutlinedButton(
              onPressed: () => setState(_answers.clear),
              child: const Text('Reset'),
            ),
          ],
        ),
      ],
    ),
  );
}

class PracticalExamScreen extends StatelessWidget {
  const PracticalExamScreen({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('प्रायोगिक एवं आंतरिक परीक्षा')),
    body: _ExamReadableScreenBody(
      children: const [
        ExamAdSection(
          sectionId: 'practical-exam',
          children: [
            VisionCard(
              child: ListTile(
                title: Text('विज्ञान'),
                subtitle: Text('लिखित 80 अंक • प्रायोगिक/आंतरिक 20 अंक'),
              ),
            ),
            VisionCard(
              child: ListTile(
                title: Text('विज्ञान में'),
                subtitle: Text(
                  'प्रयोग, प्रायोगिक पुस्तिका, मौखिक प्रश्न और गतिविधियाँ',
                ),
              ),
            ),
          ],
        ),
      ],
    ),
  );
}

class ExamSyllabusScreen extends StatelessWidget {
  const ExamSyllabusScreen({super.key});

  static const subjects = [
    ('गणित', '110', '15 अध्याय', '100 अंक', Icons.calculate_rounded),
    ('विज्ञान', '112', '16 अध्याय', '80 + 20 अंक', Icons.science_rounded),
    (
      'हिन्दी',
      '101',
      'गद्य, पद्य, वर्णिका, व्याकरण',
      '100 अंक',
      Icons.translate_rounded,
    ),
    (
      'अंग्रेजी',
      '113',
      'Prose, Poetry, Supplementary, Grammar',
      '100 अंक',
      Icons.abc_rounded,
    ),
    (
      'संस्कृत',
      '105',
      'पीयूषम् और संस्कृत व्याकरण',
      '100 अंक',
      Icons.menu_book_rounded,
    ),
  ];

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('सम्पूर्ण पाठ्यक्रम')),
    body: _ExamReadableScreenBody(
      children: [
        const VisionPremiumBanner(
          title: 'विषय एवं अध्यायवार पाठ्यक्रम',
          description:
              'कक्षा 10वीं के मुख्य विषयों की विषय-वस्तु और अध्याय सूचियाँ',
          icon: Icons.menu_book_outlined,
        ),
        const SizedBox(height: VisionSpacing.section),
        ExamAdSection(
          sectionId: 'syllabus-subjects',
          children: [
            for (final subject in subjects)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: VisionCard(
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => SubjectExamDetailScreen(
                        name: subject.$1,
                        code: subject.$2,
                        summary: subject.$3,
                      ),
                    ),
                  ),
                  child: ListTile(
                    leading: Icon(
                      subject.$5,
                      color: Theme.of(context).colorScheme.primary,
                    ),
                    title: Text('${subject.$1} — विषय कोड ${subject.$2}'),
                    subtitle: Text('${subject.$3}\n${subject.$4}'),
                    isThreeLine: true,
                    trailing: const Icon(Icons.chevron_right),
                  ),
                ),
              ),
          ],
        ),
      ],
    ),
  );
}

class SubjectExamDetailScreen extends StatelessWidget {
  const SubjectExamDetailScreen({
    super.key,
    required this.name,
    required this.code,
    required this.summary,
  });

  final String name;
  final String code;
  final String summary;

  List<(String, String)> get sections => switch (name) {
    'गणित' => const [
      (
        '01-15',
        'वास्तविक संख्याएँ • बहुपद • रैखिक समीकरण • द्विघात समीकरण • समांतर श्रेढ़ियाँ • त्रिभुज • निर्देशांक ज्यामिति • त्रिकोणमिति • ऊँचाई एवं दूरी • वृत्त • रचनाएँ • वृत्तों का क्षेत्रफल • पृष्ठीय क्षेत्रफल और आयतन • सांख्यिकी • प्रायिकता',
      ),
      (
        'परीक्षा सूचना',
        '100 अंक • 195 मिनट • वस्तुनिष्ठ 50 अंक • विषयनिष्ठ 50 अंक',
      ),
      (
        'अध्याय अभ्यास',
        'कुल 100 प्रस्तावित अभ्यास MCQ; अध्याय वितरण 6, 6, 8, 8, 7, 8, 6, 8, 5, 6, 3, 6, 8, 9, 6',
      ),
      (
        'परीक्षा प्रकार',
        'MCQ 100 दिए, 50 हल; लघु उत्तरीय 30 दिए, 15 हल; दीर्घ उत्तरीय 8 दिए, 4 हल',
      ),
    ],
    'विज्ञान' => const [
      (
        'रसायन विज्ञान',
        'रासायनिक अभिक्रियाएँ • अम्ल, क्षारक एवं लवण • धातु एवं अधातु • कार्बन • आवर्त वर्गीकरण',
      ),
      (
        'जीव विज्ञान',
        'जैव प्रक्रम • नियंत्रण एवं समन्वय • जीव जनन • आनुवंशिकता एवं जैव विकास • हमारा पर्यावरण • प्राकृतिक संसाधनों का प्रबंधन',
      ),
      (
        'भौतिक विज्ञान',
        'प्रकाश • मानव नेत्र • विद्युत • चुंबकीय प्रभाव • ऊर्जा के स्रोत',
      ),
      (
        'परीक्षा सूचना',
        'लिखित 80 अंक • प्रायोगिक/आंतरिक 20 अंक • वस्तुनिष्ठ 40, लघु 24, दीर्घ 16',
      ),
      ('भागवार अंक', 'भौतिक विज्ञान 14 • रसायन विज्ञान 13 • जीव विज्ञान 13'),
    ],
    'हिन्दी' => const [
      (
        'गद्य खंड',
        'श्रम विभाजन और जाति प्रथा • विष के दाँत • भारत से हम क्या सीखें • नागरी लिपि • बहादुर • परंपरा का मूल्यांकन • मछली • नौबतखाना • शिक्षा और संस्कृति',
      ),
      (
        'पद्य खंड',
        'राम नाम • प्रेम-अयनि • सनेह का मार्ग • स्वदेशी • भारतमाता • जनतंत्र • हिरोशिमा • वृक्ष की हत्या • नींद • अक्षर ज्ञान • लौटकर आऊँगा • मेरे बिना तुम प्रभु',
      ),
      (
        'वर्णिका',
        'दही वाली मंगम्मा • ढहते विश्वास • माँ • नगर • धरती कब तक घूमेगी',
      ),
      (
        'व्याकरण और लेखन',
        'संधि • समास • लिंग • वचन • कारक • वाक्य शुद्धि • मुहावरा • पत्र • आवेदन • निबंध • अपठित गद्यांश',
      ),
      ('MCQ वितरण', 'गद्य 30 • पद्य 25 • वर्णिका 15 • व्याकरण 30'),
    ],
    'अंग्रेजी' => const [
      (
        'Prose',
        'The Pace for Living • Me and the Ecology Bit • Gillu • Indian Films • Acceptance Speech • Once Upon a Time • Unity • Little Girls',
      ),
      (
        'Poetry',
        'God Made the Country • Ode on Solitude • Polythene Bag • Crescent • Empty Heart • Koel • Sleeping Porter',
      ),
      (
        'Supplementary',
        'January Night • Allergy • The Bet • Quality • The Last Leaf',
      ),
      (
        'Grammar & Writing',
        'Tenses • Voice • Narration • Articles • Prepositions • Modals • Agreement • Vocabulary • Unseen Passage • Letter • Essay • Translation',
      ),
      (
        'MCQ वितरण',
        'Prose 30 • Poetry 20 • Supplementary 15 • Grammar/Vocabulary 35',
      ),
    ],
    'संस्कृत' => const [
      ('पीयूषम्', 'मङ्गलम् से विश्वशान्तिः तथा शास्त्रकाराः तक 14 पाठ'),
      (
        'व्याकरण',
        'स्वर/व्यंजन/विसर्ग संधि • समास • शब्द रूप • धातु रूप • कारक • उपसर्ग • प्रत्यय • अव्यय • लकार • अनुवाद • पत्र • अपठित',
      ),
      ('MCQ वितरण', 'पाठ्यपुस्तक 50 • व्याकरण 40 • शब्दार्थ एवं भाषा ज्ञान 10'),
    ],
    _ => const [
      ('सूचना', 'इस विषय का विवरण मूल पाठ्यपुस्तक सत्यापन के बाद अपडेट करें'),
    ],
  };

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text('$name – कक्षा 10वीं')),
    body: _ExamReadableScreenBody(
      children: [
        VisionPremiumBanner(
          title: '$name – विषय कोड $code',
          description: summary,
          icon: Icons.school_outlined,
        ),
        const SizedBox(height: VisionSpacing.section),
        ExamAdSection(
          sectionId: 'syllabus-detail-$code',
          children: [
            for (final section in sections)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: VisionCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        section.$1,
                        style: Theme.of(context).textTheme.titleMedium
                            ?.copyWith(fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 6),
                      Text(section.$2),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ],
    ),
  );
}

class AnswerPatternScreen extends StatelessWidget {
  const AnswerPatternScreen({super.key, required this.shortAnswer});
  final bool shortAnswer;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: Text(shortAnswer ? 'लघु उत्तरीय प्रश्न' : 'दीर्घ उत्तरीय प्रश्न'),
    ),
    body: _ExamReadableScreenBody(
      children: [
        VisionPremiumBanner(
          title: shortAnswer
              ? 'लघु उत्तरीय प्रश्न संरचना'
              : 'दीर्घ उत्तरीय प्रश्न संरचना',
          description: shortAnswer
              ? 'संक्षिप्त और तथ्यपरक उत्तर • सामान्यतः 2 अंक'
              : 'तर्कयुक्त, विस्तृत और क्रमबद्ध उत्तर • सामान्यतः 5 अंक',
          icon: shortAnswer ? Icons.subject : Icons.menu_book,
        ),
        const SizedBox(height: VisionSpacing.section),
        ExamAdSection(
          sectionId: shortAnswer
              ? 'short-answer-pattern'
              : 'long-answer-pattern',
          children: [
            for (final row
                in shortAnswer
                    ? const [
                        ('गणित', '30 दिए / 15 हल / 2 अंक'),
                        ('विज्ञान', '24 दिए / 12 हल / 2 अंक'),
                      ]
                    : const [
                        ('गणित', '8 दिए / 4 हल / 5 अंक'),
                        ('विज्ञान', '6 दिए / 3 हल / 16 कुल अंक'),
                      ])
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: VisionCard(
                  child: ListTile(title: Text(row.$1), trailing: Text(row.$2)),
                ),
              ),
          ],
        ),
      ],
    ),
  );
}

class PercentageCalculatorScreen extends StatefulWidget {
  const PercentageCalculatorScreen({super.key});

  @override
  State<PercentageCalculatorScreen> createState() =>
      _PercentageCalculatorScreenState();
}

class _PercentageCalculatorScreenState
    extends State<PercentageCalculatorScreen> {
  final _controllers = List.generate(5, (_) => TextEditingController());

  @override
  void dispose() {
    for (final controller in _controllers) controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final labels = const ['गणित', 'विज्ञान', 'मातृभाषा', 'द्वितीय भारतीय भाषा'];
    final marks = _controllers.map((c) => int.tryParse(c.text) ?? 0).toList();
    final total = marks.fold<int>(0, (sum, value) => sum + value.clamp(0, 100));
    final percentage = total / 5;
    final grade = percentage >= 60
        ? 'प्रथम श्रेणी'
        : percentage >= 45
        ? 'द्वितीय श्रेणी'
        : percentage >= 30
        ? 'तृतीय श्रेणी'
        : 'अनुत्तीर्ण';

    return Scaffold(
      appBar: AppBar(title: const Text('उत्तीर्णता एवं प्रतिशत')),
      body: _ExamReadableScreenBody(
        children: [
          const VisionPremiumBanner(
            title: 'अभ्यास प्रतिशत कैलकुलेटर',
            description:
                'यह पाँच विषयों का अनुमानित कैलकुलेटर है, आधिकारिक परिणाम नहीं',
            icon: Icons.calculate_outlined,
          ),
          const SizedBox(height: VisionSpacing.section),
          ExamAdSection(
            sectionId: 'percentage-calculator',
            children: [
              for (var i = 0; i < labels.length; i++)
                Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: TextField(
                    controller: _controllers[i],
                    keyboardType: TextInputType.number,
                    decoration: InputDecoration(
                      labelText: labels[i],
                      suffixText: '/100',
                    ),
                    onChanged: (_) => setState(() {}),
                  ),
                ),
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: VisionCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '$total / 500',
                        style: Theme.of(context).textTheme.headlineSmall
                            ?.copyWith(fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 6),
                      Text('प्रतिशत: ${percentage.toStringAsFixed(2)}%'),
                      Text('अनुमानित श्रेणी: $grade'),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class ExamPreparationScreen extends StatefulWidget {
  const ExamPreparationScreen({super.key});

  @override
  State<ExamPreparationScreen> createState() => _ExamPreparationScreenState();
}

class _ExamPreparationScreenState extends State<ExamPreparationScreen> {
  final _checked = <int>{};

  static const items = [
    'सभी विषयों का पाठ्यक्रम समझें',
    'प्रत्येक अध्याय की पाठ्यपुस्तक पढ़ें',
    'अध्यायवार MCQ अभ्यास करें',
    'महत्त्वपूर्ण सूत्र और नियम याद करें',
    'लघु उत्तरीय प्रश्नों का अभ्यास करें',
    'दीर्घ उत्तरीय उत्तर लिखकर अभ्यास करें',
    'गलत प्रश्नों का पुनः अभ्यास करें',
    'पूर्ण पाठ्यक्रम Mock Test दें',
    'OMR शीट भरने का अभ्यास करें',
    'मॉडल प्रश्नपत्र हल करें',
    'प्रायोगिक पुस्तिका पूरी करें',
    'प्रवेश पत्र और परीक्षा केंद्र जांचें',
  ];

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('परीक्षा की तैयारी')),
    body: _ExamReadableScreenBody(
      children: [
        VisionPremiumBanner(
          title: 'तैयारी Checklist',
          description: 'पूरी तैयारी हुई: ${_checked.length}/${items.length}',
          icon: Icons.checklist_rtl,
        ),
        const SizedBox(height: VisionSpacing.section),
        ExamAdSection(
          sectionId: 'preparation-checklist',
          children: [
            for (var i = 0; i < items.length; i++)
              CheckboxListTile(
                value: _checked.contains(i),
                controlAffinity: ListTileControlAffinity.leading,
                title: Text(items[i]),
                onChanged: (value) => setState(() {
                  if (value == true) {
                    _checked.add(i);
                  } else {
                    _checked.remove(i);
                  }
                }),
              ),
          ],
        ),
      ],
    ),
  );
}

class ModelPaperScreen extends StatelessWidget {
  const ModelPaperScreen({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('मॉडल प्रश्नपत्र')),
    body: _ExamReadableScreenBody(
      children: [
        const VisionPremiumBanner(
          title: 'प्रश्नपत्र का प्रारूप',
          description: 'वस्तुनिष्ठ, लघु उत्तरीय और दीर्घ उत्तरीय खंडों का मॉडल',
          icon: Icons.description_outlined,
        ),
        const SizedBox(height: VisionSpacing.section),
        const VisionSectionTitle('आदर्श प्रश्नपत्र संरचना'),
        const SizedBox(height: VisionSpacing.item),
        ExamAdSection(
          sectionId: 'model-paper',
          footer: const [
            SizedBox(height: 8),
            Text(
              'मॉडल प्रश्नपत्र केवल अभ्यास का स्वरूप दिखाता है। वास्तविक प्रश्न और अंक आधिकारिक प्रश्नपत्र से सत्यापित किए जाने चाहिए।',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          ],
          children: [
            for (final section in const [
              (
                'खंड-क: वस्तुनिष्ठ',
                '100 प्रश्न दिए जाएँगे • 50 हल करें • 1 अंक प्रति प्रश्न',
              ),
              (
                'खंड-ख: लघु उत्तरीय',
                'विषय के निर्देश के अनुसार संक्षिप्त उत्तर • 2 अंक',
              ),
              (
                'खंड-ग: दीर्घ उत्तरीय',
                'विस्तृत उत्तर और हल सहित उत्तर • 5 अंक',
              ),
              ('OMR निर्देश', 'प्रश्न संख्या के सामने सही विकल्प का गोला भरें'),
              (
                'उत्तर पुस्तिका',
                'लघु और दीर्घ उत्तर अलग-अलग निर्धारित स्थान में लिखें',
              ),
            ])
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: VisionCard(
                  child: ListTile(
                    title: Text(section.$1),
                    subtitle: Text(section.$2),
                  ),
                ),
              ),
          ],
        ),
      ],
    ),
  );
}

class OtherExamSubjectsScreen extends StatelessWidget {
  const OtherExamSubjectsScreen({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('अन्य एवं ऐच्छिक विषय')),
    body: _ExamReadableScreenBody(
      children: [
        const VisionPremiumBanner(
          title: 'भाषा और वैकल्पिक विषय',
          description: 'पंजीकरण के अनुसार भाषा एवं ऐच्छिक विषय उपलब्ध होते हैं',
          icon: Icons.category_outlined,
        ),
        const SizedBox(height: VisionSpacing.section),
        const VisionSectionTitle('अन्य भाषा'),
        const SizedBox(height: VisionSpacing.item),
        ExamAdSection(
          sectionId: 'other-languages',
          children: [
            for (final subject in const [
              'बांग्ला',
              'मैथिली',
              'भोजपुरी',
              'अरबी',
              'फारसी',
            ])
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: VisionCard(
                  child: ListTile(
                    title: Text(subject),
                    subtitle: const Text(
                      'पाठ्यक्रम और परीक्षा पैटर्न मूल पुस्तक सत्यापन बाद प्रकाशित करें',
                    ),
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: VisionSpacing.section),
        const VisionSectionTitle('ऐच्छिक विषय'),
        const SizedBox(height: VisionSpacing.item),
        ExamAdSection(
          sectionId: 'optional-subjects',
          footer: const [
            SizedBox(height: 8),
            Text(
              'भाषा और ऐच्छिक विषय विद्यार्थी के पंजीकरण के अनुसार निर्धारित होते हैं। अनुमानित अध्यायों को आधिकारिक पाठ्यक्रम बताकर प्रकाशित न करें।',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          ],
          children: [
            for (final subject in const [
              ('114', 'उच्च गणित'),
              ('115', 'वाणिज्य'),
              ('116', 'अर्थशास्त्र'),
              ('117', 'ललित कला'),
              ('118', 'गृह विज्ञान'),
              ('119', 'नृत्य'),
              ('120', 'संगीत'),
              ('121', 'फारसी'),
              ('122', 'संस्कृत'),
              ('123', 'अरबी'),
              ('124', 'मैथिली'),
            ])
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: VisionCard(
                  child: ListTile(
                    leading: Text(
                      subject.$1,
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    title: Text(subject.$2),
                  ),
                ),
              ),
          ],
        ),
      ],
    ),
  );
}
