import 'dart:async';

import 'package:audioplayers/audioplayers.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:quiz_master/data/database/isar_database.dart';
import 'package:quiz_master/data/repositories/isar_music_sample_repository.dart';
import 'package:quiz_master/data/storage/video_file_storage.dart';
import 'package:quiz_master/domain/models/music_sample.dart';
import 'package:quiz_master/l10n/generated/app_localizations.dart';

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
  late final Stream<List<MusicSample>> _sampleStream;
  StreamSubscription<void>? _completeSubscription;
  int? _playingSampleId;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _sampleStream = _repository.watch();
    _completeSubscription = _previewPlayer.onPlayerComplete.listen((_) {
      if (mounted) setState(() => _playingSampleId = null);
    });
  }

  @override
  void dispose() {
    _completeSubscription?.cancel();
    unawaited(_previewPlayer.dispose());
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

  Future<void> _togglePreview(MusicSample sample) async {
    final l10n = AppLocalizations.of(context)!;
    if (_playingSampleId == sample.id) {
      await _previewPlayer.stop();
      if (mounted) setState(() => _playingSampleId = null);
      return;
    }
    try {
      final path = await VideoFileStorage.instance.resolveAudio(sample.fileId);
      await _previewPlayer.stop();
      await _previewPlayer.setReleaseMode(ReleaseMode.stop);
      await _previewPlayer.setSource(DeviceFileSource(path));
      if (mounted) setState(() => _playingSampleId = sample.id);
      await _previewPlayer.resume();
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
      if (_playingSampleId == sample.id) {
        await _previewPlayer.stop();
        if (mounted) setState(() => _playingSampleId = null);
      }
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
        _ => sample.name,
      };

  void _showMessage(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.musicSampleLibrary)),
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
          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: samples.length,
            separatorBuilder: (_, _) => const Divider(height: 1),
            itemBuilder: (context, index) {
              final sample = samples[index];
              return ListTile(
                leading: IconButton(
                  tooltip: _playingSampleId == sample.id
                      ? l10n.pauseAudio
                      : l10n.playAudio,
                  onPressed: () => _togglePreview(sample),
                  icon: Icon(
                    _playingSampleId == sample.id
                        ? Icons.stop_circle_outlined
                        : Icons.play_circle_outline,
                  ),
                ),
                title: Text(_sampleName(sample, l10n)),
                subtitle: Text(sample.fileName),
                trailing: sample.isBuiltIn
                    ? Chip(label: Text(l10n.builtInSample))
                    : IconButton(
                        tooltip: l10n.removeSample,
                        onPressed: () => _deleteSample(sample),
                        icon: const Icon(Icons.delete_outline),
                      ),
              );
            },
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
