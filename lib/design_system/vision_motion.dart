import 'package:material_ui/material_ui.dart';

abstract final class VisionMotion {
  static const fast = Duration(milliseconds: 180);
  static const standard = Duration(milliseconds: 220);
  static const slow = Duration(milliseconds: 250);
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
  ) => child;
}
