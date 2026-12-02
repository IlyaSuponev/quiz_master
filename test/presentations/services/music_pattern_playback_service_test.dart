import 'package:flutter_test/flutter_test.dart';
import 'package:quiz_master/presentations/services/music_pattern_playback_service.dart';

void main() {
  group('MusicPatternPlaybackService', () {
    test('uses sixteenth-note timing derived from tempo', () {
      expect(
        MusicPatternPlaybackService.stepDuration(120),
        const Duration(milliseconds: 125),
      );
      expect(
        MusicPatternPlaybackService.stepDuration(60),
        const Duration(milliseconds: 250),
      );
    });

    test('maps the 1–9 strength scale to SoLoud volume', () {
      expect(
        MusicPatternPlaybackService.volumeForStrength(1),
        closeTo(1 / 9, 0.0001),
      );
      expect(MusicPatternPlaybackService.volumeForStrength(9), 1);
      expect(
        () => MusicPatternPlaybackService.volumeForStrength(0),
        throwsRangeError,
      );
      expect(
        () => MusicPatternPlaybackService.volumeForStrength(10),
        throwsRangeError,
      );
    });
  });
}
