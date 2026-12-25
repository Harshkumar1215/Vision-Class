import 'package:material_ui/material_ui.dart';

import '../design_system/vision_colors.dart';
import '../design_system/vision_spacing.dart';

const _navy = VisionColors.primaryText;
const _royalBlue = VisionColors.oceanBlue;
const _primaryBlue = VisionColors.oceanBlue;
const _gold = VisionColors.warmGold;
const _lightBackground = VisionColors.appBackground;
const _darkBackground = VisionColors.darkBackground;
const _lightCard = VisionColors.cardBackground;
const _darkCard = VisionColors.darkCard;
const _lightText = VisionColors.primaryText;
const _darkText = VisionColors.darkPrimaryText;
const _lightSecondary = VisionColors.secondaryText;
const _darkSecondary = VisionColors.darkSecondaryText;
const _lightBorder = VisionColors.cardBorder;
const _darkBorder = VisionColors.darkBorder;

class DailyChallengeScreen extends StatefulWidget {
  const DailyChallengeScreen({super.key});

  @override
  State<DailyChallengeScreen> createState() => _DailyChallengeScreenState();
}

class _DailyChallengeScreenState extends State<DailyChallengeScreen>
    with TickerProviderStateMixin {
  static const _dailyQuestionTarget = 20;

  static const _weekdayNames = [
    'सोमवार',
    'मंगलवार',
    'बुधवार',
    'गुरुवार',
    'शुक्रवार',
    'शनिवार',
    'रविवार',
  ];

  static const _weekdayAbbreviations = ['सो', 'मं', 'बु', 'गु', 'शु', 'श', 'र'];

  final DateTime _today = DateTime.now();
  late final AnimationController _floatController;
  late final AnimationController _entranceController;
  bool? _reducedMotion;

  int get _weeklyQuestionTarget => _dailyQuestionTarget * 7;

  List<_ChallengeDay> get _weekDays {
    final today = DateTime(_today.year, _today.month, _today.day);
    final monday = today.subtract(Duration(days: today.weekday - 1));
    return List.generate(7, (index) {
      final date = monday.add(Duration(days: index));
      return _ChallengeDay(
        date: date,
        name: _weekdayNames[index],
        abbreviation: _weekdayAbbreviations[index],
      );
    });
  }

  @override
  void initState() {
    super.initState();
    _floatController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1700),
    );
    _entranceController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 850),
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    if (_reducedMotion == reduceMotion) return;
    _reducedMotion = reduceMotion;

    if (reduceMotion) {
      _floatController.stop();
      _entranceController.value = 1;
    } else {
      _floatController.repeat(reverse: true);
      if (_entranceController.value == 0) {
        _entranceController.forward();
      }
    }
  }

  @override
  void dispose() {
    _floatController.dispose();
    _entranceController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final background = isDark ? _darkBackground : _lightBackground;
    final textColor = isDark ? _darkText : _lightText;
    final days = _weekDays;

    return Scaffold(
      backgroundColor: background,
      appBar: AppBar(
        leading: BackButton(color: textColor),
        title: Text(
          'दैनिक चुनौती',
          style: TextStyle(
            color: textColor,
            fontSize: 22,
            fontWeight: FontWeight.w700,
          ),
        ),
        backgroundColor: background,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        children: [
          FadeTransition(
            opacity: CurvedAnimation(
              parent: _entranceController,
              curve: const Interval(0, 0.48, curve: Curves.easeOut),
            ),
            child: _HeroBanner(
              isDark: isDark,
              floatController: _floatController,
              dailyQuestionTarget: _dailyQuestionTarget,
              weeklyQuestionTarget: _weeklyQuestionTarget,
            ),
          ),
          const SizedBox(height: VisionSpacing.section),
          _SectionHeading(
            title: 'साप्ताहिक ट्रैकर',
            subtitle: 'आज का दिन अपने आप चुना गया है',
            isDark: isDark,
          ),
          const SizedBox(height: 12),
          _WeeklyTracker(
            days: days,
            todayWeekday: _today.weekday,
            isDark: isDark,
          ),
          const SizedBox(height: VisionSpacing.section),
          _TodayChallengeCard(
            weekdayName: _weekdayNames[_today.weekday - 1],
            questionCount: _dailyQuestionTarget,
            isDark: isDark,
            onPressed: () =>
                Navigator.pushNamed(context, '/student/subject-sets'),
          ),
          const SizedBox(height: VisionSpacing.section),
          _SectionHeading(
            title: 'इस सप्ताह की चुनौतियाँ',
            subtitle: 'हर दिन $_dailyQuestionTarget मिश्रित प्रश्न',
            isDark: isDark,
          ),
          const SizedBox(height: 12),
          for (var index = 0; index < days.length; index++) ...[
            _staggerChallengeCard(
              index: index,
              child: _WeeklyChallengeCard(
                day: days[index],
                todayWeekday: _today.weekday,
                questionCount: _dailyQuestionTarget,
                isDark: isDark,
                onTap: () =>
                    Navigator.pushNamed(context, '/student/subject-sets'),
              ),
            ),
            if (index < days.length - 1) const SizedBox(height: 10),
          ],
        ],
      ),
    );
  }

  Widget _staggerChallengeCard({required int index, required Widget child}) {
    if (_reducedMotion == true) return child;
    final start = (index * 0.075).clamp(0.0, 0.6).toDouble();
    final end = (start + 0.36).clamp(0.0, 1.0).toDouble();
    final animation = CurvedAnimation(
      parent: _entranceController,
      curve: Interval(start, end, curve: Curves.easeOutCubic),
    );
    return FadeTransition(
      opacity: animation,
      child: SlideTransition(
        position: animation.drive(
          Tween<Offset>(begin: const Offset(0, 0.08), end: Offset.zero),
        ),
        child: child,
      ),
    );
  }
}

