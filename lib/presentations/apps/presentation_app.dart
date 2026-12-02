import 'dart:io';

import 'package:flutter/material.dart';
import 'package:quiz_master/data/database/isar_database.dart';
import 'package:quiz_master/presentations/apps/app_localization_config.dart';
import 'package:quiz_master/domain/models/presentation_style.dart';
import 'package:quiz_master/presentations/apps/app_theme.dart';
import 'package:quiz_master/presentations/apps/projector_parent_guard.dart';
import 'package:quiz_master/data/repositories/isar_game_session_repository.dart';
import 'package:quiz_master/presentations/screens/presentation/presentation_screen.dart';

class PresentationApp extends StatelessWidget {
  const PresentationApp({
    super.key,
    required this.themeMode,
    required this.locale,
    required this.presentationStyle,
    this.parentConnection,
  });

  final ThemeMode themeMode;
  final Locale? locale;
  final PresentationStyle presentationStyle;
  final Socket? parentConnection;

  @override
  Widget build(BuildContext context) {
    final repo = IsarGameSessionRepository(db: IsarDatabase.instance);
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: buildPresentationAppTheme(
        presentationStyle: presentationStyle,
        brightness: Brightness.light,
      ),
      darkTheme: buildPresentationAppTheme(
        presentationStyle: presentationStyle,
        brightness: Brightness.dark,
      ),
      themeMode: themeMode,
      locale: locale,
      localeResolutionCallback: resolveAppLocale,
      supportedLocales: appSupportedLocales,
      localizationsDelegates: appLocalizationDelegates,
      home: ProjectorParentGuard(
        parentConnection: parentConnection,
        child: PresentationScreen(repo: repo),
      ),
    );
  }
}
