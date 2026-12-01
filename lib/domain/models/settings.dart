import 'package:flutter/material.dart';
import 'package:quiz_master/domain/models/model.dart';

class Settings extends Model {
  static const defaultThemeSeedColorValue = 0xFF6750A4;

  const Settings.system({super.id = 1})
    : themeMode = ThemeMode.system,
      languageCode = null,
      themeSeedColorValue = defaultThemeSeedColorValue;
  const Settings({
    super.id = 1,
    required this.themeMode,
    this.languageCode,
    this.themeSeedColorValue = defaultThemeSeedColorValue,
  });

  final ThemeMode themeMode;
  final String? languageCode;
  final int themeSeedColorValue;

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
          themeSeedColorValue == other.themeSeedColorValue);

  @override
  int get hashCode => Object.hash(
    runtimeType,
    id,
    themeMode,
    languageCode,
    themeSeedColorValue,
  );

  @override
  String toString() =>
      "$runtimeType(id: $id, themeMode: $themeMode, languageCode: $languageCode, themeSeedColorValue: $themeSeedColorValue)";
}
