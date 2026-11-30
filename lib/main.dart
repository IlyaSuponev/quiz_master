import 'package:flutter/material.dart';
import 'package:fvp/fvp.dart' as fvp;
import 'package:quiz_master/data/database/isar_database.dart';
import 'package:quiz_master/data/repositories/isar_settings_repository.dart';
import 'package:quiz_master/domain/models/settings.dart';
import 'package:quiz_master/presentations/apps/main_app.dart';
import 'package:quiz_master/presentations/apps/presentation_app.dart';
import 'package:quiz_master/presentations/controllers/settings_controller.dart';

void main(List<String> args) async {
  // Ensure Flutter's native layer is ready before Isar is initialized.
  WidgetsFlutterBinding.ensureInitialized();
  fvp.registerWith(options: const {'platforms': ['linux', 'macos', 'windows']});

  await IsarDatabase.instance.init();
  final settingsRepository = IsarSettingsRepository(db: IsarDatabase.instance);
  final settingsResult = await settingsRepository.read();
  final settings = settingsResult.fold(
    (settings) => settings,
    (_) => const Settings.system(),
  );
  final isPresentationMode = args.contains('--second-window');

  runApp(
    isPresentationMode
        ? PresentationApp(
            themeMode: settings.themeMode,
            locale: settings.locale,
          )
        : MainApp(
            settingsController: SettingsController(
              repository: settingsRepository,
              initialSettings: settings,
            ),
          ),
  );
}
