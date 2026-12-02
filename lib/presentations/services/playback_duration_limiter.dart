import 'dart:async';

bool shouldApplyPlaybackLimit({
  required Duration? trackDuration,
  required Duration? playbackLimit,
}) =>
    playbackLimit != null &&
    (trackDuration == null ||
        trackDuration <= Duration.zero ||
        trackDuration > playbackLimit);

class PlaybackDurationLimiter {
  static const _fadeInterval = Duration(milliseconds: 50);

  Timer? _limitTimer;
  Timer? _fadeStartTimer;
  Timer? _fadeTimer;
  int _generation = 0;

  void start({
    required Duration? duration,
    required void Function() onLimit,
    Duration fadeOutDuration = Duration.zero,
    void Function(double volume)? onVolumeChanged,
  }) {
    cancel();
    if (duration == null || duration <= Duration.zero) return;

    final generation = _generation;
    final requestedFade = fadeOutDuration <= Duration.zero
        ? Duration.zero
        : fadeOutDuration;
    final effectiveFade = requestedFade > duration ? duration : requestedFade;

    if (effectiveFade > Duration.zero && onVolumeChanged != null) {
      _fadeStartTimer = Timer(duration - effectiveFade, () {
        if (generation != _generation) return;
        final fadeStartedAt = DateTime.now();
        _fadeTimer = Timer.periodic(_fadeInterval, (timer) {
          if (generation != _generation) {
            timer.cancel();
            return;
          }
          final elapsed = DateTime.now().difference(fadeStartedAt);
          final progress =
              (elapsed.inMicroseconds / effectiveFade.inMicroseconds)
                  .clamp(0.0, 1.0)
                  .toDouble();
          onVolumeChanged(1.0 - progress);
          if (progress >= 1.0) {
            timer.cancel();
            _fadeTimer = null;
          }
        });
      });
    }

    _limitTimer = Timer(duration, () {
      if (generation != _generation) return;
      cancel();
      onLimit();
    });
  }

  void cancel() {
    _generation++;
    _limitTimer?.cancel();
    _fadeStartTimer?.cancel();
    _fadeTimer?.cancel();
    _limitTimer = null;
    _fadeStartTimer = null;
    _fadeTimer = null;
  }
}
