import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quiz_master/data/dtos/settings_dto.dart';
import 'package:quiz_master/domain/models/settings.dart';

void main() {
  test('round-trips theme and language preferences', () {
    const settings = Settings(
      themeMode: ThemeMode.dark,
      languageCode: 'ru',
    );

    final restoredSettings = SettingsDto.fromDomain(settings).domain;

    expect(restoredSettings, settings);
  });

  test('round-trips system language selection as null', () {
    const settings = Settings.system();

    final restoredSettings = SettingsDto.fromDomain(settings).domain;

    expect(restoredSettings.languageCode, isNull);
    expect(restoredSettings.themeMode, ThemeMode.system);
  });
}
