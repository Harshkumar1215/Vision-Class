import 'dart:ui';

import 'package:material_ui/material_ui.dart';

import '../design_system/vision_feedback.dart';

import 'math_chapter_list_screen.dart';
import 'science_chapter_list_screen.dart';

// =====================================================
// VISION CLASS - SIGNATURE LIQUID GLASS THEME
// =====================================================

class GlassColors {
  static const navy = Color(0xFF00264D);
  static const gold = Color(0xFFFFCA08);
  static const red = Color(0xFFE60000);
  static const blue = Color(0xFF0074C8);

  static const lightBackground = Color(0xFFE8EFF8);
  static const lightGlass = Color(0xFFF8FBFF);

  static const darkBackground = Color(0xFF071B30);
  static const darkGlass = Color(0xFF142F48);

  static const lightText = Color(0xFF64748B);
  static const darkText = Color(0xFFA9C3DE);
}

// =====================================================
// SUBJECT DATA MODEL
// =====================================================

class VisionSubject {
  final String id;
  final String name;
  final String hindiName;
  final IconData icon;
  final Color color;
  final Color lightColor;
  final Color gradientColor;

  const VisionSubject({
    required this.id,
    required this.name,
    required this.hindiName,
    required this.icon,
    required this.color,
    required this.lightColor,
    required this.gradientColor,
  });
}

// =====================================================
// SUBJECT LISTS DYNAMIC LOGIC
// =====================================================

List<VisionSubject> getSubjectsForClass(int classNum) {
  final math = const VisionSubject(
    id: 'mathematics',
    name: 'Mathematics',
    hindiName: 'गणित',
    icon: Icons.calculate_rounded,
    color: Color(0xFF006AC3),
    lightColor: Color(0xFFD4E9FF),
    gradientColor: Color(0xFF8AC5F5),
  );

  final science = const VisionSubject(
    id: 'science',
    name: 'Science',
    hindiName: 'विज्ञान',
    icon: Icons.science_rounded,
    color: Color(0xFF008C65),
    lightColor: Color(0xFFD8F5EA),
    gradientColor: Color(0xFF8BD9BE),
  );

  final socialScience = const VisionSubject(
    id: 'social_science',
    name: 'Social Science',
    hindiName: 'सामाजिक विज्ञान',
    icon: Icons.public_rounded,
    color: Color(0xFFA67400),
    lightColor: Color(0xFFFFF0BF),
    gradientColor: Color(0xFFF5D575),
  );

  final hindi = const VisionSubject(
    id: 'hindi',
    name: 'Hindi',
    hindiName: 'हिन्दी',
    icon: Icons.translate_rounded,
    color: Color(0xFFD90000),
    lightColor: Color(0xFFFFE0E0),
    gradientColor: Color(0xFFF6AAAA),
  );

  final english = const VisionSubject(
    id: 'english',
    name: 'English',
    hindiName: 'अंग्रेज़ी',
    icon: Icons.abc_rounded,
    color: Color(0xFF5348B5),
    lightColor: Color(0xFFE7E3FF),
    gradientColor: Color(0xFFBDB4F4),
  );

  final sanskrit = const VisionSubject(
    id: 'sanskrit',
    name: 'Sanskrit',
    hindiName: 'संस्कृत',
    icon: Icons.menu_book_rounded,
    color: Color(0xFFC46B00),
    lightColor: Color(0xFFFFE9D2),
    gradientColor: Color(0xFFF8C58C),
  );

  final urdu = const VisionSubject(
    id: 'urdu',
    name: 'Urdu',
    hindiName: 'उर्दू',
    icon: Icons.language_rounded,
    color: Color(0xFF6D4C41),
    lightColor: Color(0xFFEFEBE9),
    gradientColor: Color(0xFFBCAAA4),
  );

  return [math, science, socialScience, hindi, english, sanskrit, urdu];
}

// =====================================================
// STUDENT HOME PAGE
// =====================================================

class StudentHomePage extends StatefulWidget {
  final String studentName;
  final int initialClass;
  final List<VisionSubject> Function(int classNumber)? subjectsForClass;

  final void Function(int classNumber, VisionSubject subject)? onSubjectTap;

  final ValueChanged<String>? onNavigationTap;
  final VoidCallback? onNotificationTap;

