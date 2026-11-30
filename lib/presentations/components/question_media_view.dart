import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:quiz_master/data/storage/video_file_storage.dart';
import 'package:quiz_master/domain/models/question.dart';
import 'package:quiz_master/l10n/generated/app_localizations.dart';
import 'package:video_player/video_player.dart';

class QuestionMediaView extends StatefulWidget {
  const QuestionMediaView({
    super.key,
    required this.media,
    this.autoplay = false,
    this.maxHeight = 320,
  });

  final QuestionMedia media;
  final bool autoplay;
  final double maxHeight;

  @override
  State<QuestionMediaView> createState() => _QuestionMediaViewState();
}

class _QuestionMediaViewState extends State<QuestionMediaView> {
  VideoPlayerController? _controller;
  Object? _loadError;
  bool _isLoading = false;
  int _loadGeneration = 0;

  @override
  void initState() {
    super.initState();
    _isLoading = widget.media.type == QuestionMediaType.video;
    if (_isLoading) unawaited(_loadVideoIfNeeded());
  }

  @override
  void didUpdateWidget(covariant QuestionMediaView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.media != widget.media) {
      _loadGeneration++;
      _disposeController();
      _loadError = null;
      _isLoading = widget.media.type == QuestionMediaType.video;
      if (_isLoading) unawaited(_loadVideoIfNeeded());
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

  void _disposeController() {
    final controller = _controller;
    _controller = null;
    if (controller != null) unawaited(controller.dispose());
  }

  @override
  void dispose() {
    _loadGeneration++;
    _disposeController();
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

  Widget _unavailable(BuildContext context) =>
      Center(child: Text(AppLocalizations.of(context)!.mediaUnavailable));

  Widget _playbackError(BuildContext context, Object error) => Center(
    child: Text(
      AppLocalizations.of(context)!.mediaPlaybackError(error.toString()),
      textAlign: TextAlign.center,
    ),
  );
}
