import 'dart:async';

import 'package:flutter/material.dart';
import 'package:quiz_master/data/repositories/isar_music_sample_repository.dart';
import 'package:quiz_master/data/storage/video_file_storage.dart';
import 'package:quiz_master/domain/models/music_sample.dart';
import 'package:quiz_master/domain/models/quiz_soundtrack.dart';
import 'package:quiz_master/domain/music/music_pattern.dart';
import 'package:quiz_master/domain/music/music_pattern_soundtrack.dart';
import 'package:quiz_master/l10n/generated/app_localizations.dart';
import 'package:quiz_master/presentations/components/dialogs/music_pattern_template_picker_dialog.dart';
import 'package:quiz_master/presentations/components/music_sample_picker_dialog.dart';
import 'package:quiz_master/presentations/services/music_pattern_playback_service.dart';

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
  final MusicPatternPlaybackService _previewService =
      MusicPatternPlaybackService();
  MusicPattern? _parsedPattern;
  String? _parseError;
  Timer? _previewStopTimer;
  bool _initializedName = false;
  bool _previewPlaying = false;
  bool _busy = false;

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
    _previewStopTimer?.cancel();
    _nameController.dispose();
    _sourceController.dispose();
    unawaited(_previewService.dispose());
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
          fileId: selected.fileId!,
        );
      });
    } catch (error) {
      _showMessage(l10n.mediaSelectionError(error.toString()));
    }
  }

  MusicPatternSoundtrack? _buildPattern() {
    final l10n = AppLocalizations.of(context)!;
    final name = _nameController.text.trim();
    if (name.isEmpty) {
      _showMessage(l10n.patternNameRequired);
      return null;
    }
    final parsed = _parsedPattern;
    if (parsed == null) {
      _showMessage(l10n.patternSyntaxError(_parseError ?? ''));
      return null;
    }
    final requiredSamples = parsed.sampleAliases.values.toSet();
    final missing = requiredSamples.where((sampleName) {
      final sample = _samples[sampleName];
      return sample == null ||
          (sample.fileId == null && sample.sourcePath == null);
    });
    if (missing.isNotEmpty) {
      _showMessage(l10n.patternSamplesMissing(missing.join(', ')));
      return null;
    }
    return MusicPatternSoundtrack(
      source: _sourceController.text,
      samples: {
        for (final sampleName in requiredSamples)
          sampleName: _samples[sampleName]!,
      },
    );
  }

  Future<void> _chooseTemplate() async {
    final l10n = AppLocalizations.of(context)!;
    try {
      final template = await showDialog<QuizSoundtrack>(
        context: context,
        builder: (context) =>
            MusicPatternTemplatePickerDialog(catalog: widget.sampleCatalog),
      );
      final pattern = template?.pattern;
      if (template == null || pattern == null || !mounted) return;

      await _stopPreview();
      final existingNames = (await widget.sampleCatalog.readAll())
          .map((sample) => sample.name.toLowerCase())
          .toSet();
      var copyName = l10n.patternCopyOf(template.fileName);
      var suffix = 2;
      while (existingNames.contains(copyName.toLowerCase())) {
        copyName = l10n.patternCopyOf('${template.fileName} $suffix');
        suffix++;
      }
      if (!mounted) return;
      _nameController.text = copyName;
      _sourceController.text = pattern.source;
      setState(() {
        _samples
          ..clear()
          ..addAll(pattern.samples);
      });
    } catch (error) {
      _showMessage(l10n.mediaSelectionError(error.toString()));
    }
  }

  Future<void> _save() async {
    final l10n = AppLocalizations.of(context)!;
    final pattern = _buildPattern();
    if (pattern == null) return;
    setState(() => _busy = true);
    try {
      await widget.sampleCatalog.savePattern(
        name: _nameController.text.trim(),
        pattern: pattern,
      );
      if (!mounted) return;
      await _stopPreview();
      if (!mounted) return;
      Navigator.of(context).pop(
        QuizSoundtrack(fileName: _nameController.text.trim(), pattern: pattern),
      );
    } catch (error) {
      _showMessage(l10n.mediaSelectionError(error.toString()));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _togglePatternPreview() async {
    if (_previewPlaying) {
      await _stopPreview();
      return;
    }
    final pattern = _buildPattern();
    if (pattern == null) return;
    await _startPreview(
      pattern,
      playbackLimit: null,
      fadeOutDuration: Duration.zero,
    );
  }

  Future<void> _previewSample(String sampleName) async {
    final sample = _samples[sampleName];
    if (sample == null) return;
    final source = [
      'tempo 30',
      'bars 8',
      'P = preview',
      '---',
      ['P9', ...List<String>.filled(127, '.')].join(' '),
    ].join('\n');
    final pattern = MusicPatternSoundtrack(
      source: source,
      samples: {'preview': sample},
    );
    await _startPreview(
      pattern,
      playbackLimit: const Duration(seconds: 8),
      fadeOutDuration: Duration.zero,
    );
    _previewStopTimer?.cancel();
    _previewStopTimer = Timer(const Duration(seconds: 8), () {
      if (mounted) setState(() => _previewPlaying = false);
    });
  }

  Future<void> _startPreview(
    MusicPatternSoundtrack pattern, {
    required Duration? playbackLimit,
    required Duration fadeOutDuration,
  }) async {
    final l10n = AppLocalizations.of(context)!;
    _previewStopTimer?.cancel();
    try {
      await _previewService.play(
        patternSoundtrack: pattern,
        resolveSample: (sample) async {
          final path = sample.sourcePath;
          return path ??
              await VideoFileStorage.instance.resolveAudio(sample.fileId!);
        },
        playbackLimit: playbackLimit,
        fadeOutDuration: fadeOutDuration,
      );
      if (mounted) setState(() => _previewPlaying = true);
    } catch (error) {
      if (mounted) setState(() => _previewPlaying = false);
      _showMessage(l10n.mediaPlaybackError(error.toString()));
    }
  }

  Future<void> _stopPreview() async {
    _previewStopTimer?.cancel();
    _previewStopTimer = null;
    await _previewService.stop();
    if (mounted) setState(() => _previewPlaying = false);
  }

  void _showMessage(String message) {
    if (!mounted) return;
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
              Align(
                alignment: Alignment.centerLeft,
                child: OutlinedButton.icon(
                  onPressed: _busy ? null : _chooseTemplate,
                  icon: const Icon(Icons.auto_awesome),
                  label: Text(l10n.choosePatternTemplate),
                ),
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
                    leading: IconButton(
                      tooltip: l10n.playAudio,
                      onPressed: sample == null
                          ? null
                          : () => _previewSample(sampleName),
                      icon: const Icon(Icons.play_circle_outline),
                    ),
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
        OutlinedButton.icon(
          onPressed: _busy ? null : _togglePatternPreview,
          icon: Icon(
            _previewPlaying ? Icons.stop_circle_outlined : Icons.play_arrow,
          ),
          label: Text(_previewPlaying ? l10n.stopPreview : l10n.previewPattern),
        ),
        TextButton(
          onPressed: _busy ? null : () => Navigator.of(context).pop(),
          child: Text(l10n.cancel),
        ),
        FilledButton(
          onPressed: _busy ? null : _save,
          child: Text(l10n.savePatternAndAddToLibrary),
        ),
      ],
    );
  }
}