  const StudentHomePage({
    super.key,
    this.studentName = 'Student',
    this.initialClass = 10,
    this.subjectsForClass,
    this.onSubjectTap,
    this.onNavigationTap,
    this.onNotificationTap,
  }) : assert(initialClass >= 8 && initialClass <= 10);

  @override
  State<StudentHomePage> createState() => _StudentHomePageState();
}

class _StudentHomePageState extends State<StudentHomePage> {
  late int selectedClass;

  @override
  void initState() {
    super.initState();
    selectedClass = widget.initialClass;
  }

  @override
  void didUpdateWidget(covariant StudentHomePage oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (oldWidget.initialClass != widget.initialClass) {
      selectedClass = widget.initialClass;
    }
  }

  bool get isDark => Theme.of(context).brightness == Brightness.dark;

  List<VisionSubject> get subjects =>
      widget.subjectsForClass?.call(selectedClass) ??
      getSubjectsForClass(selectedClass);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: isDark
          ? GlassColors.darkBackground
          : GlassColors.lightBackground,

      body: Stack(
        children: [
          // LIQUID BACKGROUND

          Positioned.fill(child: _LiquidBackground(isDark: isDark)),

          SafeArea(
            bottom: false,
            child: Column(
              children: [
                // FIXED BRAND HEADER

                _VisionHeader(
                  isDark: isDark,
                  onNotificationTap: widget.onNotificationTap,
                ),

                Container(
                  height: 2,
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        Color(0xFFFFEBA0),
                        GlassColors.gold,
                        Color(0xFFFFEBA0),
                      ],
                    ),
                  ),
                ),

                // SCROLLABLE HOME CONTENT
                Expanded(
                  child: SingleChildScrollView(
                    physics: const BouncingScrollPhysics(),
                    padding: const EdgeInsets.fromLTRB(14, 16, 14, 20),
                    child: Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 800),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // WELCOME AND CLASS SELECTOR

                            _buildWelcomeSection(),

                            const SizedBox(height: 18),

                            // EDUCATIONAL BANNER
                            _VisionBanner(
                              isDark: isDark,
                              selectedClass: selectedClass,
                            ),

                            const SizedBox(height: 22),

                            _buildQuickActions(context),

                            const SizedBox(height: 22),

                            // SUBJECT HEADING
                            _buildSubjectHeading(),

                            const SizedBox(height: 12),

                            // SUBJECT CARDS
                            _buildSubjectGrid(),

                            const SizedBox(height: 24),

                            // BRAND FOOTER
                            _BrandFooter(isDark: isDark),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),

      // FLOATING GLASS NAVIGATION (Managed by StudentNavigationShell)
    );
  }

  // ===================================================
  // WELCOME SECTION
  // ===================================================

