import 'package:material_ui/material_ui.dart';

abstract final class VisionMotion {
  static const fast = Duration(milliseconds: 200);
  static const standard = Duration(milliseconds: 260);
  static const slow = Duration(milliseconds: 300);
}

class VisionPageTransitionsBuilder extends PageTransitionsBuilder {
  const VisionPageTransitionsBuilder();

  @override
  Widget buildTransitions<T>(
    PageRoute<T> route,
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    if (MediaQuery.maybeOf(context)?.disableAnimations ?? false) return child;
    final offset = Tween<Offset>(
      begin: const Offset(0.03, 0.02),
      end: Offset.zero,
    ).chain(CurveTween(curve: Curves.easeOutCubic));
    return FadeTransition(
      opacity: CurvedAnimation(parent: animation, curve: Curves.easeOut),
      child: SlideTransition(position: animation.drive(offset), child: child),
    );
  }
}
