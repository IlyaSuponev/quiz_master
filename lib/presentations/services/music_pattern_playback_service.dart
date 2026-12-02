import 'dart:async';

import 'package:flutter_soloud/flutter_soloud.dart';
import 'package:quiz_master/domain/music/music_pattern.dart';
import 'package:quiz_master/domain/music/music_pattern_soundtrack.dart';

/// Schedules validated pattern hits against SoLoud's audio-engine clock.
class MusicPatternPlaybackService {
  MusicPatternPlaybackService({SoLoud? soloud})
    : _soloud = soloud ?? SoLoud.instance;

  final SoLoud _soloud;
  final Map<String, AudioSource> _sources = {};
  Timer? _scheduleTimer;
  Timer? _limitTimer;
  Timer? _fadeTimer;
  int _generation = 0;
  Future<void> _operationQueue = Future<void>.value();
  Duration _nextLoopStart = Duration.zero;
  Duration _patternStartTime = Duration.zero;
  Duration _loopDuration = Duration.zero;
  Duration? _playbackLimit;

  static Duration stepDuration(int tempo) =>
      Duration(microseconds: Duration.microsecondsPerMinute ~/ tempo ~/ 4);

  static double volumeForStrength(int strength) {
    if (strength < 1 || strength > 9) {
      throw RangeError.range(strength, 1, 9, 'strength');
    }
    return strength / 9;
  }

  Future<void> play({
    required MusicPatternSoundtrack patternSoundtrack,
    required Future<String> Function(MusicPatternSample sample) resolveSample,
    required Duration? playbackLimit,
    required Duration fadeOutDuration,
  }) {
    final pattern = patternSoundtrack.validatedPattern;
    final generation = ++_generation;
    return _enqueue(() async {
      await _stopCurrent();
      if (generation != _generation) return;
      try {
        if (!_soloud.isInitialized) await _soloud.init(sampleRate: 48000);
        for (final sampleName in pattern.sampleAliases.values.toSet()) {
          final sample = patternSoundtrack.samples[sampleName]!;
          _sources[sampleName] = await _soloud.loadFile(
            await resolveSample(sample),
            mode: LoadMode.memory,
          );
        }
        if (generation != _generation) {
          await _releaseSources();
          return;
        }

        _playbackLimit = playbackLimit != null && playbackLimit > Duration.zero
            ? playbackLimit
            : null;
        _loopDuration = stepDuration(pattern.tempo) * pattern.stepCount;
        final startAt =
            _soloud.getEngineTime() + const Duration(milliseconds: 250);
        _patternStartTime = startAt;
        _nextLoopStart = startAt;
        _scheduleLoop(pattern, startAt);
        _nextLoopStart += _loopDuration;
        _scheduleTimer = Timer.periodic(const Duration(milliseconds: 100), (_) {
          if (generation != _generation || !_soloud.isInitialized) return;
          final horizon = _soloud.getEngineTime() + const Duration(seconds: 2);
          while (_nextLoopStart <= horizon) {
            _scheduleLoop(pattern, _nextLoopStart);
            _nextLoopStart += _loopDuration;
          }
        });

        final limit = _playbackLimit;
        if (limit != null) {
          final fade = fadeOutDuration <= Duration.zero
              ? Duration.zero
              : fadeOutDuration > limit
              ? limit
              : fadeOutDuration;
          if (fade == Duration.zero) {
            _limitTimer = Timer(limit, () => unawaited(stop()));
          } else {
            _limitTimer = Timer(limit - fade, () {
              if (generation != _generation) return;
              final fadeStartedAt = DateTime.now();
              _fadeTimer = Timer.periodic(const Duration(milliseconds: 50), (
                timer,
              ) {
                if (generation != _generation) {
                  timer.cancel();
                  return;
                }
                final elapsed = DateTime.now().difference(fadeStartedAt);
                final progress = (elapsed.inMicroseconds / fade.inMicroseconds)
                    .clamp(0.0, 1.0)
                    .toDouble();
                _soloud.setGlobalVolume(1.0 - progress);
                if (progress >= 1) {
                  timer.cancel();
                  unawaited(stop());
                }
              });
            });
          }
        }
      } catch (_) {
        await _stopCurrent();
        rethrow;
      }
    });
  }

  Future<void> _enqueue(Future<void> Function() action) {
    final result = _operationQueue.then((_) => action());
    _operationQueue = result.catchError((Object _) {});
    return result;
  }

  void _scheduleLoop(MusicPattern pattern, Duration startAt) {
    final loopStartOffset = startAt - _patternStartTime;
    for (final hit in pattern.hits) {
      final hitOffset = stepDuration(pattern.tempo) * hit.step;
      if (_playbackLimit != null &&
          loopStartOffset + hitOffset >= _playbackLimit!) {
        continue;
      }
      final source = _sources[pattern.sampleAliases[hit.sampleAlias]];
      if (source == null) continue;
      _soloud.playScheduled(
        source,
        startAt + hitOffset,
        volume: volumeForStrength(hit.strength),
      );
    }
  }

  Future<void> stop() {
    _generation++;
    return _enqueue(_stopCurrent);
  }

  Future<void> _stopCurrent() async {
    _scheduleTimer?.cancel();
    _limitTimer?.cancel();
    _fadeTimer?.cancel();
    _scheduleTimer = null;
    _limitTimer = null;
    _fadeTimer = null;
    if (_soloud.isInitialized) {
      _soloud.stopAll();
      _soloud.setGlobalVolume(1);
    }
    await _releaseSources();
    _playbackLimit = null;
    _patternStartTime = Duration.zero;
    _nextLoopStart = Duration.zero;
    _loopDuration = Duration.zero;
  }

  Future<void> dispose() {
    _generation++;
    return _enqueue(() async {
      await _stopCurrent();
      if (_soloud.isInitialized) await _soloud.deinitAsync();
    });
  }

  Future<void> _releaseSources() async {
    for (final source in _sources.values.toSet()) {
      if (_soloud.isInitialized) await _soloud.disposeSource(source);
    }
    _sources.clear();
  }
}
