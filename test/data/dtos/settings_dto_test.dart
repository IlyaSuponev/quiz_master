import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quiz_master/data/dtos/settings_dto.dart';
import 'package:quiz_master/domain/models/settings.dart';

void main() {
  test('round-trips theme and language preferences', () {
    const settings = Settings(
      themeMode: ThemeMode.dark,
      languageCode: 'ru',
      themeSeedColorValue: 0xFF006A60,
    );

    final restoredSettings = SettingsDto.fromDomain(settings).domain;

    expect(restoredSettings, settings);
  });

  test('uses the default seed color for old settings records', () {
    final oldSettingsDto = SettingsDto()
      ..themeMode = ThemeMode.dark.name
      ..userLanguageCode = 'ru';

    expect(
      oldSettingsDto.domain.themeSeedColorValue,
      Settings.defaultThemeSeedColorValue,
    );
  });

  test('round-trips projector auto-start preference', () {
    const settings = Settings(
      themeMode: ThemeMode.dark,
      languageCode: 'en',
      autoStartProjector: true,
    );

    final restoredSettings = SettingsDto.fromDomain(settings).domain;

    expect(restoredSettings.autoStartProjector, isTrue);
    expect(restoredSettings.themeMode, ThemeMode.dark);
    expect(restoredSettings.languageCode, 'en');
  });

  test('defaults projector auto-start to off for old settings records', () {
    final oldSettingsDto = SettingsDto()
      ..themeMode = ThemeMode.system.name
      ..userLanguageCode = null;

    expect(oldSettingsDto.domain.autoStartProjector, isFalse);
  });

  test('keeps existing settings schema property IDs', () {
    expect(SettingsDtoSchema.properties['themeMode']?.id, 0);
    expect(SettingsDtoSchema.properties['userLanguageCode']?.id, 1);
    expect(SettingsDtoSchema.properties['userThemeSeedColorValue']?.id, 2);
  });

  test('round-trips system language selection as null', () {
    const settings = Settings.system();

    final restoredSettings = SettingsDto.fromDomain(settings).domain;

    expect(restoredSettings.languageCode, isNull);
    expect(restoredSettings.themeMode, ThemeMode.system);
  });
}
