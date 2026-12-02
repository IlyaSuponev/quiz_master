import 'package:flutter/material.dart';
import 'package:quiz_master/domain/models/presentation_style.dart';

class PresentationTheme extends ThemeExtension<PresentationTheme> {
  const PresentationTheme({
    required this.backgroundColor,
    required this.cardColor,
    required this.cardTextColor,
    required this.textColor,
    required this.secondaryTextColor,
    required this.accentColor,
    required this.easyStatusColor,
    required this.easyStatusTextColor,
    required this.hardStatusColor,
    required this.hardStatusTextColor,
    required this.completedStatusColor,
    required this.completedStatusTextColor,
    required this.cardBorderColor,
    required this.shadowColor,
    required this.fontFamily,
    required this.titleScale,
    required this.topicTitleScale,
    required this.questionScale,
    required this.scoreScale,
    required this.cardCornerRadius,
    required this.cardElevation,
    required this.cardPadding,
    required this.layoutSpacing,
  });

  factory PresentationTheme.fromStyle(
    PresentationStyle style,
    ColorScheme scheme,
  ) {
    final backgroundColor = _resolve(
      style.backgroundColorValue,
      scheme.surface,
    );
    final cardColor = _resolve(style.cardColorValue, scheme.primaryContainer);
    final easyStatusColor = _resolve(
      style.easyStatusColorValue,
      scheme.primary,
    );
    final hardStatusColor = _resolve(
      style.hardStatusColorValue,
      scheme.errorContainer,
    );
    final completedStatusColor = _resolve(
      style.completedStatusColorValue,
      scheme.surfaceContainerHighest,
    );
    final explicitTextColor = style.textColorValue == null
        ? null
        : Color(style.textColorValue!);

    return PresentationTheme(
      backgroundColor: backgroundColor,
      cardColor: cardColor,
      cardTextColor: _resolve(
        style.cardTextColorValue,
        explicitTextColor ?? foregroundFor(cardColor),
      ),
      textColor: explicitTextColor ?? scheme.onSurface,
      secondaryTextColor: _resolve(
        style.secondaryTextColorValue,
        scheme.onSurfaceVariant,
      ),
      accentColor: _resolve(style.accentColorValue, scheme.primary),
      easyStatusColor: easyStatusColor,
      easyStatusTextColor: foregroundFor(easyStatusColor),
      hardStatusColor: hardStatusColor,
      hardStatusTextColor: foregroundFor(hardStatusColor),
      completedStatusColor: completedStatusColor,
      completedStatusTextColor: foregroundFor(completedStatusColor),
      cardBorderColor: _resolve(
        style.cardBorderColorValue,
        scheme.outlineVariant,
      ),
      shadowColor: scheme.shadow,
      fontFamily: switch (style.fontFamily) {
        PresentationFontFamily.system => null,
        PresentationFontFamily.serif => 'serif',
        PresentationFontFamily.monospace => 'monospace',
      },
      titleScale: style.titleScale,
      topicTitleScale: style.topicTitleScale,
      questionScale: style.questionScale,
      scoreScale: style.scoreScale,
      cardCornerRadius: style.cardCornerRadius,
      cardElevation: style.cardElevation,
      cardPadding: style.cardPadding,
      layoutSpacing: style.layoutSpacing,
    );
  }

  final Color backgroundColor;
  final Color cardColor;
  final Color cardTextColor;
  final Color textColor;
  final Color secondaryTextColor;
  final Color accentColor;
  final Color easyStatusColor;
  final Color easyStatusTextColor;
  final Color hardStatusColor;
  final Color hardStatusTextColor;
  final Color completedStatusColor;
  final Color completedStatusTextColor;
  final Color cardBorderColor;
  final Color shadowColor;
  final String? fontFamily;
  final double titleScale;
  final double topicTitleScale;
  final double questionScale;
  final double scoreScale;
  final double cardCornerRadius;
  final double cardElevation;
  final double cardPadding;
  final double layoutSpacing;

  static PresentationTheme of(BuildContext context) {
    final theme = Theme.of(context);
    return theme.extension<PresentationTheme>() ??
        PresentationTheme.fromStyle(
          const PresentationStyle(),
          theme.colorScheme,
        );
  }

  static Color foregroundFor(Color background) {
    final luminance = background.computeLuminance();
    final contrastWithBlack = (luminance + 0.05) / 0.05;
    final contrastWithWhite = 1.05 / (luminance + 0.05);
    return contrastWithBlack > contrastWithWhite
        ? const Color(0xFF171717)
        : const Color(0xFFFFFFFF);
  }

  static Color _resolve(int? override, Color fallback) =>
      override == null ? fallback : Color(override);

