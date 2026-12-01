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

  test('zero or unlimited duration does not schedule a stop', () async {
    final limiter = PlaybackDurationLimiter();
    var stopped = false;

    limiter.start(duration: Duration.zero, onLimit: () => stopped = true);
    await Future<void>.delayed(const Duration(milliseconds: 30));

    expect(stopped, isFalse);
    limiter.cancel();
  });

  test('cancel prevents an already scheduled stop', () async {
    final limiter = PlaybackDurationLimiter();
    var stopped = false;

    limiter.start(
      duration: const Duration(milliseconds: 20),
      onLimit: () => stopped = true,
    );
    limiter.cancel();
    await Future<void>.delayed(const Duration(milliseconds: 40));

    expect(stopped, isFalse);
  });
}
