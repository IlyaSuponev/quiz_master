import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quiz_master/data/dtos/settings_dto.dart';
import 'package:quiz_master/domain/models/presentation_style.dart';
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

  test('round-trips soundtrack playback limits and unlimited values', () {
    const settings = Settings(
      themeMode: ThemeMode.light,
      startSoundtrackMaxDurationSeconds:
          Settings.unlimitedSoundtrackDurationSeconds,
      questionSoundtrackMaxDurationSeconds: 5,
      endSoundtrackMaxDurationSeconds: 20,
      soundtrackFadeOutDurationSeconds: 3,
    );

    final restoredSettings = SettingsDto.fromDomain(settings).domain;

    expect(
      restoredSettings.startSoundtrackMaxDurationSeconds,
      Settings.unlimitedSoundtrackDurationSeconds,
    );
    expect(restoredSettings.questionSoundtrackMaxDurationSeconds, 5);
    expect(restoredSettings.endSoundtrackMaxDurationSeconds, 20);
    expect(restoredSettings.soundtrackFadeOutDurationSeconds, 3);
  });

  test('uses default soundtrack limits for old settings records', () {
    final oldSettingsDto = SettingsDto()
      ..themeMode = ThemeMode.system.name
      ..userLanguageCode = null;

    expect(
      oldSettingsDto.domain.startSoundtrackMaxDurationSeconds,
      Settings.defaultStartSoundtrackMaxDurationSeconds,
    );
    expect(
      oldSettingsDto.domain.questionSoundtrackMaxDurationSeconds,
      Settings.defaultQuestionSoundtrackMaxDurationSeconds,
    );
    expect(
      oldSettingsDto.domain.endSoundtrackMaxDurationSeconds,
      Settings.defaultEndSoundtrackMaxDurationSeconds,
    );
    expect(
      oldSettingsDto.domain.soundtrackFadeOutDurationSeconds,
      Settings.defaultSoundtrackFadeOutDurationSeconds,
    );
  });

  test('keeps existing settings schema property IDs', () {
    expect(SettingsDtoSchema.properties['themeMode']?.id, 0);
    expect(SettingsDtoSchema.properties['userLanguageCode']?.id, 1);
    expect(SettingsDtoSchema.properties['userThemeSeedColorValue']?.id, 2);
    expect(SettingsDtoSchema.properties['zAutoStartProjector']?.id, 3);
    expect(
      SettingsDtoSchema
          .properties['zzQuestionSoundtrackMaxDurationSeconds']
          ?.id,
      4,
    );
    expect(
      SettingsDtoSchema.properties['zzStartSoundtrackMaxDurationSeconds']?.id,
      5,
    );
    expect(
      SettingsDtoSchema.properties['zzzEndSoundtrackMaxDurationSeconds']?.id,
      6,
    );
    expect(
      SettingsDtoSchema.properties['zzzzSoundtrackFadeOutDurationSeconds']?.id,
      7,
    );
    expect(SettingsDtoSchema.properties['zzzzzPresentationStyleJson']?.id, 8);
    expect(SettingsDtoSchema.properties['zzzzzzPresenterShortcutsJson']?.id, 9);
    expect(SettingsDtoSchema.properties['zzzzzzzPresentationMode']?.id, 10);
  });

  test('round-trips presentation style settings', () {
    const style = PresentationStyle(
      seedColorValue: 0xFF123456,
      backgroundColorValue: 0xFF101820,
      cardColorValue: 0xFF243040,
      cardTextColorValue: 0xFFFFFFFF,
      cardBorderColorValue: 0xFF506070,
      fontFamily: PresentationFontFamily.serif,
      questionScale: 1.25,
      cardCornerRadius: 24,
    );
    const settings = Settings(
      themeMode: ThemeMode.dark,
      presentationStyle: style,
    );

    final restored = SettingsDto.fromDomain(settings).domain;

    expect(restored.presentationStyle, style);
  });

  test('defaults presentation style for old settings records', () {
    final oldSettingsDto = SettingsDto()
      ..themeMode = ThemeMode.system.name
      ..userLanguageCode = null;

    expect(
      oldSettingsDto.domain.presentationStyle,
      Settings.defaultPresentationStyle,
    );
  });

  test('round-trips presentation mode', () {
    const settings = Settings(
      themeMode: ThemeMode.system,
      presentationMode: PresentationMode.website,
    );

    expect(
      SettingsDto.fromDomain(settings).domain.presentationMode,
      PresentationMode.website,
    );
  });

  test('defaults presentation mode to a separate window for old records', () {
    final oldSettingsDto = SettingsDto()
      ..themeMode = ThemeMode.system.name
      ..userLanguageCode = null;

    expect(
      oldSettingsDto.domain.presentationMode,
      Settings.defaultPresentationMode,
    );
  });

  test('round-trips presenter shortcut configuration', () {
    const settings = Settings(
      themeMode: ThemeMode.system,
      presenterShortcutsJson: '{"toggleTimer":{"key":32}}',
    );

    final restored = SettingsDto.fromDomain(settings).domain;

    expect(restored.presenterShortcutsJson, settings.presenterShortcutsJson);
  });

  test('defaults presenter shortcut configuration for old records', () {
    final oldSettingsDto = SettingsDto()
      ..themeMode = ThemeMode.system.name
      ..userLanguageCode = null;

    expect(oldSettingsDto.domain.presenterShortcutsJson, isNull);
  });

  test('round-trips system language selection as null', () {
    const settings = Settings.system();

    final restoredSettings = SettingsDto.fromDomain(settings).domain;

    expect(restoredSettings.languageCode, isNull);
    expect(restoredSettings.themeMode, ThemeMode.system);
  });
}