  Widget _buildWelcomeSection() {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'स्वागत है',
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 1.5,
                  color: isDark ? GlassColors.darkText : GlassColors.lightText,
                ),
              ),

              const SizedBox(height: 5),

              Text(
                'नमस्ते, ${widget.studentName}!',
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 23,
                  fontWeight: FontWeight.w800,
                  color: isDark ? Colors.white : GlassColors.navy,
                ),
              ),

              const SizedBox(height: 3),

              Text(
                'Bihar Board',
                style: TextStyle(
                  fontSize: 12,
                  color: isDark ? GlassColors.darkText : GlassColors.lightText,
                ),
              ),
            ],
          ),
        ),

        const SizedBox(width: 8),

        // REGISTERED CLASS (LOCKED)
        _GlassContainer(
          isDark: isDark,
          radius: 16,
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.lock_outline_rounded,
                size: 16,
                color: isDark ? GlassColors.gold : GlassColors.navy,
              ),
              const SizedBox(width: 7),
              Text(
                'Class $selectedClass',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: isDark ? Colors.white : GlassColors.navy,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  // ===================================================
  // SUBJECT HEADING
  // ===================================================

  Widget _buildQuickActions(BuildContext context) {
    final actions = [
      (
        title: 'दैनिक चुनौती',
        subtitle: 'हर दिन 20 प्रश्न',
        icon: Icons.bolt_rounded,
        color: GlassColors.gold,
        route: '/student/daily-challenge',
      ),
      (
        title: 'गलत प्रश्न',
        subtitle: 'स्मार्ट संशोधन',
        icon: Icons.replay_circle_filled_rounded,
        color: const Color(0xFFE60000),
        route: '/student/incorrect-practice',
      ),
      (
        title: 'परीक्षा पैटर्न',
        subtitle: 'बोर्ड परीक्षा',
        icon: Icons.article_outlined,
        color: GlassColors.blue,
        route: '/student/exam-pattern',
      ),
    ];

    return LayoutBuilder(
      builder: (context, constraints) {
        final twoLine = constraints.maxWidth < 420;
        return GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: actions.length,
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: twoLine ? 2 : 3,
            mainAxisSpacing: 10,
            crossAxisSpacing: 10,
            mainAxisExtent: twoLine ? 118 : 92,
          ),
          itemBuilder: (context, index) {
            final action = actions[index];
            return _GlassContainer(
              isDark: isDark,
              radius: 16,
              padding: const EdgeInsets.all(10),
              child: InkWell(
                onTap: () => Navigator.pushNamed(context, action.route),
                borderRadius: BorderRadius.circular(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(action.icon, color: action.color, size: 25),
                    const SizedBox(height: 6),
                    Text(
                      action.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w800,
                        color: isDark ? Colors.white : GlassColors.navy,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      action.subtitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 9,
                        color: isDark
                            ? GlassColors.darkText
                            : GlassColors.lightText,
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildSubjectHeading() {
    return Row(
      children: [
        Container(
          width: 4,
          height: 23,
          decoration: BoxDecoration(
            color: GlassColors.gold,
            borderRadius: BorderRadius.circular(5),
          ),
        ),

        const SizedBox(width: 9),

        Expanded(
          child: Text(
            'My Subjects',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w800,
              color: isDark ? Colors.white : GlassColors.navy,
            ),
          ),
        ),

        Text(
          'Class $selectedClass',
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w500,
            color: isDark ? GlassColors.darkText : GlassColors.lightText,
          ),
        ),
      ],
    );
  }

  // ===================================================
  // RESPONSIVE SUBJECT GRID
  // ===================================================

  Widget _buildSubjectGrid() {
    return LayoutBuilder(
      builder: (context, constraints) {
        final textScale = MediaQuery.textScalerOf(context).scale(1);

        final columns = textScale > 1.4 || constraints.maxWidth < 290
            ? 1
            : constraints.maxWidth >= 700
            ? 3
            : 2;

        final cardHeight = 116.0 + (textScale > 1 ? (textScale - 1) * 68 : 0);

        return GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: subjects.length,
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: columns,
            crossAxisSpacing: 10,
            mainAxisSpacing: 10,
            mainAxisExtent: cardHeight,
          ),
          itemBuilder: (context, index) {
            final subject = subjects[index];

            return _LiquidSubjectCard(
              subject: subject,
              isDark: isDark,
              onTap: () {
                if (widget.onSubjectTap != null) {
                  widget.onSubjectTap!(selectedClass, subject);
                } else {
                  if (subject.id == 'science') {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => ScienceChapterListScreen(
                          selectedClass: selectedClass,
                        ),
                      ),
                    );
                  } else if (subject.id == 'mathematics') {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) =>
                            MathChapterListScreen(selectedClass: selectedClass),
                      ),
                    );
                  } else {
                    showVisionMessage(
                      context,
                      SnackBar(
                        content: Text(
                          '${subject.name} for Class $selectedClass is currently under development.',
                        ),
                      ),
                    );
                  }
                }
              },
            );
          },
        );
      },
    );
  }
}

// =====================================================
// LIQUID GLASS REUSABLE CONTAINER
// =====================================================

class _GlassContainer extends StatelessWidget {
  final Widget child;
  final bool isDark;
  final double radius;
  final EdgeInsetsGeometry padding;

  const _GlassContainer({
    required this.child,
    required this.isDark,
    this.radius = 20,
    this.padding = const EdgeInsets.all(12),
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(radius),
        boxShadow: [
          BoxShadow(
            color: isDark
                ? Colors.black.withOpacity(0.15)
                : GlassColors.navy.withOpacity(0.06),
            blurRadius: 14,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(radius),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 14, sigmaY: 14),
          child: Container(
            padding: padding,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(radius),
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: isDark
                    ? [
                        const Color(0xFF24435F).withOpacity(0.78),
                        const Color(0xFF142F48).withOpacity(0.85),
                      ]
                    : [
                        Colors.white.withOpacity(0.92),
                        const Color(0xFFF8FBFF).withOpacity(0.65),
                      ],
              ),
              border: Border.all(
                width: 1.2,
                color: isDark
                    ? Colors.white.withOpacity(0.13)
                    : Colors.white.withOpacity(0.95),
              ),
            ),
            child: child,
          ),
        ),
      ),
    );
  }
}

