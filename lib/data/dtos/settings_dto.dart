import 'package:isar_community/isar.dart';
import 'package:flutter/material.dart';
import 'package:quiz_master/domain/models/presentation_style.dart';
import 'package:quiz_master/domain/models/settings.dart';

part 'settings_dto.g.dart';

@collection
class SettingsDto {
  SettingsDto();

  // Application settings are a singleton record.
  Id id = 1;
  late String themeMode;
  late String? userLanguageCode;
  int? userThemeSeedColorValue;
  // Keep new properties after existing names to preserve Isar property IDs.
  bool? zAutoStartProjector;
  int? zzQuestionSoundtrackMaxDurationSeconds;
  int? zzStartSoundtrackMaxDurationSeconds;
  int? zzzEndSoundtrackMaxDurationSeconds;
  int? zzzzSoundtrackFadeOutDurationSeconds;
  String? zzzzzPresentationStyleJson;
  String? zzzzzzPresenterShortcutsJson;
  String? zzzzzzzPresentationMode;

  factory SettingsDto.fromDomain(Settings settings) {
    return SettingsDto()
      ..id = 1
      ..themeMode = settings.themeMode.name
      ..userLanguageCode = settings.languageCode
      ..userThemeSeedColorValue = settings.themeSeedColorValue
      ..zAutoStartProjector = settings.autoStartProjector
      ..zzQuestionSoundtrackMaxDurationSeconds =
          settings.questionSoundtrackMaxDurationSeconds
      ..zzStartSoundtrackMaxDurationSeconds =
          settings.startSoundtrackMaxDurationSeconds
      ..zzzEndSoundtrackMaxDurationSeconds =
          settings.endSoundtrackMaxDurationSeconds
      ..zzzzSoundtrackFadeOutDurationSeconds =
          settings.soundtrackFadeOutDurationSeconds
      ..zzzzzPresentationStyleJson = settings.presentationStyle.toJson()
      ..zzzzzzPresenterShortcutsJson = settings.presenterShortcutsJson
      ..zzzzzzzPresentationMode = settings.presentationMode.name;
  }

  @ignore
  Settings get domain => Settings(
    id: id,
    themeMode: ThemeMode.values.byName(themeMode),
    languageCode: userLanguageCode,
    themeSeedColorValue:
        userThemeSeedColorValue ?? Settings.defaultThemeSeedColorValue,
    autoStartProjector: zAutoStartProjector ?? false,
    questionSoundtrackMaxDurationSeconds:
        zzQuestionSoundtrackMaxDurationSeconds ??
        Settings.defaultQuestionSoundtrackMaxDurationSeconds,
    startSoundtrackMaxDurationSeconds:
        zzStartSoundtrackMaxDurationSeconds ??
        Settings.defaultStartSoundtrackMaxDurationSeconds,
    endSoundtrackMaxDurationSeconds:
        zzzEndSoundtrackMaxDurationSeconds ??
        Settings.defaultEndSoundtrackMaxDurationSeconds,
    soundtrackFadeOutDurationSeconds:
        zzzzSoundtrackFadeOutDurationSeconds ??
        Settings.defaultSoundtrackFadeOutDurationSeconds,
    presentationStyle: zzzzzPresentationStyleJson == null
        ? Settings.defaultPresentationStyle
        : PresentationStyle.fromJson(zzzzzPresentationStyleJson!),
    presenterShortcutsJson: zzzzzzPresenterShortcutsJson,
    presentationMode: zzzzzzzPresentationMode == null
        ? Settings.defaultPresentationMode
        : PresentationMode.values.byName(zzzzzzzPresentationMode!),
  );
}
