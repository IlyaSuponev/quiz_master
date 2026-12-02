import 'package:flutter/material.dart';
import 'package:quiz_master/domain/models/presentation_style.dart';
import 'package:quiz_master/presentations/apps/presentation_theme.dart';

ThemeData buildAppTheme({
  required Color seedColor,
  required Brightness brightness,
}) {
  final colorScheme = ColorScheme.fromSeed(
    seedColor: seedColor,
    brightness: brightness,
  );
  return ThemeData(
    useMaterial3: true,
    colorScheme: colorScheme,
    appBarTheme: AppBarTheme(
      backgroundColor: colorScheme.primaryContainer,
      foregroundColor: colorScheme.onPrimaryContainer,
    ),
  );
}

ThemeData buildPresentationAppTheme({
  required PresentationStyle presentationStyle,
  required Brightness brightness,
}) {
  final baseTheme = buildAppTheme(
    seedColor: Color(presentationStyle.seedColorValue),
    brightness: brightness,
  );
  final presentationTheme = PresentationTheme.fromStyle(
    presentationStyle,
    baseTheme.colorScheme,
  );
  final colorScheme = baseTheme.colorScheme.copyWith(
    primary: presentationTheme.accentColor,
    onPrimary: PresentationTheme.foregroundFor(presentationTheme.accentColor),
  );
  return baseTheme.copyWith(
    colorScheme: colorScheme,
    textTheme: baseTheme.textTheme.apply(
      fontFamily: presentationTheme.fontFamily,
    ),
    primaryTextTheme: baseTheme.primaryTextTheme.apply(
      fontFamily: presentationTheme.fontFamily,
    ),
    scaffoldBackgroundColor: presentationTheme.backgroundColor,
    extensions: [presentationTheme],
  );
}
