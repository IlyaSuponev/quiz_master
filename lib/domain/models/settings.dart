import 'package:flutter/material.dart';
import 'package:quiz_master/domain/models/model.dart';
import 'package:quiz_master/domain/models/presentation_style.dart';

enum PresentationMode { separateWindow, website }

class Settings extends Model {
  static const defaultThemeSeedColorValue = 0xFF6750A4;
  static const defaultStartSoundtrackMaxDurationSeconds = 15;
  static const defaultQuestionSoundtrackMaxDurationSeconds = 3;
  static const defaultEndSoundtrackMaxDurationSeconds = 15;
  static const defaultSoundtrackFadeOutDurationSeconds = 2;
  static const defaultPresentationStyle = PresentationStyle();
  static const defaultPresentationMode = PresentationMode.separateWindow;
  static const unlimitedSoundtrackDurationSeconds = 0;

  const Settings.system({super.id = 1})
    : themeMode = ThemeMode.system,
      languageCode = null,
      themeSeedColorValue = defaultThemeSeedColorValue,
      autoStartProjector = false,
      startSoundtrackMaxDurationSeconds =
          defaultStartSoundtrackMaxDurationSeconds,
      questionSoundtrackMaxDurationSeconds =
          defaultQuestionSoundtrackMaxDurationSeconds,
      endSoundtrackMaxDurationSeconds = defaultEndSoundtrackMaxDurationSeconds,
      soundtrackFadeOutDurationSeconds =
          defaultSoundtrackFadeOutDurationSeconds,
      presentationStyle = defaultPresentationStyle,
      presentationMode = defaultPresentationMode,
      presenterShortcutsJson = null;
  const Settings({
    super.id = 1,
    required this.themeMode,
    this.languageCode,
    this.themeSeedColorValue = defaultThemeSeedColorValue,
    this.autoStartProjector = false,
    this.startSoundtrackMaxDurationSeconds =
        defaultStartSoundtrackMaxDurationSeconds,
    this.questionSoundtrackMaxDurationSeconds =
        defaultQuestionSoundtrackMaxDurationSeconds,
    this.endSoundtrackMaxDurationSeconds =
        defaultEndSoundtrackMaxDurationSeconds,
    this.soundtrackFadeOutDurationSeconds =
        defaultSoundtrackFadeOutDurationSeconds,
    this.presentationStyle = defaultPresentationStyle,
    this.presentationMode = defaultPresentationMode,
    this.presenterShortcutsJson,
  });

  final ThemeMode themeMode;
  final String? languageCode;
  final int themeSeedColorValue;
  final bool autoStartProjector;
  // Zero means unlimited playback duration.
  final int startSoundtrackMaxDurationSeconds;
  final int questionSoundtrackMaxDurationSeconds;
  final int endSoundtrackMaxDurationSeconds;
  // Zero disables fade-out; otherwise this is the fade duration in seconds.
  final int soundtrackFadeOutDurationSeconds;
  final PresentationStyle presentationStyle;
  final PresentationMode presentationMode;
  final String? presenterShortcutsJson;

  Color get themeSeedColor => Color(themeSeedColorValue);

  Locale? get locale => languageCode == null ? null : Locale(languageCode!);

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Settings &&
          runtimeType == other.runtimeType &&
          id == other.id &&
          themeMode == other.themeMode &&
          languageCode == other.languageCode &&
          themeSeedColorValue == other.themeSeedColorValue &&
          autoStartProjector == other.autoStartProjector &&
          startSoundtrackMaxDurationSeconds ==
              other.startSoundtrackMaxDurationSeconds &&
          questionSoundtrackMaxDurationSeconds ==
              other.questionSoundtrackMaxDurationSeconds &&
          endSoundtrackMaxDurationSeconds ==
              other.endSoundtrackMaxDurationSeconds &&
          soundtrackFadeOutDurationSeconds ==
              other.soundtrackFadeOutDurationSeconds &&
          presentationStyle == other.presentationStyle &&
          presentationMode == other.presentationMode &&
          presenterShortcutsJson == other.presenterShortcutsJson);

  @override
  int get hashCode => Object.hash(
    runtimeType,
    id,
    themeMode,
    languageCode,
    themeSeedColorValue,
    autoStartProjector,
    startSoundtrackMaxDurationSeconds,
    questionSoundtrackMaxDurationSeconds,
    endSoundtrackMaxDurationSeconds,
    soundtrackFadeOutDurationSeconds,
    presentationStyle,
    presentationMode,
    presenterShortcutsJson,
  );

  @override
  String toString() =>
      "$runtimeType(id: $id, themeMode: $themeMode, languageCode: $languageCode, themeSeedColorValue: $themeSeedColorValue)";
}
