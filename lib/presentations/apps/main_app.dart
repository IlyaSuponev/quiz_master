import 'package:flutter/material.dart';
import 'package:quiz_master/presentations/controllers/settings_controller.dart';
import 'package:quiz_master/presentations/screens/main/home_screen.dart';

class MainApp extends StatelessWidget {
  const MainApp({super.key, required this.settingsController});

  final SettingsController settingsController;

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: settingsController,
    builder: (context, _) => MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData.light(useMaterial3: true),
      darkTheme: ThemeData.dark(useMaterial3: true),
      themeMode: settingsController.settings.themeMode,
      home: HomeScreen(settingsController: settingsController),
    ),
  );
}
