import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:quiz_master/domain/models/question.dart';
import 'package:quiz_master/presentations/services/background_music_policy.dart';

void main() {
  group('background music question-media policy', () {
    test('mutes for audio and video but not for images or no attachment', () {
      expect(
        BackgroundMusicPolicy.shouldMuteForQuestionMedia(
          QuestionMedia.audio(fileName: 'question.mp3', audioFileId: 'audio'),
        ),
        isTrue,
      );
      expect(
        BackgroundMusicPolicy.shouldMuteForQuestionMedia(
          QuestionMedia.video(fileName: 'question.mp4', videoFileId: 'video'),
        ),
        isTrue,
      );
      expect(
        BackgroundMusicPolicy.shouldMuteForQuestionMedia(
          QuestionMedia.image(
            fileName: 'question.png',
            bytes: Uint8List.fromList([1]),
          ),
        ),
        isFalse,
      );
      expect(BackgroundMusicPolicy.shouldMuteForQuestionMedia(null), isFalse);
    });

    test(
      'special sounds duck the configured background and media mute wins',
      () {
        expect(
          BackgroundMusicPolicy.effectiveVolume(
            volumePercent: 73,
            mutedForQuestionMedia: false,
            duckedForEffect: false,
          ),
          0.73,
        );
        expect(
          BackgroundMusicPolicy.effectiveVolume(
            volumePercent: 73,
            mutedForQuestionMedia: false,
            duckedForEffect: true,
          ),
          closeTo(0.146, 0.000001),
        );
        expect(
          BackgroundMusicPolicy.effectiveVolume(
            volumePercent: 73,
            mutedForQuestionMedia: true,
            duckedForEffect: true,
          ),
          0,
        );
        expect(
          BackgroundMusicPolicy.effectiveVolume(
            volumePercent: 120,
            mutedForQuestionMedia: false,
            duckedForEffect: false,
          ),
          1,
        );
      },
    );
  });
}
