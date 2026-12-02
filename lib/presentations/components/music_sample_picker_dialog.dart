import 'package:flutter/material.dart';
import 'package:quiz_master/data/repositories/isar_music_sample_repository.dart';
import 'package:quiz_master/domain/models/music_sample.dart';
import 'package:quiz_master/l10n/generated/app_localizations.dart';

class MusicSamplePickerDialog extends StatefulWidget {
  const MusicSamplePickerDialog({
    super.key,
    required this.catalog,
    this.selectedFileId,
  });

  final MusicSampleCatalog catalog;
  final String? selectedFileId;

  @override
  State<MusicSamplePickerDialog> createState() =>
      _MusicSamplePickerDialogState();
}

class _MusicSamplePickerDialogState extends State<MusicSamplePickerDialog> {
  late final Future<List<MusicSample>> _samplesFuture;

  @override
  void initState() {
    super.initState();
    _samplesFuture = widget.catalog.readAll();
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

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return AlertDialog(
      title: Text(l10n.choosePatternSample),
      content: SizedBox(
        width: 440,
        child: FutureBuilder<List<MusicSample>>(
          future: _samplesFuture,
          builder: (context, snapshot) {
            if (snapshot.connectionState != ConnectionState.done) {
              return const Center(child: CircularProgressIndicator());
            }
            if (snapshot.hasError) {
              return Text(l10n.musicSamplesLoadError);
            }
            final samples = (snapshot.data ?? const <MusicSample>[])
                .where((sample) => sample.isAudioSample)
                .toList();
            if (samples.isEmpty) return Text(l10n.noMusicSamplesAvailable);
            return ListView.builder(
              shrinkWrap: true,
              itemCount: samples.length,
              itemBuilder: (context, index) {
                final sample = samples[index];
                return ListTile(
                  selected: sample.fileId == widget.selectedFileId,
                  leading: Icon(
                    sample.fileId == widget.selectedFileId
                        ? Icons.radio_button_checked
                        : Icons.graphic_eq,
                  ),
                  title: Text(_sampleName(sample, l10n)),
                  subtitle: Text(sample.fileName),
                  onTap: () => Navigator.of(context).pop(sample),
                );
              },
            );
          },
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.cancel),
        ),
      ],
    );
  }
}
