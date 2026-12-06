import 'package:flutter/material.dart';
import 'package:quiz_master/domain/models/presentation_style.dart';
import 'package:quiz_master/domain/models/settings.dart';
import 'package:quiz_master/domain/respositories/settings_repository.dart';
import 'package:result_dart/result_dart.dart';

class SettingsController extends ChangeNotifier {
  SettingsController({
    required this.repository,
    required Settings initialSettings,
  }) : _settings = initialSettings;

  final SettingsRepository repository;
  Settings _settings;

  Settings get settings => _settings;

  Future<Result<Settings>> setThemeMode(ThemeMode themeMode) async {
    final result = await repository.save(
      Settings(
        id: _settings.id,
        themeMode: themeMode,
        languageCode: _settings.languageCode,
        themeSeedColorValue: _settings.themeSeedColorValue,
        autoStartProjector: _settings.autoStartProjector,
        startSoundtrackMaxDurationSeconds:
            _settings.startSoundtrackMaxDurationSeconds,
        questionSoundtrackMaxDurationSeconds:
            _settings.questionSoundtrackMaxDurationSeconds,
        endSoundtrackMaxDurationSeconds:
            _settings.endSoundtrackMaxDurationSeconds,
        soundtrackFadeOutDurationSeconds:
            _settings.soundtrackFadeOutDurationSeconds,
        presentationStyle: _settings.presentationStyle,
        presentationMode: _settings.presentationMode,
        presenterShortcutsJson: _settings.presenterShortcutsJson,
      ),
    );
    result.fold((settings) {
      _settings = settings;
      notifyListeners();
    }, (_) {});
    return result;
  }

  Future<Result<Settings>> setThemeSeedColor(int colorValue) async {
    final result = await repository.save(
      Settings(
        id: _settings.id,
        themeMode: _settings.themeMode,
        languageCode: _settings.languageCode,
        themeSeedColorValue: colorValue,
        autoStartProjector: _settings.autoStartProjector,
        startSoundtrackMaxDurationSeconds:
            _settings.startSoundtrackMaxDurationSeconds,
        questionSoundtrackMaxDurationSeconds:
            _settings.questionSoundtrackMaxDurationSeconds,
        endSoundtrackMaxDurationSeconds:
            _settings.endSoundtrackMaxDurationSeconds,
        soundtrackFadeOutDurationSeconds:
            _settings.soundtrackFadeOutDurationSeconds,
        presentationStyle: _settings.presentationStyle,
        presentationMode: _settings.presentationMode,
        presenterShortcutsJson: _settings.presenterShortcutsJson,
      ),
    );
    result.fold((settings) {
      _settings = settings;
      notifyListeners();
    }, (_) {});
    return result;
  }

  Future<Result<Settings>> setAutoStartProjector(bool enabled) async {
    final result = await repository.save(
      Settings(
        id: _settings.id,
        themeMode: _settings.themeMode,
        languageCode: _settings.languageCode,
        themeSeedColorValue: _settings.themeSeedColorValue,
        autoStartProjector: enabled,
        startSoundtrackMaxDurationSeconds:
            _settings.startSoundtrackMaxDurationSeconds,
        questionSoundtrackMaxDurationSeconds:
            _settings.questionSoundtrackMaxDurationSeconds,
        endSoundtrackMaxDurationSeconds:
            _settings.endSoundtrackMaxDurationSeconds,
        soundtrackFadeOutDurationSeconds:
            _settings.soundtrackFadeOutDurationSeconds,
        presentationStyle: _settings.presentationStyle,
        presentationMode: _settings.presentationMode,
        presenterShortcutsJson: _settings.presenterShortcutsJson,
      ),
    );
    result.fold((settings) {
      _settings = settings;
      notifyListeners();
    }, (_) {});
    return result;
  }