// =====================================================
// LIQUID BACKGROUND
// =====================================================

class _LiquidBackground extends StatelessWidget {
  final bool isDark;

  const _LiquidBackground({required this.isDark});

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Positioned.fill(
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: isDark
                    ? const [
                        Color(0xFF071B30),
                        Color(0xFF102C48),
                        Color(0xFF071B30),
                      ]
                    : const [
                        Color(0xFFE8EFF8),
                        Color(0xFFF3F7FD),
                        Color(0xFFDCE8F7),
                      ],
              ),
            ),
          ),
        ),

        Positioned(
          top: 120,
          right: -85,
          child: _orb(
            size: 220,
            color: const Color(0xFF78B8E8).withOpacity(isDark ? 0.13 : 0.26),
          ),
        ),

        Positioned(
          bottom: 70,
          left: -90,
          child: _orb(
            size: 230,
            color: GlassColors.gold.withOpacity(isDark ? 0.04 : 0.12),
          ),
        ),

        Positioned(
          top: 390,
          right: -100,
          child: _orb(
            size: 240,
            color: GlassColors.blue.withOpacity(isDark ? 0.07 : 0.09),
          ),
        ),
      ],
    );
  }

  Widget _orb({required double size, required Color color}) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: RadialGradient(colors: [color, color.withOpacity(0)]),
      ),
    );
  }
}

// =====================================================
// ORIGINAL LOGO HEADER
// =====================================================

class _VisionHeader extends StatelessWidget {
  final bool isDark;
  final VoidCallback? onNotificationTap;

  const _VisionHeader({required this.isDark, this.onNotificationTap});

