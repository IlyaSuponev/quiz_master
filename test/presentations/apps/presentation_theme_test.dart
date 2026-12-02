import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quiz_master/domain/models/presentation_style.dart';
import 'package:quiz_master/presentations/apps/app_theme.dart';
import 'package:quiz_master/presentations/apps/presentation_theme.dart';

void main() {
  test('applies projector colors, font and layout settings to its theme', () {
    const style = PresentationStyle(
      seedColorValue: 0xFF2457A6,
      backgroundColorValue: 0xFF101820,
      cardColorValue: 0xFF223344,
      cardTextColorValue: 0xFFFFFFFF,
      cardBorderColorValue: 0xFF607080,
      accentColorValue: 0xFF00A884,
      fontFamily: PresentationFontFamily.serif,
      titleScale: 1.2,
      questionScale: 1.35,
      cardCornerRadius: 24,
      cardElevation: 8,
      cardPadding: 30,
      layoutSpacing: 1.2,
    );

    final theme = buildPresentationAppTheme(
      presentationStyle: style,
      brightness: Brightness.dark,
    );
    final presentationTheme = theme.extension<PresentationTheme>()!;

    expect(theme.scaffoldBackgroundColor, const Color(0xFF101820));
    expect(presentationTheme.cardColor, const Color(0xFF223344));
    expect(presentationTheme.cardTextColor, Colors.white);
    expect(presentationTheme.cardBorderColor, const Color(0xFF607080));
    expect(presentationTheme.accentColor, const Color(0xFF00A884));
    expect(theme.colorScheme.primary, const Color(0xFF00A884));
    expect(theme.textTheme.bodyLarge?.fontFamily, 'serif');
    expect(presentationTheme.titleScale, 1.2);
    expect(presentationTheme.questionScale, 1.35);
    expect(presentationTheme.cardCornerRadius, 24);
    expect(presentationTheme.cardElevation, 8);
    expect(presentationTheme.cardPadding, 30);
    expect(presentationTheme.layoutSpacing, 1.2);
  });

  test('derives projector defaults separately for light and dark modes', () {
    const style = PresentationStyle(seedColorValue: 0xFF2457A6);
    final light = buildPresentationAppTheme(
      presentationStyle: style,
      brightness: Brightness.light,
    );
    final dark = buildPresentationAppTheme(
      presentationStyle: style,
      brightness: Brightness.dark,
    );

    expect(light.scaffoldBackgroundColor, isNot(dark.scaffoldBackgroundColor));
    expect(
      light.extension<PresentationTheme>()!.accentColor,
      isNot(dark.extension<PresentationTheme>()!.accentColor),
    );
  });
}
