import 'package:material_ui/material_ui.dart';

import '../../design_system/vision_spacing.dart';
import '../../services/rewarded_hint_ad_manager.dart';
import '../../widgets/settings_ad_placements.dart';

class ExamAdSection extends StatelessWidget {
  const ExamAdSection({
    super.key,
    required this.sectionId,
    required this.children,
    this.footer = const [],
  });

  final String sectionId;
  final List<Widget> children;
  final List<Widget> footer;

  @override
  Widget build(BuildContext context) {
    if (ModalRoute.of(context)?.isCurrent == false) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [...children, ...footer],
      );
    }

    final middleBannerPositions = children.length > 5
        ? [children.length ~/ 3, children.length * 2 ~/ 3]
        : [children.length ~/ 2];
    final sectionChildren = <Widget>[];
    var nextBanner = 0;

    for (var index = 0; index <= children.length; index++) {
      while (nextBanner < middleBannerPositions.length &&
          middleBannerPositions[nextBanner] == index) {
        sectionChildren.add(
          InlineBannerAd(
            key: ValueKey('exam-$sectionId-banner-${nextBanner + 1}'),
            adUnitId: AdMobConfiguration.activeExamSectionBannerAdUnitId,
            margin: const EdgeInsets.symmetric(
              vertical: VisionSpacing.section,
            ),
          ),
        );
        nextBanner++;
      }
      if (index < children.length) sectionChildren.add(children[index]);
    }

    sectionChildren.addAll(footer);
    sectionChildren.add(
      InlineBannerAd(
        key: ValueKey('exam-$sectionId-banner-${middleBannerPositions.length + 1}'),
        adUnitId: AdMobConfiguration.activeExamSectionBannerAdUnitId,
        margin: const EdgeInsets.symmetric(vertical: VisionSpacing.section),
      ),
    );
    sectionChildren.add(
      InlineNativeAd(
        key: ValueKey('exam-$sectionId-native'),
        adUnitId: AdMobConfiguration.activeExamSectionNativeAdUnitId,
        margin: const EdgeInsets.only(top: VisionSpacing.section),
      ),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: sectionChildren,
    );
  }
}