class _ChallengeDay {
  const _ChallengeDay({
    required this.date,
    required this.name,
    required this.abbreviation,
  });

  final DateTime date;
  final String name;
  final String abbreviation;
}

class _HeroBanner extends StatelessWidget {
  const _HeroBanner({
    required this.isDark,
    required this.floatController,
    required this.dailyQuestionTarget,
    required this.weeklyQuestionTarget,
  });

  final bool isDark;
  final AnimationController floatController;
  final int dailyQuestionTarget;
  final int weeklyQuestionTarget;

  @override
  Widget build(BuildContext context) => Container(
    decoration: BoxDecoration(
      gradient: LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: isDark
            ? const [
                VisionColors.darkSecondarySurface,
                VisionColors.darkCard,
              ]
            : const [VisionColors.softMint, VisionColors.softBlue],
      ),
      borderRadius: BorderRadius.circular(24),
      border: Border.all(color: VisionColors.cardBorder),
      boxShadow: [
        BoxShadow(
          color: VisionColors.primaryText.withValues(alpha: 0.05),
          blurRadius: 10,
          offset: const Offset(0, 3),
        ),
      ],
    ),
    clipBehavior: Clip.antiAlias,
    child: Stack(
      children: [
        Positioned(
          top: -38,
          right: -24,
          child: _DecorationCircle(diameter: 150, isDark: isDark),
        ),
        Positioned(
          top: 72,
          right: 86,
          child: _DecorationCircle(diameter: 36, isDark: isDark),
        ),
        Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  AnimatedBuilder(
                    animation: floatController,
                    builder: (context, child) => Transform.translate(
                      offset: Offset(0, floatController.value * 5 - 2.5),
                      child: child,
                    ),
                    child: Container(
                      width: 48,
                      height: 48,
                      decoration: BoxDecoration(
                        color: _gold.withValues(alpha: 0.18),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: const Icon(
                        Icons.bolt_rounded,
                        color: _gold,
                        size: 30,
                      ),
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'हर दिन $dailyQuestionTarget प्रश्न',
                          style: const TextStyle(
                            color: isDark
                                ? VisionColors.darkPrimaryText
                                : VisionColors.primaryText,
                            fontSize: 24,
                            height: 1.2,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          'रोज़ अभ्यास करें और अपनी तैयारी मजबूत बनाएं।',
                          style: TextStyle(
                            color: isDark
                                ? VisionColors.darkSecondaryText
                                : VisionColors.secondaryText,
                            fontSize: 14,
                            height: 1.4,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              Row(
                children: [
                  Expanded(
                    child: _GoalStat(
                      icon: Icons.my_location_rounded,
                      label: 'दैनिक लक्ष्य',
                      value: '$dailyQuestionTarget प्रश्न',
                      isDark: isDark,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _GoalStat(
                      icon: Icons.calendar_view_week_rounded,
                      label: 'साप्ताहिक लक्ष्य',
                      value: '$weeklyQuestionTarget प्रश्न',
                      isDark: isDark,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    ),
  );
}

class _DecorationCircle extends StatelessWidget {
  const _DecorationCircle({required this.diameter, required this.isDark});

  final double diameter;
  final bool isDark;

  @override
  Widget build(BuildContext context) => Container(
    width: diameter,
    height: diameter,
    decoration: BoxDecoration(
      shape: BoxShape.circle,
      border: Border.all(
        color: VisionColors.sageGreen.withValues(alpha: isDark ? 0.12 : 0.20),
      ),
      color: VisionColors.sageGreen.withValues(alpha: isDark ? 0.04 : 0.08),
    ),
  );
}

class _GoalStat extends StatelessWidget {
  const _GoalStat({
    required this.icon,
    required this.label,
    required this.value,
    required this.isDark,
  });

  final IconData icon;
  final String label;
  final String value;
  final bool isDark;

  @override
  Widget build(BuildContext context) => Container(
    constraints: const BoxConstraints(minHeight: 64),
    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
    decoration: BoxDecoration(
      color: (isDark
              ? VisionColors.darkBackground
              : VisionColors.cardBackground)
          .withValues(alpha: 0.42),
      borderRadius: BorderRadius.circular(14),
      border: Border.all(color: VisionColors.sageGreen.withValues(alpha: 0.18)),
    ),
    child: Row(
      children: [
        Icon(icon, size: 20, color: _gold),
        const SizedBox(width: 8),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: isDark
                      ? VisionColors.darkSecondaryText
                      : VisionColors.secondaryText,
                  fontSize: 11,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                value,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: isDark
                      ? VisionColors.darkPrimaryText
                      : VisionColors.primaryText,
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
      ],
    ),
  );
}

class _SectionHeading extends StatelessWidget {
  const _SectionHeading({
    required this.title,
    required this.subtitle,
    required this.isDark,
  });

  final String title;
  final String subtitle;
  final bool isDark;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        title,
        style: TextStyle(
          color: isDark ? _darkText : _lightText,
          fontSize: 18,
          fontWeight: FontWeight.w700,
        ),
      ),
      const SizedBox(height: 3),
      Text(
        subtitle,
        style: TextStyle(
          color: isDark ? _darkSecondary : _lightSecondary,
          fontSize: 13,
        ),
      ),
    ],
  );
}

class _WeeklyTracker extends StatelessWidget {
  const _WeeklyTracker({
    required this.days,
    required this.todayWeekday,
    required this.isDark,
  });

  final List<_ChallengeDay> days;
  final int todayWeekday;
  final bool isDark;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) => SingleChildScrollView(
      key: const ValueKey('weekly-tracker-scroll'),
      scrollDirection: Axis.horizontal,
      child: ConstrainedBox(
        constraints: BoxConstraints(minWidth: constraints.maxWidth),
        child: Center(
          child: Row(
            key: const ValueKey('weekly-tracker-row'),
            mainAxisSize: MainAxisSize.min,
            children: [
              for (var index = 0; index < days.length; index++) ...[
                _TrackerTile(
                  day: days[index],
                  isToday: days[index].date.weekday == todayWeekday,
                  isPast: days[index].date.weekday < todayWeekday,
                  isDark: isDark,
                ),
                if (index < days.length - 1) const SizedBox(width: 5),
              ],
            ],
          ),
        ),
      ),
    ),
  );
}

class _TrackerTile extends StatelessWidget {
  const _TrackerTile({
    required this.day,
    required this.isToday,
    required this.isPast,
    required this.isDark,
  });

  final _ChallengeDay day;
  final bool isToday;
  final bool isPast;
  final bool isDark;

  @override
  Widget build(BuildContext context) {
    final tileColor = isToday
        ? isDark
              ? VisionColors.darkSelectedOption
              : VisionColors.softMint
        : isDark
        ? _darkCard
        : Colors.white;
    final foreground = isToday
        ? isDark
              ? VisionColors.darkPrimaryText
              : _lightText
        : isDark
        ? _darkSecondary
        : _lightSecondary;
    final statusColor = isToday
        ? isDark
              ? VisionColors.darkSage
              : VisionColors.sageGreen
        : foreground;
    final statusIcon = isToday
        ? Icons.bolt_rounded
        : isPast
        ? Icons.remove_circle_outline_rounded
        : Icons.calendar_today_outlined;
    final statusLabel = isToday
        ? 'आज'
        : isPast
        ? 'प्रगति उपलब्ध नहीं'
        : 'आगामी';

    return Semantics(
      label: '${day.name}, $statusLabel',
      child: Container(
        key: ValueKey('challenge-day-${day.date.weekday}'),
        width: 42,
        height: 70,
        decoration: BoxDecoration(
          color: tileColor,
          borderRadius: BorderRadius.circular(13),
          border: Border.all(
            color: isToday
                ? _royalBlue
                : isDark
                ? _darkBorder
                : _lightBorder,
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              day.abbreviation,
              style: TextStyle(
                color: foreground,
                fontSize: 12,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 5),
            Icon(statusIcon, color: statusColor, size: 15),
          ],
        ),
      ),
    );
  }
}

class _TodayChallengeCard extends StatelessWidget {
  const _TodayChallengeCard({
    required this.weekdayName,
    required this.questionCount,
    required this.isDark,
    required this.onPressed,
  });

  final String weekdayName;
  final int questionCount;
  final bool isDark;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final cardColor = isDark
        ? VisionColors.darkSecondarySurface
        : VisionColors.softCream;
    final titleColor = isDark ? _darkText : _navy;
    final secondaryColor = isDark ? _darkSecondary : _lightSecondary;

    return Container(
      key: const ValueKey('today-challenge-feature'),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: VisionColors.sageGreen.withValues(alpha: isDark ? 0.45 : 0.32),
        ),
        boxShadow: [
          BoxShadow(
            color: VisionColors.primaryText.withValues(alpha: 0.04),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 46,
                height: 46,
                decoration: BoxDecoration(
                  color: _gold.withValues(alpha: isDark ? 0.18 : 0.24),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: const Icon(
                  Icons.emoji_events_rounded,
                  color: _gold,
                  size: 26,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'आज की चुनौती',
                      style: TextStyle(
                        color: titleColor,
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      '$weekdayName · $questionCount मिश्रित प्रश्न',
                      style: TextStyle(color: secondaryColor, fontSize: 13),
                    ),
                  ],
                ),
              ),
              Icon(Icons.bolt_rounded, color: _gold, size: 25),
            ],
          ),
          const SizedBox(height: 16),
          _PressScaleButton(label: 'चुनौती शुरू करें', onPressed: onPressed),
        ],
      ),
    );
  }
}

