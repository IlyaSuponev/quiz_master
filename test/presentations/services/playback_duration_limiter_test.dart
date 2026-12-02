import 'package:flutter_test/flutter_test.dart';
import 'package:quiz_master/presentations/services/playback_duration_limiter.dart';

void main() {
  test('invokes the stop callback when the duration limit expires', () async {
    final limiter = PlaybackDurationLimiter();
    var stopped = false;

    limiter.start(
      duration: const Duration(milliseconds: 20),
      onLimit: () => stopped = true,
    );
    await Future<void>.delayed(const Duration(milliseconds: 50));

    expect(stopped, isTrue);
    limiter.cancel();
  });

  test('zero or unlimited duration does not schedule a stop or fade', () async {
    final limiter = PlaybackDurationLimiter();
    final volumes = <double>[];
    var stopped = false;

    limiter.start(
      duration: null,
      fadeOutDuration: const Duration(seconds: 2),
      onVolumeChanged: volumes.add,
      onLimit: () => stopped = true,
    );
    await Future<void>.delayed(const Duration(milliseconds: 30));

    expect(stopped, isFalse);
    expect(volumes, isEmpty);
    limiter.cancel();
  });

  test('fades volume before stopping at the configured limit', () async {
    final limiter = PlaybackDurationLimiter();
    final volumes = <double>[];
    var stopped = false;

    limiter.start(
      duration: const Duration(milliseconds: 250),
      fadeOutDuration: const Duration(milliseconds: 150),
      onVolumeChanged: volumes.add,
      onLimit: () => stopped = true,
    );
    await Future<void>.delayed(const Duration(milliseconds: 300));

    expect(stopped, isTrue);
    expect(volumes, isNotEmpty);
    expect(volumes.first, lessThan(1));
    expect(volumes.every((volume) => volume >= 0 && volume <= 1), isTrue);
  });

  test('clamps fade-out to the playback limit', () async {
    final limiter = PlaybackDurationLimiter();
    final volumes = <double>[];
    var stopped = false;

    limiter.start(
      duration: const Duration(milliseconds: 100),
      fadeOutDuration: const Duration(seconds: 2),
      onVolumeChanged: volumes.add,
      onLimit: () => stopped = true,
    );
    await Future<void>.delayed(const Duration(milliseconds: 150));

    expect(stopped, isTrue);
    expect(volumes, isNotEmpty);
    expect(volumes.first, lessThan(1));
  });

  test('applies limits only to tracks longer than the selected duration', () {
    const limit = Duration(seconds: 3);

    expect(
      shouldApplyPlaybackLimit(
        trackDuration: const Duration(seconds: 2),
        playbackLimit: limit,
      ),
      isFalse,
    );
    expect(
      shouldApplyPlaybackLimit(trackDuration: limit, playbackLimit: limit),
      isFalse,
    );
    expect(
      shouldApplyPlaybackLimit(
        trackDuration: const Duration(seconds: 4),
        playbackLimit: limit,
      ),
      isTrue,
    );
    expect(
      shouldApplyPlaybackLimit(trackDuration: null, playbackLimit: limit),
      isTrue,
    );
    expect(
      shouldApplyPlaybackLimit(
        trackDuration: Duration.zero,
        playbackLimit: limit,
      ),
      isTrue,
    );
    expect(
      shouldApplyPlaybackLimit(
        trackDuration: const Duration(seconds: 4),
        playbackLimit: null,
      ),
      isFalse,
    );
  });

  test('cancel prevents the scheduled stop and fade', () async {
    final limiter = PlaybackDurationLimiter();
    final volumes = <double>[];
    var stopped = false;

    limiter.start(
      duration: const Duration(milliseconds: 100),
      fadeOutDuration: const Duration(milliseconds: 50),
      onVolumeChanged: volumes.add,
      onLimit: () => stopped = true,
    );
    limiter.cancel();
    await Future<void>.delayed(const Duration(milliseconds: 130));

    expect(stopped, isFalse);
    expect(volumes, isEmpty);
  });
}