  @override
  Widget build(BuildContext context) {
    return ClipRect(
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          color: isDark
              ? const Color(0xFF142D47).withOpacity(0.85)
              : Colors.white.withOpacity(0.85),
          child: Row(
            children: [
              // ORIGINAL LOGO.PNG

              SizedBox(
                width: 58,
                height: 58,
                child: Image.asset(
                  'lib/logo.png',
                  fit: BoxFit.contain,
                  filterQuality: FilterQuality.high,
                  errorBuilder: (context, error, stackTrace) {
                    return const Icon(
                      Icons.school_rounded,
                      size: 48,
                      color: GlassColors.blue,
                    );
                  },
                ),
              ),

              const SizedBox(width: 10),

              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // VISION CLASS BRAND NAME

                    FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.centerLeft,
                      child: Text.rich(
                        TextSpan(
                          children: [
                            TextSpan(
                              text: 'VISION ',
                              style: TextStyle(
                                color: isDark ? Colors.white : GlassColors.navy,
                              ),
                            ),
                            TextSpan(
                              text: 'CLASS',
                              style: TextStyle(
                                color: isDark
                                    ? const Color(0xFFFF6565)
                                    : GlassColors.red,
                              ),
                            ),
                          ],
                        ),
                        style: const TextStyle(
                          fontSize: 23,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 0.3,
                        ),
                      ),
                    ),

                    const SizedBox(height: 4),

                    FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.centerLeft,
                      child: Text.rich(
                        TextSpan(
                          children: [
                            const TextSpan(text: 'Learn '),
                            const TextSpan(
                              text: '•',
                              style: TextStyle(color: Color(0xFFD4A500)),
                            ),
                            const TextSpan(text: ' Grow '),
                            const TextSpan(
                              text: '•',
                              style: TextStyle(color: Color(0xFFD4A500)),
                            ),
                            const TextSpan(text: ' Succeed'),
                          ],
                        ),
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: isDark
                              ? const Color(0xFFDCE8F7)
                              : GlassColors.navy,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(width: 8),

              // NOTIFICATION BUTTON
              _GlassContainer(
                isDark: isDark,
                radius: 50,
                padding: EdgeInsets.zero,
                child: IconButton(
                  tooltip: 'Notifications',
                  onPressed: onNotificationTap,
                  icon: Icon(
                    Icons.notifications_none_rounded,
                    size: 23,
                    color: isDark ? GlassColors.gold : GlassColors.navy,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// =====================================================
// LIQUID GLASS EDUCATIONAL BANNER
// =====================================================

class _VisionBanner extends StatelessWidget {
  final bool isDark;
  final int selectedClass;

  const _VisionBanner({required this.isDark, required this.selectedClass});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(22),
        boxShadow: [
          BoxShadow(
            color: GlassColors.navy.withOpacity(0.17),
            blurRadius: 18,
            offset: const Offset(0, 7),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(22),
        child: Container(
          constraints: const BoxConstraints(minHeight: 142),
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Color(0xFF00264D), Color(0xFF075B9C), Color(0xFF78B8E8)],
              stops: [0, 0.60, 1],
            ),
          ),
          child: Stack(
            children: [
              // GLASS DECORATIVE SHAPES

              Positioned(
                top: -75,
                right: -25,
                child: Container(
                  width: 190,
                  height: 190,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.white.withOpacity(0.10),
                    border: Border.all(color: Colors.white.withOpacity(0.12)),
                  ),
                ),
              ),

              Positioned(
                bottom: -100,
                right: -35,
                child: Container(
                  width: 210,
                  height: 210,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: GlassColors.gold.withOpacity(0.12),
                  ),
                ),
              ),

              // LIQUID WAVES
              Positioned.fill(
                child: CustomPaint(painter: _LiquidWavePainter()),
              ),

              // BANNER CONTENT
              Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            'CLASS $selectedClass BIHAR BOARD',
                            style: const TextStyle(
                              fontSize: 9,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 1.2,
                              color: Color(0xFFFFDF60),
                            ),
                          ),

                          const SizedBox(height: 9),

                          const Text(
                            'Your Vision.',
                            style: TextStyle(
                              fontSize: 23,
                              fontWeight: FontWeight.w900,
                              color: Colors.white,
                              height: 1.15,
                            ),
                          ),

                          const Text(
                            'Your Future.',
                            style: TextStyle(
                              fontSize: 23,
                              fontWeight: FontWeight.w900,
                              color: Color(0xFFFFDF60),
                              height: 1.15,
                            ),
                          ),

                          const SizedBox(height: 10),

                          Text(
                            'Learn • Grow • Succeed',
                            style: TextStyle(
                              fontSize: 10,
                              color: Colors.white.withOpacity(0.90),
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(width: 8),

                    const _GlassEducationIcon(),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// =====================================================
// EDUCATIONAL BANNER GLASS ICON
// =====================================================

class _GlassEducationIcon extends StatelessWidget {
  const _GlassEducationIcon();

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 96,
      height: 108,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Container(
            width: 96,
            height: 96,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: LinearGradient(
                colors: [
                  Colors.white.withOpacity(0.25),
                  Colors.white.withOpacity(0.06),
                ],
              ),
              border: Border.all(color: Colors.white.withOpacity(0.40)),
            ),
          ),

          const Positioned(
            bottom: 10,
            child: Icon(Icons.menu_book_rounded, size: 68, color: Colors.white),
          ),

          const Positioned(
            top: 2,
            child: Icon(
              Icons.school_rounded,
              size: 68,
              color: GlassColors.gold,
              shadows: [
                Shadow(
                  color: Color(0x6600264D),
                  blurRadius: 8,
                  offset: Offset(0, 5),
                ),
              ],
            ),
          ),

          const Positioned(
            top: 4,
            right: 1,
            child: Icon(
              Icons.auto_awesome_rounded,
              size: 16,
              color: Color(0xFFFFEBA0),
            ),
          ),

          const Positioned(
            bottom: 16,
            left: 0,
            child: Icon(
              Icons.auto_awesome_rounded,
              size: 12,
              color: Color(0xFFFFEBA0),
            ),
          ),
        ],
      ),
    );
  }
}

// =====================================================
// LIQUID WAVE PAINTER
// =====================================================

class _LiquidWavePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final wave = Path()
      ..moveTo(0, size.height * 0.90)
      ..quadraticBezierTo(
        size.width * 0.28,
        size.height * 0.30,
        size.width * 0.55,
        size.height * 0.77,
      )
      ..quadraticBezierTo(
        size.width * 0.80,
        size.height * 1.12,
        size.width,
        size.height * 0.46,
      )
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();

    canvas.drawPath(
      wave,
      Paint()
        ..color = Colors.white.withOpacity(0.10)
        ..style = PaintingStyle.fill,
    );

    final highlight = Path()
      ..moveTo(0, size.height)
      ..quadraticBezierTo(
        size.width * 0.30,
        size.height * 0.60,
        size.width * 0.60,
        size.height * 0.91,
      )
      ..quadraticBezierTo(
        size.width * 0.82,
        size.height,
        size.width,
        size.height * 0.68,
      );

    canvas.drawPath(
      highlight,
      Paint()
        ..color = Colors.white.withOpacity(0.30)
        ..strokeWidth = 1
        ..style = PaintingStyle.stroke,
    );
  }

  @override
  bool shouldRepaint(covariant _LiquidWavePainter oldDelegate) {
    return false;
  }
}

// =====================================================
// COMPACT LIQUID GLASS SUBJECT CARD
// =====================================================

class _LiquidSubjectCard extends StatefulWidget {
  final VisionSubject subject;
  final bool isDark;
  final VoidCallback onTap;

  const _LiquidSubjectCard({
    required this.subject,
    required this.isDark,
    required this.onTap,
  });

  @override
  State<_LiquidSubjectCard> createState() => _LiquidSubjectCardState();
}

class _LiquidSubjectCardState extends State<_LiquidSubjectCard> {
  bool pressed = false;

  @override
  Widget build(BuildContext context) {
    final subject = widget.subject;
    final isDark = widget.isDark;

    return AnimatedScale(
      scale: pressed ? 0.96 : 1,
      duration: const Duration(milliseconds: 150),
      curve: Curves.easeOut,
      child: _GlassContainer(
        isDark: isDark,
        radius: 20,
        padding: EdgeInsets.zero,
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            borderRadius: BorderRadius.circular(20),
            onTap: widget.onTap,
            onHighlightChanged: (value) {
              setState(() {
                pressed = value;
              });
            },
            splashColor: subject.color.withOpacity(0.08),
            highlightColor: subject.color.withOpacity(0.04),
            child: Padding(
              padding: const EdgeInsets.all(10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      // SOFT 3D GLASS ICON

                      _SubjectGlassIcon(subject: subject),

                      const Spacer(),

                      // GLASS ARROW
                      Container(
                        width: 26,
                        height: 26,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: isDark
                              ? Colors.white.withOpacity(0.08)
                              : subject.lightColor.withOpacity(0.85),
                          border: Border.all(
                            color: Colors.white.withOpacity(0.30),
                          ),
                        ),
                        child: Icon(
                          Icons.north_east_rounded,
                          size: 13,
                          color: isDark ? subject.gradientColor : subject.color,
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 7),

                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          subject.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                            color: isDark ? Colors.white : GlassColors.navy,
                          ),
                        ),

                        const SizedBox(height: 2),

                        Text(
                          subject.hindiName,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w500,
                            color: isDark
                                ? GlassColors.darkText
                                : GlassColors.lightText,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// =====================================================
// PREMIUM SUBJECT GLASS ICON
// =====================================================

class _SubjectGlassIcon extends StatelessWidget {
  final VisionSubject subject;

  const _SubjectGlassIcon({required this.subject});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 47,
      height: 47,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [subject.lightColor, subject.gradientColor],
        ),
        border: Border.all(color: Colors.white.withOpacity(0.85), width: 1.2),
        boxShadow: [
          BoxShadow(
            color: subject.color.withOpacity(0.16),
            blurRadius: 7,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(15),
        child: Stack(
          alignment: Alignment.center,
          children: [
            // GLASS SHINE

            Positioned(
              top: -16,
              left: -8,
              child: Container(
                width: 65,
                height: 37,
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.28),
                  borderRadius: BorderRadius.circular(50),
                ),
              ),
            ),

            // HINDI AND ENGLISH LETTER ICONS
            if (subject.id == 'hindi')
              Text(
                'अ',
                style: TextStyle(
                  fontSize: 29,
                  fontWeight: FontWeight.w800,
                  color: subject.color,
                ),
              )
            else if (subject.id == 'english')
              Text(
                'Aa',
                style: TextStyle(
                  fontSize: 25,
                  fontWeight: FontWeight.w800,
                  color: subject.color,
                ),
              )
            else
              Icon(subject.icon, size: 28, color: subject.color),

            // SANSKRIT USES BOOK ICON ONLY
          ],
        ),
      ),
    );
  }
}

// =====================================================
// BRAND FOOTER
// =====================================================

class _BrandFooter extends StatelessWidget {
  final bool isDark;

  const _BrandFooter({required this.isDark});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(width: 18, height: 2, color: GlassColors.gold),

              const SizedBox(width: 8),

              Flexible(
                child: Text(
                  'LEARN • GROW • SUCCEED',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 1,
                    color: isDark ? const Color(0xFFDCE8F7) : GlassColors.navy,
                  ),
                ),
              ),

              const SizedBox(width: 8),

              Container(width: 18, height: 2, color: GlassColors.gold),
            ],
          ),

          const SizedBox(height: 6),

          Text(
            'Empowering Young Minds',
            style: TextStyle(
              fontSize: 10,
              color: isDark ? GlassColors.darkText : GlassColors.lightText,
            ),
          ),
        ],
      ),
    );
  }
}

