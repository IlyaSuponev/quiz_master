import 'package:flutter/material.dart';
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
      ),
    );
    result.fold((settings) {
      _settings = settings;
      notifyListeners();
    }, (_) {});
    return result;
  }

  Future<Result<Settings>> setLanguageCode(String? languageCode) async {
    final result = await repository.save(
      Settings(
        id: _settings.id,
        themeMode: _settings.themeMode,
        languageCode: languageCode,
        themeSeedColorValue: _settings.themeSeedColorValue,
        autoStartProjector: _settings.autoStartProjector,
      ),
    );
    result.fold((settings) {
      _settings = settings;
      notifyListeners();
    }, (_) {});
    return result;
  }
}
