import 'package:material_ui/material_ui.dart';

import 'design_system/theme_controller.dart';
import 'design_system/vision_theme.dart';
import 'layout/blueprint_screen.dart';
import 'layout/screen_catalog.dart';
import 'screens/edit_profile_screen.dart';
import 'screens/profile_screen.dart';
import 'screens/settings_screen.dart';
import 'screens/local_learning_records_screen.dart';
import 'screens/practice/practice_collections_screen.dart';
import 'screens/splash_screen.dart';
import 'screens/all_subjects_screen.dart';
import 'screens/offline_feature_screens.dart';
import 'navigation/student_navigation_shell.dart';
import 'screens/exam/exam_information_screens.dart';

class VisionClassApp extends StatelessWidget {
  const VisionClassApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<ThemeMode>(
      valueListenable: VisionThemeController.instance,
      builder: (context, themeMode, _) => MaterialApp(
        title: 'Vision Class',
        debugShowCheckedModeBanner: false,
        theme: VisionTheme.light,
        darkTheme: VisionTheme.dark,
        themeMode: themeMode,
        builder: (context, child) => ValueListenableBuilder<bool>(
          valueListenable: VisionThemeController.instance.reducedMotion,
          child: child ?? const SizedBox.shrink(),
          builder: (context, reduced, child) {
            final media = MediaQuery.of(context);
            return MediaQuery(
              data: media.copyWith(
                disableAnimations: reduced || media.disableAnimations,
              ),
              child: child!,
            );
          },
        ),
        home: const SplashScreen(),
        routes: {
          '/home': (_) => const StudentNavigationShell(
            selectedClass: 10,
            displayName: 'Student',
          ),
          '/class-selection': (_) => const StudentNavigationShell(
            selectedClass: 10,
            displayName: 'Student',
          ),
          '/student/home': (_) => const StudentNavigationShell(
            selectedClass: 10,
            displayName: 'Student',
          ),
          '/student/subjects': (_) =>
              const AllSubjectsScreen(selectedClass: 10),
          '/student/daily-challenge': (_) => const DailyChallengeScreen(),
          '/exam/परीक्षा परिचय': (_) => const ExamInfoScreen(
            title: 'परीक्षा का परिचय',
            items: [
              ('परीक्षा बोर्ड', 'बिहार विद्यालय परीक्षा समिति'),
              ('परीक्षा', 'मैट्रिक'),
              ('कक्षा', '10वीं'),
              ('परीक्षा माध्यम', 'ऑफलाइन'),
              ('प्रश्न पढ़ने का समय', '15 मिनट'),
              ('वस्तुनिष्ठ प्रश्न', 'OMR शीट'),
              ('विषयनिष्ठ प्रश्न', 'उत्तर पुस्तिका'),
            ],
          ),
          '/exam/सभी विषय': (_) => const ExamSubjectsScreen(),
          '/exam/सम्पूर्ण पाठ्यक्रम': (_) => const ExamSyllabusScreen(),
          '/exam/परीक्षा पैटर्न': (_) => const ExamPatternScreen(),
          '/exam/लघु उत्तरीय प्रश्न': (_) =>
              const AnswerPatternScreen(shortAnswer: true),
          '/exam/दीर्घ उत्तरीय प्रश्न': (_) =>
              const AnswerPatternScreen(shortAnswer: false),
          '/exam/अंक विभाजन': (_) => const ExamInfoScreen(
            title: 'अध्यायवार एवं विषयवार अंक',
            items: [
              ('गणित', 'वस्तुनिष्ठ 50 • लघु 30 • दीर्घ 20'),
              ('विज्ञान', 'वस्तुनिष्ठ 40 • लघु 24 • दीर्घ 16 • प्रायोगिक 20'),
              ('सामाजिक विज्ञान', 'वस्तुनिष्ठ 40 • लघु 24 • दीर्घ 16 • प्रोजेक्ट/आंतरिक 20'),
              ('हिन्दी', 'वस्तुनिष्ठ 50 • विषयनिष्ठ एवं लेखन 50'),
              ('अंग्रेजी', 'वस्तुनिष्ठ एवं विषयनिष्ठ प्रश्नों का विषयवार अंक विभाजन'),
              ('संस्कृत', 'वस्तुनिष्ठ एवं विषयनिष्ठ/व्याकरण आधारित अंक विभाजन'),
            ],
          ),
          '/exam/MCQ पैटर्न': (_) => const McqPatternScreen(),
          '/exam/OMR शीट': (_) => const OmrPracticeScreen(),
          '/exam/उत्तीर्णता एवं श्रेणी': (_) => const ExamInfoScreen(
            title: 'उत्तीर्णता एवं श्रेणी',
            items: [
              ('प्रथम श्रेणी', '60 प्रतिशत या अधिक'),
              ('द्वितीय श्रेणी', '45 प्रतिशत से कम 60 प्रतिशत'),
              ('तृतीय श्रेणी', '30 प्रतिशत से कम 45 प्रतिशत'),
              ('अनुत्तीर्ण', '30 प्रतिशत से कम'),
              (
                'सामान्य नियम',
                'विषय और प्रायोगिक परीक्षा के अलग नियम लागू हो सकते हैं',
              ),
            ],
          ),
          '/exam/प्रायोगिक परीक्षा': (_) => const PracticalExamScreen(),
          '/exam/परीक्षा के नियम': (_) => const ExamInfoScreen(
            title: 'परीक्षा के नियम',
            items: [
              ('OMR भरना', 'काला या नीला बॉल पेन और सही गोला भरें'),
              ('व्हाइटनर', 'उत्तर भरने में व्हाइटनर या इरेजर न लगाएँ'),
              ('प्रवेश पत्र', 'परीक्षा केंद्र की जानकारी पहले जांच लें'),
              ('नियम', 'निर्धारित निर्देशों का पालन करें'),
            ],
          ),
          '/exam/परीक्षा की तैयारी': (_) => const ExamInfoScreen(
            title: 'परीक्षा की तैयारी',
            items: [
              ('पाठ्यक्रम', 'सभी विषयों और अध्यायों की तैयारी करें'),
              ('अभ्यास', 'अध्यायवार MCQ और गलत प्रश्नों का पुनः अभ्यास करें'),
              ('लेखन', 'लघु और दीर्घ उत्तरीय प्रश्न लिखकर अभ्यास करें'),
              ('OMR', 'OMR शीट भरने का अभ्यास करें'),
              ('प्रायोगिक', 'प्रयोग और प्रोजेक्ट की तैयारी पूरी करें'),
              ('परीक्षा केंद्र', 'प्रवेश पत्र और केंद्र की जानकारी जांचें'),
            ],
          ),
          '/exam/सामान्य प्रश्न': (_) => const ExamInfoScreen(
            title: 'अक्सर पूछे जाने वाले प्रश्न',
            items: [
              (
                'मैट्रिक परीक्षा क्या है?',
                'कक्षा 10वीं की बिहार बोर्ड परीक्षा',
              ),
              (
                'MCQ क्या होता है?',
                'चार विकल्पों में से सही उत्तर चुनने वाला प्रश्न',
              ),
              (
                'OMR शीट क्या है?',
                'वस्तुनिष्ठ उत्तर भरने की मान्य उत्तरपत्र शीट',
              ),
              (
                'गलत उत्तर पर अंक कटते हैं?',
                'सामान्य मॉडल पैटर्न में नेगेटिव मार्किंग नहीं है',
              ),
              (
                'विज्ञान में लिखित अंक कितने हैं?',
                '80 अंक लिखित और 20 अंक प्रायोगिक/आंतरिक',
              ),
            ],
          ),
          '/profile': (_) => ProfileScreen(),
          '/edit-profile': (_) => const EditProfileScreen(),
          '/settings': (_) => const SettingsScreen(),
          for (final screen in allScreens)
            screen.route: (_) => BlueprintScreen(spec: screen),
          '/student/subject-sets': (_) =>
              const PracticeCollectionsScreen(title: 'Subject Practice Sets'),
          '/student/bookmarks': (_) => const PracticeCollectionsScreen(
            title: 'Bookmarked Questions',
            record: 'bookmarks',
          ),
          '/student/incorrect-practice': (_) => const PracticeCollectionsScreen(
            title: 'Mistake Revision',
            record: 'mistakes',
          ),
          '/student/practice-history': (_) => const LocalLearningRecordsScreen(
            title: 'Practice History',
            recordName: 'practice_history',
          ),
          '/student/progress': (_) => const LocalLearningRecordsScreen(
            title: 'Offline Progress',
            recordName: 'statistics',
          ),
          '/student/subject-performance': (_) =>
              const LocalLearningRecordsScreen(
                title: 'Subject Performance',
                recordName: 'statistics',
                bySubject: true,
              ),
        },
      ),
    );
  }
}
