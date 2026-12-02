import 'package:flutter/material.dart';
import 'package:quiz_master/presentations/apps/app_localization_config.dart';
import 'package:quiz_master/presentations/apps/app_theme.dart';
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
      theme: buildAppTheme(
        seedColor: settingsController.settings.themeSeedColor,
        brightness: Brightness.light,
      ),
      darkTheme: buildAppTheme(
        seedColor: settingsController.settings.themeSeedColor,
        brightness: Brightness.dark,
      ),
      themeMode: settingsController.settings.themeMode,
      locale: settingsController.settings.locale,
      localeResolutionCallback: resolveAppLocale,
      supportedLocales: appSupportedLocales,
      localizationsDelegates: appLocalizationDelegates,
      home: HomeScreen(settingsController: settingsController),
    ),
  );
}
