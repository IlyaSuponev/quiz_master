import 'package:flutter/material.dart';
import 'package:quiz_master/domain/models/model.dart';

class Settings extends Model {
  const Settings.system({super.id = 1})
    : themeMode = ThemeMode.system,
      languageCode = null;
  const Settings({super.id = 1, required this.themeMode, this.languageCode});

  final ThemeMode themeMode;
  final String? languageCode;

  Locale? get locale => languageCode == null ? null : Locale(languageCode!);

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Settings &&
          runtimeType == other.runtimeType &&
          id == other.id &&
          themeMode == other.themeMode &&
          languageCode == other.languageCode);

  @override
  int get hashCode => Object.hash(runtimeType, id, themeMode, languageCode);

  @override
  String toString() =>
      "$runtimeType(id: $id, themeMode: $themeMode, languageCode: $languageCode)";
}
