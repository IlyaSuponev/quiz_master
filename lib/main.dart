import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:fvp/fvp.dart' as fvp;
import 'package:quiz_master/data/database/isar_database.dart';
import 'package:quiz_master/data/repositories/isar_game_session_repository.dart';
import 'package:quiz_master/data/repositories/isar_music_sample_repository.dart';
import 'package:quiz_master/data/repositories/isar_settings_repository.dart';
import 'package:quiz_master/domain/models/settings.dart';
import 'package:quiz_master/presentations/apps/main_app.dart';
import 'package:quiz_master/presentations/apps/presentation_app.dart';
import 'package:quiz_master/presentations/apps/website_presentation_app.dart';
import 'package:quiz_master/presentations/controllers/settings_controller.dart';
import 'package:quiz_master/presentations/services/local_presentation_server.dart';

void main(List<String> args) async {
  // Ensure Flutter's native layer is ready before Isar is initialized.
  WidgetsFlutterBinding.ensureInitialized();
  fvp.registerWith(
    options: const {
      'platforms': ['linux', 'macos', 'windows'],
    },
  );

  final isWebsitePresentationMode = args.contains('--website-presentation');
  final isPresentationMode =
      args.contains('--second-window') || isWebsitePresentationMode;
  Socket? parentConnection;
  String? parentPortArgument;
  for (final argument in args) {
    if (argument.startsWith('--parent-port=')) {
      parentPortArgument = argument;
      break;
    }
  }
  if (isPresentationMode && parentPortArgument != null) {
    const portArgumentPrefix = '--parent-port=';
    final parentPort = int.tryParse(
      parentPortArgument.substring(portArgumentPrefix.length),
    );
    if (parentPort == null || parentPort < 1 || parentPort > 65535) {
      exit(64);
    }
    try {
      parentConnection = await Socket.connect(
        InternetAddress.loopbackIPv4,
        parentPort,
        timeout: const Duration(seconds: 5),
      );
    } on SocketException {
      exit(0);
    } on TimeoutException {
      exit(0);
    }
  }

  await IsarDatabase.instance.init();
  if (!isPresentationMode) {
    try {
      await IsarMusicSampleRepository(db: IsarDatabase.instance)
          .ensureBuiltIns();
    } catch (error) {
      debugPrint('Could not prepare built-in music samples: $error');
    }
  }
  final settingsRepository = IsarSettingsRepository(db: IsarDatabase.instance);
  final settingsResult = await settingsRepository.read();
  final settings = settingsResult.fold(
    (settings) => settings,
    (_) => const Settings.system(),
  );
  if (isWebsitePresentationMode) {
    LocalPresentationServer? websiteServer;
    String? startupError;
    try {
      final gameSessionRepository = IsarGameSessionRepository(
        db: IsarDatabase.instance,
      );
      websiteServer = LocalPresentationServer(
        readSession: () async {
          final result = await gameSessionRepository.read(1);
          return result.fold((session) => session, (_) => null);
        },
        presentationStyle: settings.presentationStyle,
        brightness: switch (settings.themeMode) {
          ThemeMode.light => Brightness.light,
          ThemeMode.dark => Brightness.dark,
          ThemeMode.system =>
            WidgetsBinding.instance.platformDispatcher.platformBrightness,
        },
        languageCode:
            settings.languageCode ??
            (Platform.localeName.toLowerCase().startsWith('ru') ? 'ru' : 'en'),
      );
      await websiteServer.start();
    } catch (error) {
      startupError = error.toString();
      await websiteServer?.close();
      websiteServer = null;
    }
    runApp(
      WebsitePresentationApp(
        themeMode: settings.themeMode,
        locale: settings.locale,
        parentConnection: parentConnection,
        server: websiteServer,
        startupError: startupError,
      ),
    );
    return;
  }

  runApp(
    isPresentationMode
        ? PresentationApp(
            themeMode: settings.themeMode,
            locale: settings.locale,
            presentationStyle: settings.presentationStyle,
            parentConnection: parentConnection,
          )
        : MainApp(
            settingsController: SettingsController(
              repository: settingsRepository,
              initialSettings: settings,
            ),
          ),
  );
}
