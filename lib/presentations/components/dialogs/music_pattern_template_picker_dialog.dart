import 'package:flutter/material.dart';
import 'package:quiz_master/data/repositories/isar_music_sample_repository.dart';
import 'package:quiz_master/domain/models/music_sample.dart';
import 'package:quiz_master/domain/models/quiz_soundtrack.dart';
import 'package:quiz_master/domain/music/music_pattern_soundtrack.dart';
import 'package:quiz_master/domain/music/music_pattern_template.dart';
import 'package:quiz_master/l10n/generated/app_localizations.dart';

class MusicPatternTemplatePickerDialog extends StatefulWidget {
  const MusicPatternTemplatePickerDialog({super.key, required this.catalog});

  final MusicSampleCatalog catalog;

  @override
  State<MusicPatternTemplatePickerDialog> createState() =>
      _MusicPatternTemplatePickerDialogState();
}

class _MusicPatternTemplatePickerDialogState
    extends State<MusicPatternTemplatePickerDialog> {
  late final Future<List<MusicSample>> _itemsFuture;

  @override
  void initState() {
    super.initState();
    _itemsFuture = widget.catalog.readAll();
  }

  String _presetName(String key, AppLocalizations l10n) => switch (key) {
    'jazz' => l10n.patternPresetJazz,
    'retro' => l10n.patternPresetRetro,
    'detective' => l10n.patternPresetDetective,
    _ => key,
  };

  void _selectPreset(
    MusicPatternTemplatePreset preset,
    List<MusicSample> samples,
  ) {
    final l10n = AppLocalizations.of(context)!;
    final resolvedSamples = <String, MusicPatternSample>{};
    for (final entry in preset.sampleBuiltInKeys.entries) {
      MusicSample? sample;
      for (final item in samples) {
        if (item.builtInKey == entry.value) {
          sample = item;
          break;
        }
      }
      final fileId = sample?.fileId;
      if (sample == null || fileId == null) {
        _showMessage(l10n.patternTemplateSampleUnavailable);
        return;
      }
      resolvedSamples[entry.key] = MusicPatternSample(
        fileName: sample.fileName,
        fileId: fileId,
      );
    }
    Navigator.of(context).pop(
      QuizSoundtrack(
        fileName: _presetName(preset.localizationKey, l10n),
        pattern: MusicPatternSoundtrack(
          source: preset.source,
          samples: resolvedSamples,
        ),
      ),
    );
  }

  void _selectSavedPattern(MusicSample item) {
    final l10n = AppLocalizations.of(context)!;
    final pattern = item.pattern;
    if (pattern == null) return;
    try {
      pattern.validatedPattern;
      Navigator.of(context)
          .pop(QuizSoundtrack(fileName: item.name, pattern: pattern));
    } on Object {
      _showMessage(l10n.patternInvalid);
    }
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return AlertDialog(
      title: Text(l10n.patternTemplatesTitle),
      content: SizedBox(
        width: 480,
        child: FutureBuilder<List<MusicSample>>(
          future: _itemsFuture,
          builder: (context, snapshot) {
            if (snapshot.connectionState != ConnectionState.done) {
              return const Center(child: CircularProgressIndicator());
            }
            if (snapshot.hasError) return Text(l10n.musicSamplesLoadError);
            final samples = snapshot.data ?? const <MusicSample>[];
            final savedPatterns = samples.where((item) => item.isPattern);
            return ListView(
              shrinkWrap: true,
              children: [
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Text(
                    l10n.builtInPatternTemplates,
                    style: Theme.of(context).textTheme.titleSmall,
                  ),
                ),
                for (final preset in MusicPatternTemplatePreset.presets)
                  ListTile(
                    leading: const Icon(Icons.auto_awesome),
                    title: Text(_presetName(preset.localizationKey, l10n)),
                    subtitle: Text(l10n.patternTemplateDescription),
                    onTap: () => _selectPreset(preset, samples),
                  ),
                const Divider(),
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: Text(
                    l10n.savedPatternsAsTemplates,
                    style: Theme.of(context).textTheme.titleSmall,
                  ),
                ),
                if (savedPatterns.isEmpty)
                  ListTile(
                    leading: const Icon(Icons.info_outline),
                    title: Text(l10n.noSavedPatternTemplates),
                  )
                else
                  for (final item in savedPatterns)
                    ListTile(
                      leading: const Icon(Icons.queue_music),
                      title: Text(item.name),
                      subtitle: Text(_patternDescription(item, l10n)),
                      onTap: () => _selectSavedPattern(item),
                    ),
              ],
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

  String _patternDescription(MusicSample item, AppLocalizations l10n) {
    try {
      final pattern = item.pattern!.validatedPattern;
      return l10n.savedPatternDescription(pattern.tempo, pattern.bars);
    } on Object {
      return l10n.patternInvalid;
    }
  }
}
