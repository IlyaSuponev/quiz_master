import 'dart:convert';

import 'package:flutter/foundation.dart';

/// Global visual preferences for the projector/presentation window.
///
/// A null color override means that the role uses the Material color scheme
/// derived from [seedColorValue] and the current projector brightness.
@immutable
class PresentationStyle {
  const PresentationStyle({
    this.seedColorValue = defaultSeedColorValue,
    this.backgroundColorValue,
    this.cardColorValue,
    this.cardTextColorValue,
    this.cardBorderColorValue,
    this.textColorValue,
    this.secondaryTextColorValue,
    this.accentColorValue,
    this.easyStatusColorValue,
    this.hardStatusColorValue,
    this.completedStatusColorValue,
    this.fontFamily = PresentationFontFamily.system,
    this.titleScale = 1,
    this.topicTitleScale = 1,
    this.questionScale = 1,
    this.scoreScale = 1,
    this.cardCornerRadius = 16,
    this.cardElevation = 4,
    this.cardPadding = 20,
    this.layoutSpacing = 1,
  });

  static const defaultSeedColorValue = 0xFF6750A4;
  static const serializationVersion = 1;

  final int seedColorValue;
  final int? backgroundColorValue;
  final int? cardColorValue;
  final int? cardTextColorValue;
  final int? cardBorderColorValue;
  final int? textColorValue;
  final int? secondaryTextColorValue;
  final int? accentColorValue;
  final int? easyStatusColorValue;
  final int? hardStatusColorValue;
  final int? completedStatusColorValue;
  final PresentationFontFamily fontFamily;
  final double titleScale;
  final double topicTitleScale;
  final double questionScale;
  final double scoreScale;
  final double cardCornerRadius;
  final double cardElevation;
  final double cardPadding;
  final double layoutSpacing;

