import 'dart:async';

import 'package:flutter/material.dart';
import 'package:material_ui/material_ui.dart';

import 'app.dart';
import 'services/rewarded_hint_ad_manager.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const VisionClassApp());
  unawaited(AdMobConsentManager.instance.initialize());
}
