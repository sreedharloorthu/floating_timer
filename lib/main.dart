import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'services/overlay_service.dart';
import 'services/settings_controller.dart';
import 'services/settings_repository.dart';
import 'ui/overlay_timer_screen.dart';
import 'ui/settings_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final prefs = await SharedPreferences.getInstance();
  final repository = SettingsRepository(prefs);
  final controller = SettingsController(repository, repository.load());
  runApp(FloatingTimerApp(controller: controller));
}

@pragma('vm:entry-point')
void overlayMain() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const OverlayTimerApp());
}

class FloatingTimerApp extends StatelessWidget {
  const FloatingTimerApp({super.key, required this.controller});

  final SettingsController controller;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Floating Timer',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.teal),
        useMaterial3: true,
      ),
      home: SettingsScreen(
        controller: controller,
        overlayService: OverlayService(),
      ),
    );
  }
}