  Future<Result<Settings>> setStartSoundtrackMaxDurationSeconds(
    int seconds,
  ) async => _saveSettings(
    Settings(
      id: _settings.id,
      themeMode: _settings.themeMode,
      languageCode: _settings.languageCode,
      themeSeedColorValue: _settings.themeSeedColorValue,
      autoStartProjector: _settings.autoStartProjector,
      startSoundtrackMaxDurationSeconds: seconds,
      questionSoundtrackMaxDurationSeconds:
          _settings.questionSoundtrackMaxDurationSeconds,
      endSoundtrackMaxDurationSeconds:
          _settings.endSoundtrackMaxDurationSeconds,
      soundtrackFadeOutDurationSeconds:
          _settings.soundtrackFadeOutDurationSeconds,
      presentationStyle: _settings.presentationStyle,
      presentationMode: _settings.presentationMode,
      presenterShortcutsJson: _settings.presenterShortcutsJson,
    ),
  );

  Future<Result<Settings>> setQuestionSoundtrackMaxDurationSeconds(
    int seconds,
  ) async => _saveSettings(
    Settings(
      id: _settings.id,
      themeMode: _settings.themeMode,
      languageCode: _settings.languageCode,
      themeSeedColorValue: _settings.themeSeedColorValue,
      autoStartProjector: _settings.autoStartProjector,
      startSoundtrackMaxDurationSeconds:
          _settings.startSoundtrackMaxDurationSeconds,
      questionSoundtrackMaxDurationSeconds: seconds,
      endSoundtrackMaxDurationSeconds:
          _settings.endSoundtrackMaxDurationSeconds,
      soundtrackFadeOutDurationSeconds:
          _settings.soundtrackFadeOutDurationSeconds,
      presentationStyle: _settings.presentationStyle,
      presentationMode: _settings.presentationMode,
      presenterShortcutsJson: _settings.presenterShortcutsJson,
    ),
  );

  Future<Result<Settings>> setEndSoundtrackMaxDurationSeconds(
    int seconds,
  ) async => _saveSettings(
    Settings(
      id: _settings.id,
      themeMode: _settings.themeMode,
      languageCode: _settings.languageCode,
      themeSeedColorValue: _settings.themeSeedColorValue,
      autoStartProjector: _settings.autoStartProjector,
      startSoundtrackMaxDurationSeconds:
          _settings.startSoundtrackMaxDurationSeconds,
      questionSoundtrackMaxDurationSeconds:
          _settings.questionSoundtrackMaxDurationSeconds,
      endSoundtrackMaxDurationSeconds: seconds,
      soundtrackFadeOutDurationSeconds:
          _settings.soundtrackFadeOutDurationSeconds,
      presentationStyle: _settings.presentationStyle,
      presentationMode: _settings.presentationMode,
      presenterShortcutsJson: _settings.presenterShortcutsJson,
    ),
  );

  Future<Result<Settings>> setSoundtrackFadeOutDurationSeconds(
    int seconds,
  ) async => _saveSettings(
    Settings(
      id: _settings.id,
      themeMode: _settings.themeMode,
      languageCode: _settings.languageCode,
      themeSeedColorValue: _settings.themeSeedColorValue,
      autoStartProjector: _settings.autoStartProjector,
      startSoundtrackMaxDurationSeconds:
          _settings.startSoundtrackMaxDurationSeconds,
      questionSoundtrackMaxDurationSeconds:
          _settings.questionSoundtrackMaxDurationSeconds,
      endSoundtrackMaxDurationSeconds:
          _settings.endSoundtrackMaxDurationSeconds,
      soundtrackFadeOutDurationSeconds: seconds,
      presentationStyle: _settings.presentationStyle,
      presentationMode: _settings.presentationMode,
      presenterShortcutsJson: _settings.presenterShortcutsJson,
    ),
  );

