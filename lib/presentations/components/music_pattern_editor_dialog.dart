import 'package:flutter/material.dart';
import 'package:quiz_master/data/repositories/isar_music_sample_repository.dart';
import 'package:quiz_master/domain/models/music_sample.dart';
import 'package:quiz_master/domain/models/quiz_soundtrack.dart';
import 'package:quiz_master/domain/music/music_pattern.dart';
import 'package:quiz_master/domain/music/music_pattern_soundtrack.dart';
import 'package:quiz_master/l10n/generated/app_localizations.dart';
import 'package:quiz_master/presentations/components/music_sample_picker_dialog.dart';

class MusicPatternEditorDialog extends StatefulWidget {
  const MusicPatternEditorDialog({
    super.key,
    required this.sampleCatalog,
    this.initialSoundtrack,
  });

  final MusicSampleCatalog sampleCatalog;
  final QuizSoundtrack? initialSoundtrack;

  @override
  State<MusicPatternEditorDialog> createState() =>
      _MusicPatternEditorDialogState();
}

class _MusicPatternEditorDialogState extends State<MusicPatternEditorDialog> {
  late final TextEditingController _nameController;
  late final TextEditingController _sourceController;
  final Map<String, MusicPatternSample> _samples = {};
  MusicPattern? _parsedPattern;
  String? _parseError;
  bool _initializedName = false;

  static const _template = '''tempo 120
bars 1
K = kick
---
K8 . . . . . . . . . . . . . . .''';
  @override
  void initState() {
    super.initState();
    final initial = widget.initialSoundtrack;
    _nameController = TextEditingController(text: initial?.fileName ?? '');
    _sourceController = TextEditingController(
      text: initial?.pattern?.source ?? _template,
    )..addListener(_parseSource);
    _samples.addAll(initial?.pattern?.samples ?? const {});
    _parseSource();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_initializedName) return;
    _initializedName = true;
    if (_nameController.text.isEmpty) {
      _nameController.text = AppLocalizations.of(context)!.customPattern;
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _sourceController.dispose();
    super.dispose();
  }

  void _parseSource() {
    try {
      final parsed = MusicPatternParser.parse(_sourceController.text);
      setState(() {
        _parsedPattern = parsed;
        _parseError = null;
      });
    } on MusicPatternFormatException catch (error) {
      setState(() {
        _parsedPattern = null;
        _parseError = error.toString();
      });
    }
  }

  Future<void> _pickSample(String name) async {
    final l10n = AppLocalizations.of(context)!;
    try {
      final selected = await showDialog<MusicSample>(
        context: context,
        builder: (context) => MusicSamplePickerDialog(
          catalog: widget.sampleCatalog,
          selectedFileId: _samples[name]?.fileId,
        ),
      );
      if (selected == null || !mounted) return;
      setState(() {
        _samples[name] = MusicPatternSample(
          fileName: selected.fileName,
          fileId: selected.fileId,
        );
      });
    } catch (error) {
      _showMessage(l10n.mediaSelectionError(error.toString()));
    }
  }

  void _save() {
    final l10n = AppLocalizations.of(context)!;
    final name = _nameController.text.trim();
    if (name.isEmpty) {
      _showMessage(l10n.patternNameRequired);
      return;
    }
    final pattern = _parsedPattern;
    if (pattern == null) {
      _showMessage(l10n.patternSyntaxError(_parseError ?? ''));
      return;
    }
    final requiredSamples = pattern.sampleAliases.values.toSet();
    final missing = requiredSamples.where(
      (sample) => !_samples.containsKey(sample),
    );
    if (missing.isNotEmpty) {
      _showMessage(l10n.patternSamplesMissing(missing.join(', ')));
      return;
    }
    Navigator.of(context).pop(
      QuizSoundtrack(
        fileName: name,
        pattern: MusicPatternSoundtrack(
          source: _sourceController.text,
          samples: {
            for (final sampleName in requiredSamples)
              sampleName: _samples[sampleName]!,
          },
        ),
      ),
    );
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final sampleNames = _parsedPattern?.sampleAliases.values.toSet().toList()
      ?..sort();
    return AlertDialog(
      title: Text(l10n.musicPatternEditorTitle),
      content: SizedBox(
        width: 620,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextField(
                controller: _nameController,
                decoration: InputDecoration(labelText: l10n.patternName),
                textCapitalization: TextCapitalization.sentences,
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _sourceController,
                minLines: 10,
                maxLines: 18,
                keyboardType: TextInputType.multiline,
                style: const TextStyle(fontFamily: 'monospace'),
                decoration: InputDecoration(
                  labelText: l10n.patternNotation,
                  alignLabelWithHint: true,
                  helperText: l10n.patternNotationHelp,
                  helperMaxLines: 3,
                  errorText: _parseError == null ? null : l10n.patternInvalid,
                ),
              ),
              if (_parseError != null) ...[
                const SizedBox(height: 8),
                Text(
                  _parseError!,
                  style: TextStyle(
                    color: theme.colorScheme.error,
                    fontSize: 12,
                  ),
                ),
              ],
              const SizedBox(height: 12),
              Text(l10n.patternSamples, style: theme.textTheme.titleSmall),
              if (sampleNames == null || sampleNames.isEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: Text(l10n.patternSamplesAppearAfterValidNotation),
                )
              else
                ...sampleNames.map((sampleName) {
                  final sample = _samples[sampleName];
                  return ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const Icon(Icons.graphic_eq),
                    title: Text(sampleName),
                    subtitle: Text(
                      sample?.fileName ?? l10n.patternSampleNotSelected,
                    ),
                    trailing: OutlinedButton.icon(
                      onPressed: () => _pickSample(sampleName),
                      icon: const Icon(Icons.audio_file_outlined),
                      label: Text(l10n.choosePatternSample),
                    ),
                  );
                }),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.cancel),
        ),
        FilledButton(onPressed: _save, child: Text(l10n.savePattern)),
      ],
    );
  }
}
