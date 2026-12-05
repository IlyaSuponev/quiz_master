import 'package:quiz_master/domain/models/question.dart';

/// Volume and question-media rules for quiz background music.
class BackgroundMusicPolicy {
  const BackgroundMusicPolicy._();

  static bool shouldMuteForQuestionMedia(QuestionMedia? media) =>
      media?.type == QuestionMediaType.audio ||
      media?.type == QuestionMediaType.video;

  static double effectiveVolume({
    required int volumePercent,
    required bool mutedForQuestionMedia,
    required bool duckedForEffect,
  }) {
    if (mutedForQuestionMedia) return 0;
    final baseVolume = volumePercent.clamp(0, 100) / 100;
    return duckedForEffect ? baseVolume * 0.2 : baseVolume;
  }
}