  PresentationStyle copyWith({
    int? seedColorValue,
    int? backgroundColorValue,
    bool clearBackgroundColor = false,
    int? cardColorValue,
    bool clearCardColor = false,
    int? cardTextColorValue,
    bool clearCardTextColor = false,
    int? cardBorderColorValue,
    bool clearCardBorderColor = false,
    int? textColorValue,
    bool clearTextColor = false,
    int? secondaryTextColorValue,
    bool clearSecondaryTextColor = false,
    int? accentColorValue,
    bool clearAccentColor = false,
    int? easyStatusColorValue,
    bool clearEasyStatusColor = false,
    int? hardStatusColorValue,
    bool clearHardStatusColor = false,
    int? completedStatusColorValue,
    bool clearCompletedStatusColor = false,
    PresentationFontFamily? fontFamily,
    double? titleScale,
    double? topicTitleScale,
    double? questionScale,
    double? scoreScale,
    double? cardCornerRadius,
    double? cardElevation,
    double? cardPadding,
    double? layoutSpacing,
  }) => PresentationStyle(
    seedColorValue: seedColorValue ?? this.seedColorValue,
    backgroundColorValue: clearBackgroundColor
        ? null
        : backgroundColorValue ?? this.backgroundColorValue,
    cardColorValue: clearCardColor
        ? null
        : cardColorValue ?? this.cardColorValue,
    cardTextColorValue: clearCardTextColor
        ? null
        : cardTextColorValue ?? this.cardTextColorValue,
    cardBorderColorValue: clearCardBorderColor
        ? null
        : cardBorderColorValue ?? this.cardBorderColorValue,
    textColorValue: clearTextColor
        ? null
        : textColorValue ?? this.textColorValue,
    secondaryTextColorValue: clearSecondaryTextColor
        ? null
        : secondaryTextColorValue ?? this.secondaryTextColorValue,
    accentColorValue: clearAccentColor
        ? null
        : accentColorValue ?? this.accentColorValue,
    easyStatusColorValue: clearEasyStatusColor
        ? null
        : easyStatusColorValue ?? this.easyStatusColorValue,
    hardStatusColorValue: clearHardStatusColor
        ? null
        : hardStatusColorValue ?? this.hardStatusColorValue,
    completedStatusColorValue: clearCompletedStatusColor
        ? null
        : completedStatusColorValue ?? this.completedStatusColorValue,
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

  String toJson() => jsonEncode({
    'version': serializationVersion,
    'seedColorValue': seedColorValue,
    'backgroundColorValue': backgroundColorValue,
    'cardColorValue': cardColorValue,
    'cardTextColorValue': cardTextColorValue,
    'cardBorderColorValue': cardBorderColorValue,
    'textColorValue': textColorValue,
    'secondaryTextColorValue': secondaryTextColorValue,
    'accentColorValue': accentColorValue,
    'easyStatusColorValue': easyStatusColorValue,
    'hardStatusColorValue': hardStatusColorValue,
    'completedStatusColorValue': completedStatusColorValue,
    'fontFamily': fontFamily.name,
    'titleScale': titleScale,
    'topicTitleScale': topicTitleScale,
    'questionScale': questionScale,
    'scoreScale': scoreScale,
    'cardCornerRadius': cardCornerRadius,
    'cardElevation': cardElevation,
    'cardPadding': cardPadding,
    'layoutSpacing': layoutSpacing,
  });

  factory PresentationStyle.fromJson(String jsonString) {
    try {
      final json = jsonDecode(jsonString) as Map<String, dynamic>;
      final fontFamilyName = json['fontFamily'] as String?;
      return PresentationStyle(
        seedColorValue: json['seedColorValue'] as int? ?? defaultSeedColorValue,
        backgroundColorValue: json['backgroundColorValue'] as int?,
        cardColorValue: json['cardColorValue'] as int?,
        cardTextColorValue: json['cardTextColorValue'] as int?,
        cardBorderColorValue: json['cardBorderColorValue'] as int?,
        textColorValue: json['textColorValue'] as int?,
        secondaryTextColorValue: json['secondaryTextColorValue'] as int?,
        accentColorValue: json['accentColorValue'] as int?,
        easyStatusColorValue: json['easyStatusColorValue'] as int?,
        hardStatusColorValue: json['hardStatusColorValue'] as int?,
        completedStatusColorValue: json['completedStatusColorValue'] as int?,
        fontFamily: PresentationFontFamily.values.firstWhere(
          (font) => font.name == fontFamilyName,
          orElse: () => PresentationFontFamily.system,
        ),
        titleScale: _readDouble(json, 'titleScale', 1),
        topicTitleScale: _readDouble(json, 'topicTitleScale', 1),
        questionScale: _readDouble(json, 'questionScale', 1),
        scoreScale: _readDouble(json, 'scoreScale', 1),
        cardCornerRadius: _readDouble(json, 'cardCornerRadius', 16),
        cardElevation: _readDouble(json, 'cardElevation', 4),
        cardPadding: _readDouble(json, 'cardPadding', 20),
        layoutSpacing: _readDouble(json, 'layoutSpacing', 1),
      );
    } on Object {
      return const PresentationStyle();
    }
  }

  static double _readDouble(
    Map<String, dynamic> json,
    String key,
    double fallback,
  ) => (json[key] as num?)?.toDouble() ?? fallback;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is PresentationStyle &&
          seedColorValue == other.seedColorValue &&
          backgroundColorValue == other.backgroundColorValue &&
          cardColorValue == other.cardColorValue &&
          cardTextColorValue == other.cardTextColorValue &&
          cardBorderColorValue == other.cardBorderColorValue &&
          textColorValue == other.textColorValue &&
          secondaryTextColorValue == other.secondaryTextColorValue &&
          accentColorValue == other.accentColorValue &&
          easyStatusColorValue == other.easyStatusColorValue &&
          hardStatusColorValue == other.hardStatusColorValue &&
          completedStatusColorValue == other.completedStatusColorValue &&
          fontFamily == other.fontFamily &&
          titleScale == other.titleScale &&
          topicTitleScale == other.topicTitleScale &&
          questionScale == other.questionScale &&
          scoreScale == other.scoreScale &&
          cardCornerRadius == other.cardCornerRadius &&
          cardElevation == other.cardElevation &&
          cardPadding == other.cardPadding &&
          layoutSpacing == other.layoutSpacing;

  @override
  int get hashCode => Object.hashAll([
    seedColorValue,
    backgroundColorValue,
    cardColorValue,
    cardTextColorValue,
    cardBorderColorValue,
    textColorValue,
    secondaryTextColorValue,
    accentColorValue,
    easyStatusColorValue,
    hardStatusColorValue,
    completedStatusColorValue,
    fontFamily,
    titleScale,
    topicTitleScale,
    questionScale,
    scoreScale,
    cardCornerRadius,
    cardElevation,
    cardPadding,
    layoutSpacing,
  ]);
}

enum PresentationFontFamily { system, serif, monospace }