  Future<Result<Settings>> setPresentationStyle(
    PresentationStyle presentationStyle,
  ) async => _saveSettings(
    Settings(
      id: _settings.id,
      themeMode: _settings.themeMode,
      languageCode: _settings.languageCode,
      themeSeedColorValue: _settings.themeSeedColorValue,
      autoStartProjector: _settings.autoStartProjector,
      startSoundtrackMaxDurationSeconds:
          _settings.startSoundtrackMaxDurationSeconds,
      questionSoundtrackMaxDurationSeconds:
          _settings.questionSoundtrackMaxDurationSeconds,
      endSoundtrackMaxDurationSeconds:
          _settings.endSoundtrackMaxDurationSeconds,
      soundtrackFadeOutDurationSeconds:
          _settings.soundtrackFadeOutDurationSeconds,
      presentationStyle: presentationStyle,
      presentationMode: _settings.presentationMode,
      presenterShortcutsJson: _settings.presenterShortcutsJson,
    ),
  );

  Future<Result<Settings>> setPresentationMode(
    PresentationMode presentationMode,
  ) => _saveSettings(
    Settings(
      id: _settings.id,
      themeMode: _settings.themeMode,
      languageCode: _settings.languageCode,
      themeSeedColorValue: _settings.themeSeedColorValue,
      autoStartProjector: _settings.autoStartProjector,
      startSoundtrackMaxDurationSeconds:
          _settings.startSoundtrackMaxDurationSeconds,
      questionSoundtrackMaxDurationSeconds:
          _settings.questionSoundtrackMaxDurationSeconds,
      endSoundtrackMaxDurationSeconds:
          _settings.endSoundtrackMaxDurationSeconds,
      soundtrackFadeOutDurationSeconds:
          _settings.soundtrackFadeOutDurationSeconds,
      presentationStyle: _settings.presentationStyle,
      presentationMode: presentationMode,
      presenterShortcutsJson: _settings.presenterShortcutsJson,
    ),
  );

  Future<Result<Settings>> _saveSettings(Settings settings) async {
    final result = await repository.save(settings);
    result.fold((saved) {
      _settings = saved;
      notifyListeners();
    }, (_) {});
    return result;
  }

  Future<Result<Settings>> setPresenterShortcutsJson(String json) async =>
      _saveSettings(
        Settings(
          id: _settings.id,
          themeMode: _settings.themeMode,
          languageCode: _settings.languageCode,
          themeSeedColorValue: _settings.themeSeedColorValue,
          autoStartProjector: _settings.autoStartProjector,
          startSoundtrackMaxDurationSeconds:
              _settings.startSoundtrackMaxDurationSeconds,
          questionSoundtrackMaxDurationSeconds:
              _settings.questionSoundtrackMaxDurationSeconds,
          endSoundtrackMaxDurationSeconds:
              _settings.endSoundtrackMaxDurationSeconds,
          soundtrackFadeOutDurationSeconds:
              _settings.soundtrackFadeOutDurationSeconds,
          presentationStyle: _settings.presentationStyle,
          presentationMode: _settings.presentationMode,
          presenterShortcutsJson: json,
        ),
      );

  Future<Result<Settings>> setLanguageCode(String? languageCode) async {
    final result = await repository.save(
      Settings(
        id: _settings.id,
        themeMode: _settings.themeMode,
        languageCode: languageCode,
        themeSeedColorValue: _settings.themeSeedColorValue,
        autoStartProjector: _settings.autoStartProjector,
        startSoundtrackMaxDurationSeconds:
            _settings.startSoundtrackMaxDurationSeconds,
        questionSoundtrackMaxDurationSeconds:
            _settings.questionSoundtrackMaxDurationSeconds,
        endSoundtrackMaxDurationSeconds:
            _settings.endSoundtrackMaxDurationSeconds,
        soundtrackFadeOutDurationSeconds:
            _settings.soundtrackFadeOutDurationSeconds,
        presentationStyle: _settings.presentationStyle,
        presentationMode: _settings.presentationMode,
        presenterShortcutsJson: _settings.presenterShortcutsJson,
      ),
    );
    result.fold((settings) {
      _settings = settings;
      notifyListeners();
    }, (_) {});
    return result;
  }
}
