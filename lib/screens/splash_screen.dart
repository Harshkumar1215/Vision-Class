import 'dart:async';
import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../design_system/theme_controller.dart';
import '../services/local_learning_store.dart';

const _navy = Color(0xFF17383E);
const _sage = Color(0xFF729986);
const _sageText = Color(0xFF45675B);
const _gold = Color(0xFFD4AF37);

class SplashScreen extends StatefulWidget {
  const SplashScreen({
    super.key,
    required this.nextScreen,
    this.firstFrameRasterized,
  });

  final Widget nextScreen;
  final Future<void>? firstFrameRasterized;

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  static const _staticBrandingDuration = Duration(milliseconds: 1200);
  static const _brandingDuration = Duration(milliseconds: 2800);

  late final _animation = AnimationController(
    vsync: this,
    duration: _brandingDuration,
    animationBehavior: AnimationBehavior.preserve,
  );
  late final _logoScale = Tween<double>(begin: 0.78, end: 1).animate(
    _animation.drive(
      CurveTween(curve: const Interval(0, 0.34, curve: Curves.easeOutBack)),
    ),
  );
  late final _brandReveal = _animation.drive(
    CurveTween(curve: const Interval(0.25, 0.58, curve: Curves.easeOut)),
  );

  @override
  void initState() {
    super.initState();
    _startupLog('Flutter splash mounted');
    final session = _initializeOfflineSession();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _startupLog('Flutter splash first frame built');
      unawaited(_openHome(session));
    });
  }

  Future<void> _openHome(Future<void> session) async {
    await Future.wait([
      session,
      widget.firstFrameRasterized ??
          WidgetsBinding.instance.waitUntilFirstFrameRasterized,
    ]);
    if (!mounted) return;
    _startupLog('Flutter splash first frame rasterized');
    final reduceMotion =
        MediaQuery.disableAnimationsOf(context) ||
        VisionThemeController.instance.reducedMotion.value;
    _startupLog('Reduced Motion: $reduceMotion');
    if (reduceMotion) {
      _animation.value = 1;
      _startupLog('Static branding shown');
      await Future<void>.delayed(_staticBrandingDuration);
    } else {
      _startupLog('Starting 2800 ms branding animation');
      try {
        await Future.wait([
          _animation.forward().orCancel,
          Future<void>.delayed(_brandingDuration),
        ], eagerError: true);
      } on TickerCanceled {
        return;
      }
      _startupLog('Branding animation completed');
    }
    if (!mounted) return;

    _startupLog('Opening Home after branding');
    Navigator.of(context).pushAndRemoveUntil<void>(
      PageRouteBuilder<void>(
        settings: const RouteSettings(name: '/home'),
        transitionDuration: reduceMotion
            ? Duration.zero
            : const Duration(milliseconds: 600),
        pageBuilder: (_, _, _) {
          _startupLog('Home route built');
          return widget.nextScreen;
        },
        transitionsBuilder: (_, animation, _, child) =>
            FadeTransition(opacity: animation, child: child),
      ),
      (_) => false,
    );
  }

  void _startupLog(String message) {
    assert(() {
      debugPrint('[VisionStartup] $message');
      return true;
    }());
  }

  Future<void> _initializeOfflineSession() async {
    try {
      final preferences = await SharedPreferences.getInstance();
      if (preferences.getInt('selected_class') != 10) {
        await preferences.setInt('selected_class', 10);
      }
      if (preferences.getBool('class_selected') != true) {
        await preferences.setBool('class_selected', true);
      }
      final settings = await LocalLearningStore().loadSettings();
      if (mounted) VisionThemeController.instance.applyPreferences(settings);
    } catch (error) {
      debugPrint('Could not initialize offline preferences: $error');
    }
  }

  @override
  void dispose() {
    _animation.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: DecoratedBox(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Colors.white, Color(0xFFF1F7F3), Color(0xFFE0EDE5)],
          ),
        ),
        child: SafeArea(
          child: LayoutBuilder(
            builder: (context, constraints) {
              final orbitSize = math.min(
                260.0,
                math.min(
                  constraints.maxWidth * 0.72,
                  constraints.maxHeight * 0.43,
                ),
              );
              return SingleChildScrollView(
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    minWidth: constraints.maxWidth,
                    minHeight: constraints.maxHeight,
                  ),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 24,
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        Column(
                          children: [
                            SizedBox.square(
                              dimension: orbitSize,
                              child: Stack(
                                alignment: Alignment.center,
                                children: [
                                  Positioned.fill(
                                    child: RepaintBoundary(
                                      child: CustomPaint(
                                        painter: _VisionOrbitPainter(
                                          _animation,
                                        ),
                                      ),
                                    ),
                                  ),
                                  ScaleTransition(
                                    scale: _logoScale,
                                    child: Container(
                                      width: orbitSize / 2,
                                      height: orbitSize / 2,
                                      padding: const EdgeInsets.all(8),
                                      decoration: BoxDecoration(
                                        color: Colors.white,
                                        shape: BoxShape.circle,
                                        border: Border.all(
                                          color: _gold,
                                          width: 1.5,
                                        ),
                                        boxShadow: [
                                          BoxShadow(
                                            color: _sage.withValues(
                                              alpha: 0.25,
                                            ),
                                            blurRadius: 28,
                                            offset: const Offset(0, 10),
                                          ),
                                        ],
                                      ),
                                      child: ClipOval(
                                        child: Image.asset(
                                          'lib/logo.png',
                                          fit: BoxFit.contain,
                                          excludeFromSemantics: true,
                                          errorBuilder: (_, _, _) => const Icon(
                                            Icons.school_rounded,
                                            color: _navy,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            FadeTransition(
                              opacity: _brandReveal,
                              child: SlideTransition(
                                position: _brandReveal.drive(
                                  Tween(
                                    begin: const Offset(0, 0.18),
                                    end: Offset.zero,
                                  ),
                                ),
                                child: const Column(
                                  children: [
                                    Text.rich(
                                      TextSpan(
                                        text: 'VISION ',
                                        children: [
                                          TextSpan(
                                            text: 'CLASS',
                                            style: TextStyle(color: _sageText),
                                          ),
                                        ],
                                      ),
                                      textAlign: TextAlign.center,
                                      style: TextStyle(
                                        color: _navy,
                                        fontSize: 32,
                                        fontWeight: FontWeight.w800,
                                        letterSpacing: 1.2,
                                      ),
                                    ),
                                    SizedBox(height: 8),
                                    Text(
                                      'Learn • Grow • Succeed',
                                      textAlign: TextAlign.center,
                                      style: TextStyle(
                                        color: _sageText,
                                        letterSpacing: 1.4,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 20),
                        Column(
                          children: [
                            const Text(
                              'Your Vision. Your Future.',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: _navy,
                                fontSize: 20,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(height: 6),
                            const Text(
                              'Bihar Board',
                              style: TextStyle(color: _sageText),
                            ),
                            const SizedBox(height: 22),
                            Container(
                              width: 110,
                              height: 3,
                              clipBehavior: Clip.antiAlias,
                              decoration: BoxDecoration(
                                color: const Color(0xFFD5E3DB),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: AnimatedBuilder(
                                animation: _animation,
                                child: const DecoratedBox(
                                  decoration: BoxDecoration(
                                    gradient: LinearGradient(
                                      colors: [_navy, _sage, _gold],
                                    ),
                                  ),
                                ),
                                builder: (context, child) => Align(
                                  alignment: Alignment.centerLeft,
                                  child: FractionallySizedBox(
                                    widthFactor: _animation.value,
                                    heightFactor: 1,
                                    child: child,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(height: 12),
                            const Text(
                              'Preparing your learning space…',
                              textAlign: TextAlign.center,
                              style: TextStyle(color: _sageText, fontSize: 12),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}

class _VisionOrbitPainter extends CustomPainter {
  _VisionOrbitPainter(this.animation) : super(repaint: animation);

  final Animation<double> animation;

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final radius = size.shortestSide / 2;
    final paint = Paint()
      ..color = _sage.withValues(alpha: 0.2)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1
      ..strokeCap = StrokeCap.round;

    for (final ring in [0.63, 0.79, 0.94]) {
      canvas.drawCircle(center, radius * ring, paint);
    }

    final angle = animation.value * math.pi * 2;
    paint
      ..color = _gold
      ..strokeWidth = 2;
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius * 0.79),
      angle,
      math.pi / 2,
      false,
      paint,
    );
    paint
      ..color = _sage
      ..strokeWidth = 1.5;
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius * 0.94),
      -angle,
      math.pi / 3,
      false,
      paint,
    );
  }

  @override
  bool shouldRepaint(covariant _VisionOrbitPainter oldDelegate) =>
      oldDelegate.animation != animation;
}
