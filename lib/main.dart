import 'package:flutter/material.dart';
import 'package:material_ui/material_ui.dart';

import 'app.dart';
import 'design_system/theme_controller.dart';
import 'services/local_learning_store.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const VisionClassApp());
}
