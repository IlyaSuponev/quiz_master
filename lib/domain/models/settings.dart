import 'package:flutter/material.dart';
import 'package:quiz_master/domain/models/model.dart';

class Settings extends Model {
  const Settings.system(): themeMode = ThemeMode.system;
  const Settings({required super.id, required this.themeMode});

  final ThemeMode themeMode;

  @override
  bool operator ==(Object other) => 
    identical(this, other) ||
    (
      other is Settings && 
      runtimeType == other.runtimeType &&
      id == other.id &&
      themeMode == other.themeMode 
    );

  @override
  int get hashCode => Object.hash(runtimeType, id, themeMode);

  @override
  String toString() => "$runtimeType(id: $id, themeMode: $themeMode)";
}