import 'package:material_ui/material_ui.dart';

class VisionThemeController extends ValueNotifier<ThemeMode> {
  VisionThemeController._() : super(ThemeMode.system);
  static final instance = VisionThemeController._();

  void setTheme(String value) {
    this.value = switch (value) {
      'light' => ThemeMode.light,
      'dark' => ThemeMode.dark,
      _ => ThemeMode.system,
    };
  }
}
