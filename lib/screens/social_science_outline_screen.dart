import 'package:material_ui/material_ui.dart';

import '../design_system/vision_components.dart';

class SocialScienceOutlineScreen extends StatelessWidget {
  const SocialScienceOutlineScreen({super.key, required this.selectedClass});

  final int selectedClass;

  static const _topics = {
    8: [
      'आधुनिक भारत',
      'अंग्रेजी शासन की स्थापना',
      'ग्रामीण जीवन',
      'आदिवासी समाज',
      '1857 की क्रांति',
      'शिक्षा एवं समाज सुधार',
      'महिला सुधार आंदोलन',
      'राष्ट्रीय आंदोलन',
      'स्वतंत्रता के बाद भारत',
      'संसाधन',
      'भूमि एवं मिट्टी',
      'जल संसाधन',
      'प्राकृतिक वनस्पति',
      'खनिज संसाधन',
      'कृषि',
      'उद्योग',
      'मानव संसाधन',
      'पर्यावरण',
      'भारतीय संविधान',
      'धर्मनिरपेक्षता',
      'संसद',
      'न्यायपालिका',
      'सामाजिक न्याय',
      'सार्वजनिक सुविधाएँ',
      'कानून',
      'वंचित वर्ग',
      'मौलिक अधिकार',
    ],
    9: [
      'फ्रांसीसी क्रांति',
      'रूसी क्रांति',
      'समाजवाद',
      'नाजीवाद',
      'औपनिवेशिक शासन',
      'वन समाज',
      'भारत : आकार एवं स्थिति',
      'भारत का भौतिक स्वरूप',
      'अपवाह तंत्र',
      'जलवायु',
      'प्राकृतिक वनस्पति',
      'जनसंख्या',
      'लोकतंत्र',
      'संविधान निर्माण',
      'चुनावी राजनीति',
      'लोकतांत्रिक संस्थाएँ',
      'लोकतांत्रिक अधिकार',
      'ग्रामीण अर्थव्यवस्था',
      'मानव संसाधन',
      'गरीबी',
      'खाद्य सुरक्षा',
      'आर्थिक विकास',
    ],
  };

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Class $selectedClass Social Science')),
      body: VisionScreenBody(
        children: [
          const VisionPremiumBanner(
            title: 'सामाजिक विज्ञान',
            description: 'Study topics · Practice questions coming soon',
            icon: Icons.public_outlined,
          ),
          for (final topic in _topics[selectedClass] ?? const <String>[])
            ListTile(title: Text(topic)),
        ],
      ),
    );
  }
}