  @override
  PresentationTheme copyWith({
    Color? backgroundColor,
    Color? cardColor,
    Color? cardTextColor,
    Color? textColor,
    Color? secondaryTextColor,
    Color? accentColor,
    Color? easyStatusColor,
    Color? easyStatusTextColor,
    Color? hardStatusColor,
    Color? hardStatusTextColor,
    Color? completedStatusColor,
    Color? completedStatusTextColor,
    Color? cardBorderColor,
    Color? shadowColor,
    String? fontFamily,
    double? titleScale,
    double? topicTitleScale,
    double? questionScale,
    double? scoreScale,
    double? cardCornerRadius,
    double? cardElevation,
    double? cardPadding,
    double? layoutSpacing,
  }) => PresentationTheme(
    backgroundColor: backgroundColor ?? this.backgroundColor,
    cardColor: cardColor ?? this.cardColor,
    cardTextColor: cardTextColor ?? this.cardTextColor,
    textColor: textColor ?? this.textColor,
    secondaryTextColor: secondaryTextColor ?? this.secondaryTextColor,
    accentColor: accentColor ?? this.accentColor,
    easyStatusColor: easyStatusColor ?? this.easyStatusColor,
    easyStatusTextColor: easyStatusTextColor ?? this.easyStatusTextColor,
    hardStatusColor: hardStatusColor ?? this.hardStatusColor,
    hardStatusTextColor: hardStatusTextColor ?? this.hardStatusTextColor,
    completedStatusColor: completedStatusColor ?? this.completedStatusColor,
    completedStatusTextColor:
        completedStatusTextColor ?? this.completedStatusTextColor,
    cardBorderColor: cardBorderColor ?? this.cardBorderColor,
    shadowColor: shadowColor ?? this.shadowColor,
    fontFamily: fontFamily ?? this.fontFamily,
    titleScale: titleScale ?? this.titleScale,
    topicTitleScale: topicTitleScale ?? this.topicTitleScale,
    questionScale: questionScale ?? this.questionScale,
    scoreScale: scoreScale ?? this.scoreScale,
    cardCornerRadius: cardCornerRadius ?? this.cardCornerRadius,
    cardElevation: cardElevation ?? this.cardElevation,
    cardPadding: cardPadding ?? this.cardPadding,
    layoutSpacing: layoutSpacing ?? this.layoutSpacing,
  );

  @override
  PresentationTheme lerp(ThemeExtension<PresentationTheme>? other, double t) {
    if (other is! PresentationTheme) return this;
    return PresentationTheme(
      backgroundColor: Color.lerp(backgroundColor, other.backgroundColor, t)!,
      cardColor: Color.lerp(cardColor, other.cardColor, t)!,
      cardTextColor: Color.lerp(cardTextColor, other.cardTextColor, t)!,
      textColor: Color.lerp(textColor, other.textColor, t)!,
      secondaryTextColor: Color.lerp(
        secondaryTextColor,
        other.secondaryTextColor,
        t,
      )!,
      accentColor: Color.lerp(accentColor, other.accentColor, t)!,
      easyStatusColor: Color.lerp(easyStatusColor, other.easyStatusColor, t)!,
      easyStatusTextColor: Color.lerp(
        easyStatusTextColor,
        other.easyStatusTextColor,
        t,
      )!,
      hardStatusColor: Color.lerp(hardStatusColor, other.hardStatusColor, t)!,
      hardStatusTextColor: Color.lerp(
        hardStatusTextColor,
        other.hardStatusTextColor,
        t,
      )!,
      completedStatusColor: Color.lerp(
        completedStatusColor,
        other.completedStatusColor,
        t,
      )!,
      completedStatusTextColor: Color.lerp(
        completedStatusTextColor,
        other.completedStatusTextColor,
        t,
      )!,
      cardBorderColor: Color.lerp(cardBorderColor, other.cardBorderColor, t)!,
      shadowColor: Color.lerp(shadowColor, other.shadowColor, t)!,
      fontFamily: t < 0.5 ? fontFamily : other.fontFamily,
      titleScale: _lerp(titleScale, other.titleScale, t),
      topicTitleScale: _lerp(topicTitleScale, other.topicTitleScale, t),
      questionScale: _lerp(questionScale, other.questionScale, t),
      scoreScale: _lerp(scoreScale, other.scoreScale, t),
      cardCornerRadius: _lerp(cardCornerRadius, other.cardCornerRadius, t),
      cardElevation: _lerp(cardElevation, other.cardElevation, t),
      cardPadding: _lerp(cardPadding, other.cardPadding, t),
      layoutSpacing: _lerp(layoutSpacing, other.layoutSpacing, t),
    );
  }

  static double _lerp(double a, double b, double t) => a + (b - a) * t;
}
