import 'dart:async';

class PlaybackDurationLimiter {
  Timer? _timer;
  int _generation = 0;

  void start({required Duration? duration, required void Function() onLimit}) {
    cancel();
    if (duration == null || duration <= Duration.zero) return;

    final generation = _generation;
    _timer = Timer(duration, () {
      if (generation != _generation) return;
      _timer = null;
      onLimit();
    });
  }

  void cancel() {
    _generation++;
    _timer?.cancel();
    _timer = null;
  }
}
