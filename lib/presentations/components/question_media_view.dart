import 'dart:async';
import 'dart:io';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/material.dart';
import 'package:quiz_master/data/storage/video_file_storage.dart';
import 'package:quiz_master/domain/models/question.dart';
import 'package:quiz_master/l10n/generated/app_localizations.dart';
import 'package:video_player/video_player.dart';

typedef AudioPlayerFactory = AudioPlayer Function();

class QuestionMediaView extends StatefulWidget {
  const QuestionMediaView({
    super.key,
    required this.media,
    this.autoplay = false,
    this.maxHeight = 320,
    this.audioPlayerFactory,
  });

  final QuestionMedia media;
  final bool autoplay;
  final double maxHeight;
  final AudioPlayerFactory? audioPlayerFactory;

  @override
  State<QuestionMediaView> createState() => _QuestionMediaViewState();
}

class _QuestionMediaViewState extends State<QuestionMediaView> {
  VideoPlayerController? _controller;
  AudioPlayer? _audioPlayer;
  StreamSubscription<PlayerState>? _audioStateSubscription;
  StreamSubscription<Duration>? _audioPositionSubscription;
  StreamSubscription<Duration>? _audioDurationSubscription;
  StreamSubscription<void>? _audioCompleteSubscription;
  Object? _loadError;
  bool _isLoading = false;
  PlayerState _audioState = PlayerState.stopped;
  Duration _audioDuration = Duration.zero;
  Duration _audioPosition = Duration.zero;
  int _loadGeneration = 0;

  @override
  void initState() {
    super.initState();
    _isLoading = widget.media.type != QuestionMediaType.image;
    if (widget.media.type == QuestionMediaType.video) {
      unawaited(_loadVideoIfNeeded());
    } else if (widget.media.type == QuestionMediaType.audio) {
      unawaited(_loadAudioIfNeeded());
    }
  }

