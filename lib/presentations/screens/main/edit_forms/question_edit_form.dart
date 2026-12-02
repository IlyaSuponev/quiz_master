import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:quiz_master/domain/models/question.dart';
import 'package:quiz_master/l10n/generated/app_localizations.dart';
import 'package:quiz_master/presentations/components/model_edit_form.dart';
import 'package:quiz_master/presentations/components/question_media_view.dart';
import 'package:result_dart/functions.dart';
import 'package:result_dart/result_dart.dart';

class QuestionEditForm extends ModelEditForm<Question> {
  const QuestionEditForm.create({super.key, required super.repo})
    : super.create();
  const QuestionEditForm.edit({
    super.key,
    required super.repo,
    required super.model,
  }) : super.edit();

  @override
  ModelEditFormState<Question, QuestionEditForm> createState() =>
      _QuestionEditFormState();
}

class _QuestionEditFormState
    extends ModelEditFormState<Question, QuestionEditForm> {
  late final TextEditingController _textController;
  late final TextEditingController _answerController;
  QuestionMedia? _media;

  static const _maxImageSizeBytes = 10 * 1024 * 1024;
  static const _maxImageSizeMb = 10;

  @override
  void initState() {
    super.initState();
    _textController = TextEditingController(text: widget.model?.text ?? "");
    _answerController = TextEditingController(text: widget.model?.answer ?? "");
    _media = widget.model?.media;
  }

  @override
  void dispose() {
    _textController.dispose();
    _answerController.dispose();
    super.dispose();
  }

  @override
  Widget body(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Column(
      children: [
        TextFormField(
          controller: _textController,
          decoration: InputDecoration(labelText: l10n.titleOfQuestion),
          validator: (val) =>
              val == null || val.isEmpty ? l10n.enterQuestionText : null,
          maxLines: null,
          minLines: 3,
          keyboardType: TextInputType.multiline,
        ),
        const SizedBox(height: 16),
        TextFormField(
          controller: _answerController,
          decoration: InputDecoration(labelText: l10n.answerOfQuestion),
          validator: (val) =>
              val == null || val.isEmpty ? l10n.enterQuestionAnswer : null,
          maxLines: null,
          minLines: 1,
          keyboardType: TextInputType.multiline,
        ),
        const SizedBox(height: 24),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            OutlinedButton.icon(
              onPressed: (isSaving || _media != null) ? null : _pickImage,
              icon: const Icon(Icons.image_outlined),
              label: Text(l10n.attachImage),
            ),
            OutlinedButton.icon(
              onPressed: (isSaving || _media != null) ? null : _pickVideo,
              icon: const Icon(Icons.video_file_outlined),
              label: Text(l10n.attachVideo),
            ),
            OutlinedButton.icon(
              onPressed: (isSaving || _media != null) ? null : _pickAudio,
              icon: const Icon(Icons.audio_file_outlined),
              label: Text(l10n.attachAudio),
            ),
          ],
        ),
        if (_media == null)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Text(
              l10n.noAttachment,
              style: TextStyle(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
          )
        else ...[
          const SizedBox(height: 8),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: Icon(switch (_media!.type) {
                  QuestionMediaType.image => Icons.image_outlined,
                  QuestionMediaType.video => Icons.video_file_outlined,
                  QuestionMediaType.audio => Icons.audio_file_outlined,
                }),
                title: Text(
                  l10n.attachedFile(_media!.fileName),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              QuestionMediaView(media: _media!, maxHeight: 220),
            ],
          ),
          Align(
            alignment: Alignment.centerLeft,
            child: TextButton.icon(
              onPressed: isSaving ? null : _removeMedia,
              icon: const Icon(Icons.delete_outline),
              label: Text(l10n.removeAttachment),
            ),
          ),
        ],
      ],
    );
  }

  Future<void> _pickImage() async {
    final l10n = AppLocalizations.of(context)!;
    try {
      final file = await FilePicker.pickFile(
        type: FileType.custom,
        allowedExtensions: const ['bmp', 'gif', 'jpeg', 'jpg', 'png', 'webp'],
      );
      if (file == null) return;
      final fileSize = await file.length();
      if (fileSize != null && fileSize > _maxImageSizeBytes) {
        _showMediaError(l10n.imageTooLarge(_maxImageSizeMb));
        return;
      }
      final bytes = await file.readAsBytes();
      if (bytes.length > _maxImageSizeBytes) {
        _showMediaError(l10n.imageTooLarge(_maxImageSizeMb));
        return;
      }
      if (!mounted) return;
      setState(() {
        _media = QuestionMedia.image(fileName: file.name, bytes: bytes);
      });
    } catch (error) {
      _showMediaError(l10n.mediaSelectionError(error.toString()));
    }
  }

  Future<void> _pickVideo() async {
    final l10n = AppLocalizations.of(context)!;
    try {
      final file = await FilePicker.pickFile(
        type: FileType.custom,
        allowedExtensions: const ['avi', 'm4v', 'mkv', 'mov', 'mp4', 'webm'],
      );
      if (file == null) return;
      final sourcePath = file.path;
      if (sourcePath == null) {
        _showMediaError(l10n.mediaUnavailable);
        return;
      }
      if (!mounted) return;
      setState(() {
        _media = QuestionMedia.videoSource(
          fileName: file.name,
          sourcePath: sourcePath,
        );
      });
    } catch (error) {
      _showMediaError(l10n.mediaSelectionError(error.toString()));
    }
  }

  Future<void> _pickAudio() async {
    final l10n = AppLocalizations.of(context)!;
    try {
      final file = await FilePicker.pickFile(
        type: FileType.custom,
        allowedExtensions: const [
          'aac',
          'flac',
          'm4a',
          'mp3',
          'oga',
          'ogg',
          'opus',
          'wav',
        ],
      );
      if (file == null) return;
      final sourcePath = file.path;
      if (sourcePath == null) {
        _showMediaError(l10n.mediaUnavailable);
        return;
      }
      if (!mounted) return;
      setState(() {
        _media = QuestionMedia.audioSource(
          fileName: file.name,
          sourcePath: sourcePath,
        );
      });
    } catch (error) {
      _showMediaError(l10n.mediaSelectionError(error.toString()));
    }
  }

  void _removeMedia() => setState(() => _media = null);

  void _showMediaError(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Theme.of(context).colorScheme.error,
      ),
    );
  }

  @override
  ResultDart<Question, String> buildModel() {
    final l10n = AppLocalizations.of(context)!;
    if (_textController.text.trim().isEmpty) {
      return failureOf(l10n.questionTextRequired);
    }
    if (_answerController.text.trim().isEmpty) {
      return failureOf(l10n.questionAnswerRequired);
    }
    final model = widget.model;
    if (model != null) {
      return successOf(
        model.copy(
          text: _textController.text,
          answer: _answerController.text,
          mediaGenerator: () => _media,
        ),
      );
    }
    return successOf(
      Question(
        // id = 0 as default
        text: _textController.text,
        answer: _answerController.text,
        media: _media,
      ),
    );
  }
}
