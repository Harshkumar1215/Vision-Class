import 'dart:async';
import 'dart:ui';

import 'package:material_ui/material_ui.dart';

import '../design_system/vision_colors.dart';
import '../design_system/vision_feedback.dart';

import 'math_chapter_list_screen.dart';
import 'science_chapter_list_screen.dart';

// =====================================================
// VISION CLASS - SIGNATURE LIQUID GLASS THEME
// =====================================================

class GlassColors {
  static const navy = VisionColors.primaryText;
  static const gold = VisionColors.warmGold;
  static const red = VisionColors.error;
  static const blue = VisionColors.oceanBlue;

  static const lightBackground = VisionColors.appBackground;
  static const lightGlass = VisionColors.cardBackground;

  static const darkBackground = VisionColors.darkBackground;
  static const darkGlass = VisionColors.darkCard;

  static const lightText = VisionColors.secondaryText;
  static const darkText = VisionColors.darkSecondaryText;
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
    color: VisionColors.oceanBlue,
    lightColor: VisionColors.softBlue,
    gradientColor: Color(0xFFC7DDE8),
  );

  final science = const VisionSubject(
    id: 'science',
    name: 'Science',
    hindiName: 'विज्ञान',
    icon: Icons.science_rounded,
    color: VisionColors.sageGreen,
    lightColor: VisionColors.softMint,
    gradientColor: Color(0xFFC3D9CC),
  );

  final hindi = const VisionSubject(
    id: 'hindi',
    name: 'Hindi',
    hindiName: 'हिन्दी',
    icon: Icons.translate_rounded,
    color: VisionColors.error,
    lightColor: Color(0xFFF6E7E4),
    gradientColor: Color(0xFFE8C9C4),
  );

  final english = const VisionSubject(
    id: 'english',
    name: 'English',
    hindiName: 'अंग्रेज़ी',
    icon: Icons.abc_rounded,
    color: VisionColors.purple,
    lightColor: VisionColors.softLavender,
    gradientColor: Color(0xFFD3CEE3),
  );

  final sanskrit = const VisionSubject(
    id: 'sanskrit',
    name: 'Sanskrit',
    hindiName: 'संस्कृत',
    icon: Icons.menu_book_rounded,
    color: VisionColors.orange,
    lightColor: VisionColors.softCream,
    gradientColor: Color(0xFFEAD5B2),
  );

  final history = const VisionSubject(
    id: 'history',
    name: 'History',
    hindiName: 'इतिहास',
    icon: Icons.history_edu_rounded,
    color: Color(0xFF8A6B2C),
    lightColor: Color(0xFFF5EDCF),
    gradientColor: Color(0xFFE2D49F),
  );
  final geography = const VisionSubject(
    id: 'geography',
    name: 'Geography',
    hindiName: 'भूगोल',
    icon: Icons.map_outlined,
    color: VisionColors.success,
    lightColor: VisionColors.softMint,
    gradientColor: Color(0xFFC3D9CC),
  );
  final civics = const VisionSubject(
    id: 'civics',
    name: 'Civics',
    hindiName: 'राजनीति विज्ञान',
    icon: Icons.account_balance_outlined,
    color: VisionColors.purple,
    lightColor: VisionColors.softLavender,
    gradientColor: Color(0xFFD3CEE3),
  );
  final economics = const VisionSubject(
    id: 'economics',
    name: 'Economics',
    hindiName: 'अर्थशास्त्र',
    icon: Icons.currency_rupee_rounded,
    color: VisionColors.sageGreen,
    lightColor: VisionColors.softMint,
    gradientColor: Color(0xFFC3D9CC),
  );
  final disaster = const VisionSubject(
    id: 'disaster_management',
    name: 'Disaster Management',
    hindiName: 'आपदा प्रबंधन',
    icon: Icons.warning_amber_rounded,
    color: VisionColors.error,
    lightColor: Color(0xFFF6E7E4),
    gradientColor: Color(0xFFE8C9C4),
  );

  return [
    math,
    science,
    hindi,
    english,
    sanskrit,
    history,
    geography,
    civics,
    economics,
    disaster,
  ];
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
  late final PageController _quoteController;
  Timer? _quoteTimer;
  int _quoteIndex = 0;

  static const _quotes = [
    (
      'उठो, जागो और तब तक मत रुको, जब तक लक्ष्य प्राप्त न हो जाए।',
      'स्वामी विवेकानंद',
    ),
    (
      'शिक्षा सबसे शक्तिशाली हथियार है, जिससे आप दुनिया बदल सकते हैं।',
      'नेल्सन मंडेला',
    ),
    (
      'सपने वे नहीं हैं जो आप सोते समय देखते हैं, सपने वे हैं जो आपको सोने नहीं देते।',
      'डॉ. ए.पी.जे. अब्दुल कलाम',
    ),
    (
      'जीवन साइकिल चलाने जैसा है। संतुलन बनाए रखने के लिए आगे बढ़ते रहना पड़ता है।',
      'अल्बर्ट आइंस्टीन',
    ),
    ('हजारों मील की यात्रा एक कदम से शुरू होती है।', 'लाओ त्से'),
    (
      'अपने जीवन को ऐसे जियो जैसे कल मरना हो, और ऐसे सीखो जैसे हमेशा जीवित रहना हो।',
      'महात्मा गांधी',
    ),
    (
      'इससे कोई फर्क नहीं पड़ता कि आप कितनी धीरे चलते हैं, जब तक आप रुकते नहीं हैं।',
      'कन्फ्यूशियस',
    ),
    ('शिक्षित बनो, संगठित रहो और संघर्ष करो।', 'डॉ. बी.आर. आंबेडकर'),
    (
      'कर्म करने में ही तुम्हारा अधिकार है, उसके फल में नहीं।',
      'श्रीकृष्ण — भगवद्गीता, 2.47',
    ),
    ('हमेशा असंभव लगता है, जब तक वह पूरा नहीं हो जाता।', 'नेल्सन मंडेला'),
  ];

  @override
  void initState() {
    super.initState();
    selectedClass = widget.initialClass;
    _quoteController = PageController();
    _quoteTimer = Timer.periodic(const Duration(seconds: 10), (_) {
      if (!mounted || !_quoteController.hasClients) return;

      final nextIndex = (_quoteIndex + 1) % _quotes.length;
      _quoteController.animateToPage(
        nextIndex,
        duration: const Duration(milliseconds: 400),
        curve: Curves.easeInOut,
      );
    });
  }

  @override
  void dispose() {
    _quoteTimer?.cancel();
    _quoteController.dispose();
    super.dispose();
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
                        VisionColors.softCream,
                        GlassColors.gold,
                        VisionColors.softCream,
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

                            const SizedBox(height: 34),

                            _buildMotivationalQuote(),

                            const SizedBox(height: 22),

                            _buildQuickActions(context),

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
                  fontSize: 12,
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
                  fontSize: 24,
                  fontWeight: FontWeight.w800,
                  color: isDark ? Colors.white : GlassColors.navy,
                ),
              ),

              const SizedBox(height: 3),

              Text(
                'Bihar Board',
                style: TextStyle(
                  fontSize: 14,
                  color: isDark ? GlassColors.darkText : GlassColors.lightText,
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

  Widget _buildMotivationalQuote() {
    return _GlassContainer(
      isDark: isDark,
      radius: 18,
      padding: const EdgeInsets.fromLTRB(14, 10, 14, 10),
      child: Column(
        children: [
          SizedBox(
            height: 96,
            child: PageView.builder(
              controller: _quoteController,
              onPageChanged: (index) => setState(() => _quoteIndex = index),
              itemCount: _quotes.length,
              itemBuilder: (context, index) {
                final quote = _quotes[index];
                return Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(
                          Icons.format_quote_rounded,
                          size: 22,
                          color: isDark ? GlassColors.gold : GlassColors.navy,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            quote.$1,
                            maxLines: 3,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              height: 1.25,
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                              color: isDark ? Colors.white : GlassColors.navy,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Align(
                      alignment: Alignment.centerRight,
                      child: Text(
                        '— ${quote.$2}',
                        textAlign: TextAlign.right,
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: isDark
                              ? GlassColors.darkText
                              : GlassColors.lightText,
                        ),
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
          const SizedBox(height: 4),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(
              _quotes.length,
              (index) => AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                margin: const EdgeInsets.symmetric(horizontal: 2),
                width: _quoteIndex == index ? 12 : 5,
                height: 5,
                decoration: BoxDecoration(
                  color: _quoteIndex == index
                      ? (isDark ? GlassColors.gold : GlassColors.navy)
                      : (isDark
                            ? GlassColors.darkText
                            : GlassColors.lightText.withOpacity(0.35)),
                  borderRadius: BorderRadius.circular(999),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildQuickActions(BuildContext context) {
    final actions = [
      (
        title: 'दैनिक चुनौती',
        subtitle: 'हर दिन 20 प्रश्न',
        icon: Icons.bolt_rounded,
        color: GlassColors.gold,
        surfaceColor: VisionColors.softCream,
        route: '/student/daily-challenge',
      ),
      (
        title: 'गलत प्रश्न',
        subtitle: 'स्मार्ट संशोधन',
        icon: Icons.replay_circle_filled_rounded,
        color: VisionColors.sageGreen,
        surfaceColor: VisionColors.softMint,
        route: '/student/incorrect-practice',
      ),
    ];

    return LayoutBuilder(
      builder: (context, constraints) {
        return GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: actions.length,
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            mainAxisSpacing: 12,
            crossAxisSpacing: 12,
            mainAxisExtent: 112,
          ),
          itemBuilder: (context, index) {
            final action = actions[index];
            return _GlassContainer(
              isDark: isDark,
              radius: 16,
              surfaceColor: action.surfaceColor,
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
              child: InkWell(
                onTap: () => Navigator.pushNamed(context, action.route),
                borderRadius: BorderRadius.circular(16),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Container(
                      width: 42,
                      height: 42,
                      decoration: BoxDecoration(
                        color: action.color.withOpacity(isDark ? 0.16 : 0.12),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(action.icon, color: action.color, size: 24),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        mainAxisAlignment: MainAxisAlignment.center,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            action.title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w800,
                              color: isDark ? Colors.white : GlassColors.navy,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            action.subtitle,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 11,
                              height: 1.25,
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
  final Color? surfaceColor;

  const _GlassContainer({
    required this.child,
    required this.isDark,
    this.radius = 20,
    this.padding = const EdgeInsets.all(12),
    this.surfaceColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(radius),
        border: Border.all(
          color: isDark ? VisionColors.darkBorder : VisionColors.cardBorder,
        ),
        boxShadow: [
          BoxShadow(
            color: isDark
                ? Colors.black.withOpacity(0.12)
                : GlassColors.navy.withOpacity(0.035),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(radius),
        child: Container(
          padding: padding,
          color: isDark
              ? GlassColors.darkGlass
              : surfaceColor ?? GlassColors.lightGlass,
          child: child,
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
                        VisionColors.darkBackground,
                        VisionColors.darkSecondarySurface,
                      ]
                    : const [
                        VisionColors.appBackground,
                        VisionColors.secondarySurface,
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
            color: VisionColors.softBlue.withOpacity(isDark ? 0.05 : 0.35),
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
    return Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          color: isDark ? GlassColors.darkGlass : GlassColors.lightGlass,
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
                                    ? VisionColors.darkSage
                                    : VisionColors.sageGreen,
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
                              style: TextStyle(color: VisionColors.warmGold),
                            ),
                            const TextSpan(text: ' Grow '),
                            const TextSpan(
                              text: '•',
                              style: TextStyle(color: VisionColors.warmGold),
                            ),
                            const TextSpan(text: ' Succeed'),
                          ],
                        ),
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: isDark
                              ? VisionColors.darkSecondaryText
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
        border: Border.all(
          color: isDark ? VisionColors.darkBorder : VisionColors.cardBorder,
        ),
        boxShadow: [
          BoxShadow(
            color: GlassColors.navy.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(22),
        child: Container(
          constraints: const BoxConstraints(minHeight: 142),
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
                    color: VisionColors.sageGreen.withOpacity(0.07),
                    border: Border.all(
                      color: VisionColors.sageGreen.withOpacity(0.08),
                    ),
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
                    color: VisionColors.warmGold.withOpacity(0.10),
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
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 1.2,
                              color: isDark
                                  ? VisionColors.darkSage
                                  : VisionColors.sageGreen,
                            ),
                          ),

                          const SizedBox(height: 9),

                          Text(
                            'Your Vision.',
                            style: TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.w900,
                              color: isDark
                                  ? VisionColors.darkPrimaryText
                                  : VisionColors.primaryText,
                              height: 1.15,
                            ),
                          ),

                          Text(
                            'Your Future.',
                            style: TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.w900,
                              color: isDark
                                  ? VisionColors.darkSage
                                  : VisionColors.oceanBlue,
                              height: 1.15,
                            ),
                          ),

                          const SizedBox(height: 10),

                          Text(
                            'Learn • Grow • Succeed',
                            style: TextStyle(
                              fontSize: 14,
                              color: isDark
                                  ? VisionColors.darkSecondaryText
                                  : VisionColors.secondaryText,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(width: 8),

                    _GlassEducationIcon(isDark: isDark),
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
  const _GlassEducationIcon({required this.isDark});

  final bool isDark;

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
                  VisionColors.sageGreen.withOpacity(0.16),
                  VisionColors.oceanBlue.withOpacity(0.06),
                ],
              ),
              border: Border.all(
                color: VisionColors.sageGreen.withOpacity(0.18),
              ),
            ),
          ),

          const Positioned(
            bottom: 10,
            child: Icon(
              Icons.menu_book_rounded,
              size: 68,
              color: isDark ? VisionColors.darkPrimary : VisionColors.oceanBlue,
            ),
          ),

          const Positioned(
            top: 2,
            child: Icon(
              Icons.school_rounded,
              size: 68,
              color: VisionColors.warmGold,
              shadows: [
                Shadow(
                  color: Color(0x33203A45),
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
              color: VisionColors.warmGold,
            ),
          ),

          const Positioned(
            bottom: 16,
            left: 0,
            child: Icon(
              Icons.auto_awesome_rounded,
              size: 12,
              color: VisionColors.warmGold,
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
        ..color = VisionColors.sageGreen.withOpacity(0.07)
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
        ..color = VisionColors.sageGreen.withOpacity(0.16)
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
  final bool isSubjectsVisible;
  final bool isTestVisible;
  final ValueChanged<String>? onNavigationTap;
  final String currentTabId;

  const GlassBottomNavigation({
    super.key,
    required this.isDark,
    this.isSubjectsVisible = false,
    this.isTestVisible = false,
    this.onNavigationTap,
    this.currentTabId = 'home',
  });

  @override
  Widget build(BuildContext context) {
    final items = <_VisionNavItem>[
      const _VisionNavItem(
        id: 'home',
        label: 'Home',
        icon: Icons.home_outlined,
        activeIcon: Icons.home_rounded,
      ),

      if (isSubjectsVisible)
        const _VisionNavItem(
          id: 'subjects',
          label: 'Subjects',
          icon: Icons.grid_view_outlined,
          activeIcon: Icons.grid_view_rounded,
        ),

      if (isTestVisible)
        const _VisionNavItem(
          id: 'exam',
          label: 'Exam',
          icon: Icons.assignment_outlined,
          activeIcon: Icons.assignment_rounded,
        ),

      const _VisionNavItem(
        id: 'settings',
        label: 'Settings',
        icon: Icons.settings_outlined,
        activeIcon: Icons.settings_rounded,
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