  @override
  void didUpdateWidget(covariant QuestionMediaView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.media != widget.media) {
      _loadGeneration++;
      _disposeController();
      _disposeAudioPlayer();
      _loadError = null;
      _audioState = PlayerState.stopped;
      _audioDuration = Duration.zero;
      _audioPosition = Duration.zero;
      _isLoading = widget.media.type != QuestionMediaType.image;
      if (widget.media.type == QuestionMediaType.video) {
        unawaited(_loadVideoIfNeeded());
      } else if (widget.media.type == QuestionMediaType.audio) {
        unawaited(_loadAudioIfNeeded());
      }
    }
  }

  Future<void> _loadVideoIfNeeded() async {
    if (widget.media.type != QuestionMediaType.video) return;

    final generation = ++_loadGeneration;
    VideoPlayerController? controller;
    try {
      final media = widget.media;
      final sourcePath = media.sourcePath;
      final fileId = media.videoFileId;
      final path =
          sourcePath ??
          (fileId == null
              ? throw StateError('Video has no stored file ID')
              : await VideoFileStorage.instance.resolveVideo(fileId));
      controller = VideoPlayerController.file(File(path));
      await controller.initialize();
      if (widget.autoplay) await controller.play();
      if (!mounted || generation != _loadGeneration) {
        await controller.dispose();
        return;
      }
      setState(() {
        _controller = controller;
        _isLoading = false;
      });
    } catch (error) {
      await controller?.dispose();
      if (!mounted || generation != _loadGeneration) return;
      setState(() {
        _loadError = error;
        _isLoading = false;
      });
    }
  }

  Future<void> _loadAudioIfNeeded() async {
    final media = widget.media;
    if (media.type != QuestionMediaType.audio) return;

    final generation = ++_loadGeneration;
    AudioPlayer? player;
    try {
      final sourcePath =
          media.sourcePath ??
          await VideoFileStorage.instance.resolveAudio(media.audioFileId!);
      player = widget.audioPlayerFactory?.call() ?? AudioPlayer();
      _audioPlayer = player;
      _audioStateSubscription = player.onPlayerStateChanged.listen((state) {
        if (mounted && generation == _loadGeneration) {
          setState(() => _audioState = state);
        }
      });
      _audioPositionSubscription = player.onPositionChanged.listen((position) {
        if (mounted && generation == _loadGeneration) {
          setState(() => _audioPosition = position);
        }
      });
      _audioDurationSubscription = player.onDurationChanged.listen((duration) {
        if (mounted && generation == _loadGeneration) {
          setState(() => _audioDuration = duration);
        }
      });
      _audioCompleteSubscription = player.onPlayerComplete.listen((_) {
        if (mounted && generation == _loadGeneration) {
          setState(() {
            _audioPosition = Duration.zero;
            _audioState = PlayerState.stopped;
          });
        }
      });
      await player.setReleaseMode(ReleaseMode.stop);
      await player.setSource(DeviceFileSource(sourcePath));
      if (widget.autoplay) await player.resume();
      final duration = await player.getDuration();
      if (!mounted || generation != _loadGeneration) {
        await player.dispose();
        return;
      }
      setState(() {
        _audioDuration = duration ?? Duration.zero;
        _isLoading = false;
      });
    } catch (error) {
      await player?.dispose();
      if (!mounted || generation != _loadGeneration) return;
      _audioPlayer = null;
      setState(() {
        _loadError = error;
        _isLoading = false;
      });
    }
  }

  void _disposeController() {
    final controller = _controller;
    _controller = null;
    if (controller != null) unawaited(controller.dispose());
  }

  void _disposeAudioPlayer() {
    unawaited(_audioStateSubscription?.cancel());
    unawaited(_audioPositionSubscription?.cancel());
    unawaited(_audioDurationSubscription?.cancel());
    unawaited(_audioCompleteSubscription?.cancel());
    _audioStateSubscription = null;
    _audioPositionSubscription = null;
    _audioDurationSubscription = null;
    _audioCompleteSubscription = null;
    final player = _audioPlayer;
    _audioPlayer = null;
    if (player != null) unawaited(player.dispose());
  }

  Future<void> _toggleAudio() async {
    final player = _audioPlayer;
    if (player == null) return;
    try {
      if (_audioState == PlayerState.playing) {
        await player.pause();
      } else {
        if (_audioDuration > Duration.zero &&
            _audioPosition >= _audioDuration) {
          await player.seek(Duration.zero);
        }
        await player.resume();
      }
    } catch (error) {
      if (!mounted) return;
      setState(() => _loadError = error);
    }
  }

  Future<void> _seekAudio(double milliseconds) async {
    try {
      await _audioPlayer?.seek(Duration(milliseconds: milliseconds.round()));
    } catch (error) {
      if (!mounted) return;
      setState(() => _loadError = error);
    }
  }

  @override
  void dispose() {
    _loadGeneration++;
    _disposeController();
    _disposeAudioPlayer();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final media = widget.media;
    if (media.type == QuestionMediaType.image) {
      final bytes = media.imageBytes;
      if (bytes == null || bytes.isEmpty) return _unavailable(context);
      return ConstrainedBox(
        constraints: BoxConstraints(maxHeight: widget.maxHeight),
        child: Image.memory(
          bytes,
          fit: BoxFit.contain,
          errorBuilder: (context, error, stackTrace) => _unavailable(context),
        ),
      );
    }

    if (media.type == QuestionMediaType.audio) {
      return _buildAudioPlayer(context);
    }

    if (_isLoading) {
      return SizedBox(
        height: widget.maxHeight,
        child: const Center(child: CircularProgressIndicator()),
      );
    }
    if (_loadError != null) {
      return _playbackError(context, _loadError!);
    }
    final controller = _controller;
    if (controller == null) return _unavailable(context);

    final aspectRatio = controller.value.aspectRatio;
    return ConstrainedBox(
      constraints: BoxConstraints(maxHeight: widget.maxHeight),
      child: AspectRatio(
        aspectRatio: aspectRatio.isFinite && aspectRatio > 0
            ? aspectRatio
            : 16 / 9,
        child: ColoredBox(
          color: Colors.black,
          child: ValueListenableBuilder<VideoPlayerValue>(
            valueListenable: controller,
            builder: (context, value, _) => Stack(
              alignment: Alignment.center,
              children: [
                VideoPlayer(controller),
                IconButton.filledTonal(
                  onPressed: () =>
                      value.isPlaying ? controller.pause() : controller.play(),
                  iconSize: 36,
                  icon: Icon(value.isPlaying ? Icons.pause : Icons.play_arrow),
                ),
                Positioned(
                  left: 12,
                  right: 12,
                  bottom: 8,
                  child: VideoProgressIndicator(
                    controller,
                    allowScrubbing: true,
                    colors: VideoProgressColors(
                      playedColor: Theme.of(context).colorScheme.primary,
                      bufferedColor: Colors.white54,
                      backgroundColor: Colors.white24,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildAudioPlayer(BuildContext context) {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (_loadError != null) return _playbackError(context, _loadError!);
    if (_audioPlayer == null) return _unavailable(context);

    final durationMs = _audioDuration.inMilliseconds.toDouble();
    final positionMs = _audioPosition.inMilliseconds
        .clamp(0, _audioDuration.inMilliseconds)
        .toDouble();
    return Row(
      children: [
        IconButton.filledTonal(
          tooltip: _audioState == PlayerState.playing
              ? AppLocalizations.of(context)!.pauseAudio
              : AppLocalizations.of(context)!.playAudio,
          onPressed: _toggleAudio,
          icon: Icon(
            _audioState == PlayerState.playing ? Icons.pause : Icons.play_arrow,
          ),
        ),
        Expanded(
          child: Slider(
            value: durationMs <= 0 ? 0 : positionMs.clamp(0, durationMs),
            max: durationMs > 0 ? durationMs : 1,
            onChanged: durationMs <= 0 ? null : _seekAudio,
          ),
        ),
        Text(
          '${_formatDuration(_audioPosition)} / ${_formatDuration(_audioDuration)}',
          style: Theme.of(context).textTheme.labelSmall,
        ),
      ],
    );
  }

  String _formatDuration(Duration value) {
    String twoDigits(int number) => number.toString().padLeft(2, '0');
    final minutes = twoDigits(value.inMinutes.remainder(60));
    final seconds = twoDigits(value.inSeconds.remainder(60));
    final hours = value.inHours;
    return hours > 0 ? '$hours:$minutes:$seconds' : '$minutes:$seconds';
  }

  Widget _unavailable(BuildContext context) =>
      Center(child: Text(AppLocalizations.of(context)!.mediaUnavailable));

  Widget _playbackError(BuildContext context, Object error) => Center(
    child: Text(
      AppLocalizations.of(context)!.mediaPlaybackError(error.toString()),
      textAlign: TextAlign.center,
    ),
  );
}
