import 'package:material_ui/material_ui.dart';

import '../../design_system/vision_colors.dart';
import '../../design_system/vision_components.dart';
import '../../design_system/vision_spacing.dart';

class ExamDashboardScreen extends StatelessWidget {
  const ExamDashboardScreen({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('परीक्षा')),
    body: VisionScreenBody(
      children: [
        const VisionPremiumBanner(
          title: 'अपनी परीक्षा को समझें',
          description: 'बिहार बोर्ड कक्षा 10वीं की सम्पूर्ण परीक्षा जानकारी',
          icon: Icons.assignment_outlined,
        ),
        const SizedBox(height: VisionSpacing.section),
        for (final item in const [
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
          ('परीक्षा पैटर्न', 'प्रश्नपत्र की संरचना', Icons.article_outlined),
          ('अंक विभाजन', 'अध्यायवार एवं विषयवार अंक', Icons.pie_chart_outline),
          ('MCQ पैटर्न', 'वस्तुनिष्ठ प्रश्नों की जानकारी', Icons.quiz_outlined),
          ('OMR शीट', 'उत्तर भरने का अभ्यास और नियम', Icons.ballot_outlined),
          (
            'उत्तीर्णता एवं श्रेणी',
            'पास होने के नियम और कैलकुलेटर',
            Icons.emoji_events_outlined,
          ),
          (
            'प्रायोगिक परीक्षा',
            'प्रैक्टिकल और प्रोजेक्ट की जानकारी',
            Icons.science_outlined,
          ),
          ('परीक्षा के नियम', 'क्या करें और क्या नहीं', Icons.rule_outlined),
          ('परीक्षा की तैयारी', 'तैयारी की checklist', Icons.checklist_rtl),
          (
            'सामान्य प्रश्न',
            'विद्यार्थियों के प्रश्न और उत्तर',
            Icons.help_outline,
          ),
        ])
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: VisionCard(
              onTap: () => Navigator.pushNamed(context, '/exam/${item.$1}'),
              child: ListTile(
                leading: Icon(item.$3, color: VisionColors.royalBlue),
                title: Text(item.$1),
                subtitle: Text(item.$2),
                trailing: const Icon(Icons.chevron_right),
              ),
            ),
          ),
      ],
    ),
  );
}

class ExamInfoScreen extends StatelessWidget {
  const ExamInfoScreen({super.key, required this.title, required this.items});

