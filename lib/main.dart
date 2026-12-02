import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:fvp/fvp.dart' as fvp;
import 'package:quiz_master/data/database/isar_database.dart';
import 'package:quiz_master/data/repositories/isar_music_sample_repository.dart';
import 'package:quiz_master/data/repositories/isar_settings_repository.dart';
import 'package:quiz_master/domain/models/settings.dart';
import 'package:quiz_master/presentations/apps/main_app.dart';
import 'package:quiz_master/presentations/apps/presentation_app.dart';
import 'package:quiz_master/presentations/controllers/settings_controller.dart';

void main(List<String> args) async {
  // Ensure Flutter's native layer is ready before Isar is initialized.
  WidgetsFlutterBinding.ensureInitialized();
  fvp.registerWith(
    options: const {
      'platforms': ['linux', 'macos', 'windows'],
    },
  );

  final isPresentationMode = args.contains('--second-window');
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
