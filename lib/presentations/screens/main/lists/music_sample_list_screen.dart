import 'dart:async';

import 'package:audioplayers/audioplayers.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:quiz_master/data/database/isar_database.dart';
import 'package:quiz_master/data/repositories/isar_music_sample_repository.dart';
import 'package:quiz_master/data/storage/video_file_storage.dart';
import 'package:quiz_master/domain/models/music_sample.dart';
import 'package:quiz_master/l10n/generated/app_localizations.dart';
import 'package:quiz_master/presentations/components/music_pattern_editor_dialog.dart';
import 'package:quiz_master/presentations/services/music_pattern_playback_service.dart';

class MusicSampleListScreen extends StatefulWidget {
  const MusicSampleListScreen({super.key});

  @override
  State<MusicSampleListScreen> createState() => _MusicSampleListScreenState();
}

class _MusicSampleListScreenState extends State<MusicSampleListScreen> {
  static const _audioExtensions = [
    'aac',
    'flac',
    'm4a',
    'mp3',
    'oga',
    'ogg',
    'opus',
    'wav',
  ];

  final _repository = IsarMusicSampleRepository(db: IsarDatabase.instance);
  final _previewPlayer = AudioPlayer();
  final _patternPlayback = MusicPatternPlaybackService();
  late final Stream<List<MusicSample>> _sampleStream;
  Timer? _repeatTimer;
  int? _playingSampleId;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _sampleStream = _repository.watch();
  }

  @override
  void dispose() {
    _repeatTimer?.cancel();
    unawaited(_previewPlayer.dispose());
    unawaited(_patternPlayback.dispose());
    super.dispose();
  }

  Future<void> _importSample() async {
    final l10n = AppLocalizations.of(context)!;
    try {
      final file = await FilePicker.pickFile(
        type: FileType.custom,
        allowedExtensions: _audioExtensions,
      );
      if (file == null) return;
      final path = file.path;
      if (path == null) {
        _showMessage(l10n.mediaUnavailable);
        return;
      }
      setState(() => _busy = true);
      await _repository.importSample(sourcePath: path, fileName: file.name);
    } catch (error) {
      _showMessage(l10n.mediaSelectionError(error.toString()));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _stopPreview() async {
    _repeatTimer?.cancel();
    _repeatTimer = null;
    await _previewPlayer.stop();
    await _patternPlayback.stop();
    if (mounted) setState(() => _playingSampleId = null);
  }

  Future<void> _togglePreview(MusicSample sample) async {
    final l10n = AppLocalizations.of(context)!;
    if (_playingSampleId == sample.id) {
      await _stopPreview();
      return;
    }
    await _stopPreview();
    try {
      final pattern = sample.pattern;
      if (pattern != null) {
        await _patternPlayback.play(
          patternSoundtrack: pattern,
          resolveSample: (patternSample) async {
            final path = patternSample.sourcePath;
            return path ??
                await VideoFileStorage.instance.resolveAudio(
                  patternSample.fileId!,
                );
          },
          playbackLimit: null,
          fadeOutDuration: Duration.zero,
        );
        if (mounted) setState(() => _playingSampleId = sample.id);
        return;
      }

      final fileId = sample.fileId;
      if (fileId == null) return;
      final path = await VideoFileStorage.instance.resolveAudio(fileId);
      await _previewPlayer.setReleaseMode(ReleaseMode.stop);
      await _previewPlayer.setVolume(1);
      await _previewPlayer.setSource(DeviceFileSource(path));
      final sampleDuration = await _previewPlayer.getDuration();
      if (!mounted) return;
      setState(() => _playingSampleId = sample.id);
      await _previewPlayer.resume();

      final minimumInterval = const Duration(milliseconds: 700);
      final repeatInterval =
          sampleDuration == null ||
              sampleDuration + const Duration(milliseconds: 350) <
                  minimumInterval
          ? minimumInterval
          : sampleDuration + const Duration(milliseconds: 350);
      _repeatTimer = Timer.periodic(repeatInterval, (_) async {
        if (!mounted || _playingSampleId != sample.id) return;
        try {
          await _previewPlayer.seek(Duration.zero);
          await _previewPlayer.resume();
        } catch (error) {
          _showMessage(l10n.mediaPlaybackError(error.toString()));
          await _stopPreview();
        }
      });
    } catch (error) {
      if (mounted) setState(() => _playingSampleId = null);
      _showMessage(l10n.mediaPlaybackError(error.toString()));
    }
  }

  Future<void> _deleteSample(MusicSample sample) async {
    final l10n = AppLocalizations.of(context)!;
    final delete = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.removeSample),
        content: Text(l10n.removeSampleConfirmation(sample.name)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(l10n.removeSample),
          ),
        ],
      ),
    );
    if (delete != true) return;
    try {
      if (_playingSampleId == sample.id) await _stopPreview();
      await _repository.deleteSample(sample);
    } catch (error) {
      _showMessage(l10n.mediaSelectionError(error.toString()));
    }
  }

  String _sampleName(MusicSample sample, AppLocalizations l10n) =>
      switch (sample.builtInKey) {
        'kick' => l10n.sampleKick,
        'snare' => l10n.sampleSnare,
        'closed_hat' => l10n.sampleClosedHat,
        'low_kick' => l10n.sampleLowKick,
        'open_hat' => l10n.sampleOpenHat,
        'clap' => l10n.sampleClap,
        'low_tom' => l10n.sampleLowTom,
        'piano_c4' => l10n.samplePianoC4,
        'trumpet_c4' => l10n.sampleTrumpetC4,
        'trombone_g3' => l10n.sampleTromboneG3,
        'flute_c5' => l10n.sampleFluteC5,
        'marimba_c5' => l10n.sampleMarimbaC5,
        'strings_c4' => l10n.sampleStringsC4,
        'synth_bass_c2' => l10n.sampleSynthBassC2,
        _ => sample.name,
      };

  String _sampleDescription(MusicSample sample, AppLocalizations l10n) {
    final pattern = sample.pattern;
    if (pattern == null) return sample.fileName;
    try {
      final parsed = pattern.validatedPattern;
      return l10n.savedPatternDescription(parsed.tempo, parsed.bars);
    } on Object {
      return l10n.patternInvalid;
    }
  }

  void _showMessage(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.musicSampleLibrary),
        actions: [
          TextButton.icon(
            onPressed: _busy
                ? null
                : () => showDialog<void>(
                    context: context,
                    builder: (_) =>
                        MusicPatternEditorDialog(sampleCatalog: _repository),
                  ),
            icon: const Icon(Icons.queue_music),
            label: Text(l10n.createPattern),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: StreamBuilder<List<MusicSample>>(
        stream: _sampleStream,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError || !snapshot.hasData) {
            return Center(child: Text(l10n.musicSamplesLoadError));
          }
          final samples = snapshot.data!;
          if (samples.isEmpty) {
            return Center(child: Text(l10n.musicSampleLibraryEmpty));
          }
          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    l10n.samplePreviewRepeatHint,
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ),
              ),
              Expanded(
                child: ListView.separated(
                  padding: const EdgeInsets.all(16),
                  itemCount: samples.length,
                  separatorBuilder: (_, _) => const Divider(height: 1),
                  itemBuilder: (context, index) {
                    final sample = samples[index];
                    return ListTile(
                      leading: IconButton(
                        tooltip: _playingSampleId == sample.id
                            ? l10n.stopPreview
                            : l10n.playAudio,
                        onPressed: () => _togglePreview(sample),
                        icon: Icon(
                          _playingSampleId == sample.id
                              ? Icons.stop_circle_outlined
                              : Icons.play_circle_outline,
                        ),
                      ),
                      title: Text(_sampleName(sample, l10n)),
                      subtitle: Text(_sampleDescription(sample, l10n)),
                      trailing: sample.isBuiltIn
                          ? Chip(label: Text(l10n.builtInSample))
                          : sample.isPattern
                          ? Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Chip(label: Text(l10n.savedPattern)),
                                IconButton(
                                  tooltip: l10n.removeSample,
                                  onPressed: () => _deleteSample(sample),
                                  icon: const Icon(Icons.delete_outline),
                                ),
                              ],
                            )
                          : IconButton(
                              tooltip: l10n.removeSample,
                              onPressed: () => _deleteSample(sample),
                              icon: const Icon(Icons.delete_outline),
                            ),
                    );
                  },
                ),
              ),
            ],
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _busy ? null : _importSample,
        icon: _busy
            ? const SizedBox.square(
                dimension: 18,
                child: CircularProgressIndicator(strokeWidth: 2),
              )
            : const Icon(Icons.add),
        label: Text(l10n.addMusicSample),
      ),
    );
  }
}
