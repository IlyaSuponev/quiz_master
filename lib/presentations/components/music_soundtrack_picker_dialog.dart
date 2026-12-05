import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:quiz_master/data/repositories/isar_music_sample_repository.dart';
import 'package:quiz_master/domain/models/music_sample.dart';
import 'package:quiz_master/domain/models/quiz_soundtrack.dart';
import 'package:quiz_master/domain/music/music_pattern.dart';
import 'package:quiz_master/l10n/generated/app_localizations.dart';

class MusicSoundtrackPickerDialog extends StatefulWidget {
  const MusicSoundtrackPickerDialog({
    super.key,
    required this.catalog,
    this.selectedFileId,
    this.allowPatterns = true,
  });

  final MusicSampleCatalog catalog;
  final String? selectedFileId;
  final bool allowPatterns;

  @override
  State<MusicSoundtrackPickerDialog> createState() =>
      _MusicSoundtrackPickerDialogState();
}

class _MusicSoundtrackPickerDialogState
    extends State<MusicSoundtrackPickerDialog> {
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

  late final Future<List<MusicSample>> _itemsFuture;

  @override
  void initState() {
    super.initState();
    _itemsFuture = widget.catalog.readAll();
  }

  String _itemName(MusicSample item, AppLocalizations l10n) =>
      switch (item.builtInKey) {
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
        _ => item.name,
      };

  Future<void> _pickFile() async {
    final l10n = AppLocalizations.of(context)!;
    try {
      final file = await FilePicker.pickFile(
        type: FileType.custom,
        allowedExtensions: _audioExtensions,
      );
      if (file == null) return;
      final sourcePath = file.path;
      if (sourcePath == null) {
        _showMessage(l10n.mediaUnavailable);
        return;
      }
      if (!mounted) return;
      Navigator.of(context)
          .pop(QuizSoundtrack(fileName: file.name, sourcePath: sourcePath));
    } catch (error) {
      _showMessage(l10n.mediaSelectionError(error.toString()));
    }
  }

  void _select(MusicSample item) {
    if (item.pattern != null) {
      try {
        item.pattern!.validatedPattern;
        Navigator.of(context)
            .pop(QuizSoundtrack(fileName: item.name, pattern: item.pattern));
      } on MusicPatternFormatException catch (error) {
        _showMessage(error.toString());
      }
      return;
    }
    final fileId = item.fileId;
    if (fileId == null) return;
    Navigator.of(context)
        .pop(QuizSoundtrack(fileName: item.fileName, fileId: fileId));
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return AlertDialog(
      title: Text(l10n.chooseSoundtrack),
      content: SizedBox(
        width: 480,
        child: FutureBuilder<List<MusicSample>>(
          future: _itemsFuture,
          builder: (context, snapshot) {
            if (snapshot.connectionState != ConnectionState.done) {
              return const Center(child: CircularProgressIndicator());
            }
            if (snapshot.hasError) {
              return Text(l10n.musicSamplesLoadError);
            }
            final items = (snapshot.data ?? const <MusicSample>[])
                .where((item) => widget.allowPatterns || item.pattern == null)
                .toList();
            if (items.isEmpty) return Text(l10n.noMusicSamplesAvailable);
            return ListView.builder(
              shrinkWrap: true,
              itemCount: items.length,
              itemBuilder: (context, index) {
                final item = items[index];
                final isPattern = item.pattern != null;
                final subtitle = isPattern
                    ? l10n.savedPatternDescription(
                        item.pattern!.validatedPattern.tempo,
                        item.pattern!.validatedPattern.bars,
                      )
                    : item.fileName;
                return ListTile(
                  selected: item.fileId == widget.selectedFileId,
                  leading: Icon(
                    isPattern ? Icons.queue_music : Icons.graphic_eq,
                  ),
                  title: Text(_itemName(item, l10n)),
                  subtitle: Text(subtitle),
                  onTap: () => _select(item),
                );
              },
            );
          },
        ),
      ),
      actions: [
        TextButton.icon(
          onPressed: _pickFile,
          icon: const Icon(Icons.audio_file_outlined),
          label: Text(l10n.chooseAudioFile),
        ),
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.cancel),
        ),
      ],
    );
  }
}