class _PressScaleButton extends StatefulWidget {
  const _PressScaleButton({required this.label, required this.onPressed});

  final String label;
  final VoidCallback onPressed;

  @override
  State<_PressScaleButton> createState() => _PressScaleButtonState();
}

class _PressScaleButtonState extends State<_PressScaleButton> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) => AnimatedScale(
    scale: _pressed ? 0.98 : 1,
    duration: const Duration(milliseconds: 160),
    child: Material(
      color: _primaryBlue,
      borderRadius: BorderRadius.circular(15),
      child: InkWell(
        onTap: widget.onPressed,
        onHighlightChanged: (pressed) => setState(() => _pressed = pressed),
        borderRadius: BorderRadius.circular(15),
        child: SizedBox(
          width: double.infinity,
          height: 52,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                widget.label,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(width: 8),
              const Icon(
                Icons.arrow_forward_rounded,
                color: Colors.white,
                size: 19,
              ),
            ],
          ),
        ),
      ),
    ),
  );
}

class _WeeklyChallengeCard extends StatelessWidget {
  const _WeeklyChallengeCard({
    required this.day,
    required this.todayWeekday,
    required this.questionCount,
    required this.isDark,
    required this.onTap,
  });

  final _ChallengeDay day;
  final int todayWeekday;
  final int questionCount;
  final bool isDark;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final isToday = day.date.weekday == todayWeekday;
    final isPast = day.date.weekday < todayWeekday;
    final surface = isToday
        ? isDark
              ? VisionColors.darkSecondarySurface
              : VisionColors.softMint
        : isDark
        ? _darkCard
        : _lightCard;
    final titleColor = isDark ? _darkText : _lightText;
    final secondaryColor = isDark ? _darkSecondary : _lightSecondary;
    final status = isToday
        ? 'आज'
        : isPast
        ? 'प्रगति उपलब्ध नहीं'
        : 'आगामी';
    final dayIcon = isToday
        ? Icons.bolt_rounded
        : isPast
        ? Icons.circle_outlined
        : Icons.calendar_today_outlined;

    return Material(
      color: surface,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: Container(
          constraints: const BoxConstraints(minHeight: 76),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: isToday
                  ? _primaryBlue.withValues(alpha: 0.42)
                  : isDark
                  ? _darkBorder
                  : _lightBorder,
            ),
          ),
          child: Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: isToday
                      ? _gold.withValues(alpha: isDark ? 0.18 : 0.24)
                      : isDark
                      ? VisionColors.darkBackground
                      : VisionColors.secondarySurface,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(
                  dayIcon,
                  color: isToday
                      ? _gold
                      : isPast
                      ? (isDark ? _darkSecondary : _lightSecondary)
                      : _primaryBlue,
                  size: 22,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${day.name} की चुनौती',
                      style: TextStyle(
                        color: titleColor,
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      '$questionCount मिश्रित प्रश्न · $status',
                      style: TextStyle(color: secondaryColor, fontSize: 12),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Icon(
                Icons.chevron_right_rounded,
                color: isToday ? _primaryBlue : secondaryColor,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
