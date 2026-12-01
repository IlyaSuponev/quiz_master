import 'package:flutter/material.dart';

ThemeData buildAppTheme({
  required Color seedColor,
  required Brightness brightness,
}) => ThemeData(
  useMaterial3: true,
  colorScheme: ColorScheme.fromSeed(
    seedColor: seedColor,
    brightness: brightness,
  ),
);