// =====================================================
// NAVIGATION ITEM MODEL
// =====================================================

class _VisionNavItem {
  final String id;
  final String label;
  final IconData icon;
  final IconData activeIcon;

  const _VisionNavItem({
    required this.id,
    required this.label,
    required this.icon,
    required this.activeIcon,
  });
}

// =====================================================
// FLOATING LIQUID GLASS BOTTOM NAVIGATION
// =====================================================

class GlassBottomNavigation extends StatelessWidget {
  final bool isDark;
  final bool isTestVisible;
  final bool isSubjectsVisible;
  final ValueChanged<String>? onNavigationTap;
  final String currentTabId;

  const GlassBottomNavigation({
    super.key,
    required this.isDark,
    required this.isTestVisible,
    this.isSubjectsVisible = false,
    this.onNavigationTap,
    this.currentTabId = 'home',
  });

  @override
  Widget build(BuildContext context) {
    final items = <_VisionNavItem>[
      const _VisionNavItem(
        id: 'home',
        label: 'होम',
        icon: Icons.home_outlined,
        activeIcon: Icons.home_rounded,
      ),

      if (isSubjectsVisible)
        const _VisionNavItem(
          id: 'subjects',
          label: 'विषय',
          icon: Icons.grid_view_outlined,
          activeIcon: Icons.grid_view_rounded,
        ),

      if (isTestVisible)
        const _VisionNavItem(
          id: 'test',
          label: 'परीक्षा',
          icon: Icons.assignment_outlined,
          activeIcon: Icons.assignment_rounded,
        ),

      const _VisionNavItem(
        id: 'progress',
        label: 'प्रगति',
        icon: Icons.bar_chart_outlined,
        activeIcon: Icons.bar_chart_rounded,
      ),

      const _VisionNavItem(
        id: 'profile',
        label: 'प्रोफाइल',
        icon: Icons.person_outline_rounded,
        activeIcon: Icons.person_rounded,
      ),
    ];

    return SafeArea(
      top: false,
      minimum: const EdgeInsets.fromLTRB(12, 4, 12, 10),
      child: _GlassContainer(
        isDark: isDark,
        radius: 24,
        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 6),
        child: Row(
          children: items.map((item) {
            final isActive = item.id == currentTabId;

            final color = isActive
                ? isDark
                      ? GlassColors.gold
                      : GlassColors.navy
                : isDark
                ? GlassColors.darkText
                : GlassColors.lightText;

            return Expanded(
              child: Material(
                color: Colors.transparent,
                child: InkWell(
                  borderRadius: BorderRadius.circular(16),
                  onTap: () {
                    onNavigationTap?.call(item.id);
                  },
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 3),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        AnimatedContainer(
                          duration: const Duration(milliseconds: 250),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(13),
                            gradient: isActive
                                ? LinearGradient(
                                    colors: isDark
                                        ? const [
                                            Color(0xFF345675),
                                            Color(0xFF24435F),
                                          ]
                                        : const [
                                            Color(0xFFE8F1FF),
                                            Color(0xFFD4E4F8),
                                          ],
                                  )
                                : null,
                          ),
                          child: Icon(
                            isActive ? item.activeIcon : item.icon,
                            color: color,
                            size: 23,
                          ),
                        ),

                        const SizedBox(height: 4),

                        Text(
                          item.label,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: isActive
                                ? FontWeight.w700
                                : FontWeight.w500,
                            color: color,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          }).toList(),
        ),
      ),
    );
  }
}