  final String title;
  final List<(String, String)> items;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(title)),
    body: VisionScreenBody(
      children: [
        for (final item in items)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: VisionCard(
              child: ListTile(title: Text(item.$1), subtitle: Text(item.$2)),
            ),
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
    body: VisionScreenBody(
      children: [
        const VisionSectionTitle('अनिवार्य विषय'),
        const SizedBox(height: VisionSpacing.item),
        for (final subject in const [
          ('110', 'गणित', '100'),
          ('111', 'सामाजिक विज्ञान', '100'),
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
                  backgroundColor: VisionColors.lightBlue,
                  foregroundColor: VisionColors.royalBlue,
                  child: Text(subject.$1),
                ),
                title: Text(subject.$2),
                trailing: Text('${subject.$3} अंक'),
              ),
            ),
          ),
        const SizedBox(height: VisionSpacing.section),
        const VisionSectionTitle('मातृभाषा'),
        const SizedBox(height: VisionSpacing.item),
        const VisionCard(child: Text('हिन्दी • बांग्ला • उर्दू • मैथिली')),
        const SizedBox(height: VisionSpacing.section),
        const VisionSectionTitle('द्वितीय भारतीय भाषा'),
        const SizedBox(height: VisionSpacing.item),
        const VisionCard(
          child: Text('संस्कृत • राष्ट्रभाषा हिन्दी • अरबी • फारसी • भोजपुरी'),
        ),
        const SizedBox(height: VisionSpacing.section),
        const VisionSectionTitle('ऐच्छिक विषय'),
        const SizedBox(height: VisionSpacing.item),
        const VisionCard(
          child: Text(
            'उच्च गणित • वाणिज्य • अर्थशास्त्र • ललित कला • गृह विज्ञान • नृत्य • संगीत',
          ),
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
    body: VisionScreenBody(
      children: [
        const VisionPremiumBanner(
          title: 'प्रश्नपत्र की संरचना',
          description: 'उपलब्ध मॉडल पैटर्न पर आधारित सामान्य जानकारी',
          icon: Icons.article_outlined,
        ),
        const SizedBox(height: VisionSpacing.section),
        for (final row in const [
          ('गणित', 'लिखित 100', 'MCQ 100 / हल 50'),
          ('विज्ञान', 'लिखित 80 + प्रायोगिक 20', 'MCQ 80 / हल 40'),
          ('सामाजिक विज्ञान', 'लिखित 80 + प्रायोगिक 20', 'MCQ 80 / हल 40'),
          ('हिन्दी', 'लिखित 100', 'MCQ 100 / हल 50'),
          ('अंग्रेजी', 'लिखित 100', 'MCQ 100 / हल 50'),
          ('संस्कृत', 'लिखित 100', 'MCQ 100 / हल 50'),
        ])
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: VisionCard(
              child: ListTile(
                title: Text(row.$1),
                subtitle: Text(row.$2),
                trailing: Text(
                  row.$3,
                  textAlign: TextAlign.right,
                  style: const TextStyle(
                    color: VisionColors.royalBlue,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
          ),
        const SizedBox(height: 8),
        const Text(
          'यह मॉडल प्रश्नपत्रों पर आधारित प्रस्तावित संरचना है। आधिकारिक नियमों की पुष्टि के बाद अद्यतन करें।',
          style: TextStyle(color: VisionColors.secondaryText),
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
    body: VisionScreenBody(
      children: const [
        VisionPremiumBanner(
          title: 'वस्तुनिष्ठ प्रश्न',
          description: 'प्रत्येक प्रश्न के चार विकल्प और एक सही उत्तर',
          icon: Icons.quiz_outlined,
        ),
        SizedBox(height: VisionSpacing.section),
        VisionSectionTitle('MCQ की सामान्य जानकारी'),
        SizedBox(height: VisionSpacing.item),
        VisionCard(
          child: ListTile(
            title: Text('100 अंक का प्रश्नपत्र'),
            subtitle: Text('100 MCQ • 50 प्रश्न हल करें • 50 अंक'),
          ),
        ),
        SizedBox(height: 10),
        VisionCard(
          child: ListTile(
            title: Text('80 अंक का प्रश्नपत्र'),
            subtitle: Text('80 MCQ • 40 प्रश्न हल करें • 40 अंक'),
          ),
        ),
        SizedBox(height: 10),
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
    body: VisionScreenBody(
      children: [
        VisionPremiumBanner(
          title: 'गोले भरने का अभ्यास',
          description: 'भरे गए उत्तर: ${_answers.length}/10',
          icon: Icons.ballot_outlined,
        ),
        const SizedBox(height: VisionSpacing.section),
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
                              ? VisionColors.royalBlue
                              : VisionColors.secondaryText,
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
        const SizedBox(height: VisionSpacing.item),
        const Text(
          'काला या नीला बॉल पेन उपयोग करें। सही गोला भरें और किसी गोले में व्हाइटनर न लगाएँ।',
          style: TextStyle(color: VisionColors.secondaryText),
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
    body: VisionScreenBody(
      children: const [
        VisionCard(
          child: ListTile(
            title: Text('विज्ञान'),
            subtitle: Text('लिखित 80 अंक • प्रायोगिक/आंतरिक 20 अंक'),
          ),
        ),
        SizedBox(height: 10),
        VisionCard(
          child: ListTile(
            title: Text('सामाजिक विज्ञान'),
            subtitle: Text('लिखित 80 अंक • प्रायोगिक/आंतरिक 20 अंक'),
          ),
        ),
        SizedBox(height: 10),
        VisionCard(
          child: ListTile(
            title: Text('विज्ञान में'),
            subtitle: Text(
              'प्रयोग, प्रायोगिक पुस्तिका, मौखिक प्रश्न और गतिविधियाँ',
            ),
          ),
        ),
        SizedBox(height: 10),
        VisionCard(
          child: ListTile(
            title: Text('सामाजिक विज्ञान में'),
            subtitle: Text(
              'प्रोजेक्ट, मानचित्र कार्य और विद्यालय की निर्धारित गतिविधियाँ',
            ),
          ),
        ),
      ],
    ),
  );
}
