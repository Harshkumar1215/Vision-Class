import 'package:material_ui/material_ui.dart';

class VisionThemeController extends ValueNotifier<ThemeMode> {
  VisionThemeController._() : super(ThemeMode.system);
  static final instance = VisionThemeController._();
  final reducedMotion = ValueNotifier<bool>(false);

  void applyPreferences(Map<String, dynamic> settings) {
    setTheme(settings['theme'] as String? ?? 'system');
    reducedMotion.value = settings['reducedMotion'] == true;
  }

  void setTheme(String value) {
    this.value = switch (value) {
      'light' => ThemeMode.light,
      'dark' => ThemeMode.dark,
      _ => ThemeMode.system,
    };
  }
}
