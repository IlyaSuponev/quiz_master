import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:quiz_master/data/database/isar_database.dart';
import 'package:quiz_master/data/repositories/isar_music_sample_repository.dart';
import 'package:quiz_master/domain/models/question.dart';
import 'package:quiz_master/domain/models/quiz.dart';
import 'package:quiz_master/domain/models/quiz_soundtrack.dart';
import 'package:quiz_master/domain/models/topic.dart';
import 'package:quiz_master/l10n/generated/app_localizations.dart';
import 'package:quiz_master/domain/respositories/model_repository.dart';
import 'package:quiz_master/presentations/components/card_list.dart';
import 'package:quiz_master/presentations/components/cards/topic_card.dart';
import 'package:quiz_master/presentations/components/model_edit_form.dart';
import 'package:quiz_master/presentations/components/music_pattern_editor_dialog.dart';
import 'package:quiz_master/presentations/screens/main/edit_forms/topic_edit_form.dart';
import 'package:result_dart/functions.dart';
import 'package:result_dart/result_dart.dart';

enum _QuizSoundtrackSlot { start, question, winner, draw }

class QuizEditForm extends ModelEditForm<Quiz> {
  final ModelRepository<Question> questionRepo;
  final ModelRepository<Topic> topicRepo;

  const QuizEditForm.create({
    super.key,
    required super.repo,
    required this.topicRepo,
    required this.questionRepo,
  }) : super.create();
  const QuizEditForm.edit({
    super.key,
    required super.repo,
    required super.model,
    required this.topicRepo,
    required this.questionRepo,
  }) : super.edit();

  @override
  ModelEditFormState<Quiz, QuizEditForm> createState() => _QuizEditFormState();
}

class _QuizEditFormState extends ModelEditFormState<Quiz, QuizEditForm> {
  late final TextEditingController _titleController;
  late final TextEditingController _descriptionController;
  late Set<Topic> _topics;
  QuizSoundtrack? _startSoundtrack;
  QuizSoundtrack? _questionSoundtrack;
  QuizSoundtrack? _winnerSoundtrack;
  QuizSoundtrack? _drawSoundtrack;

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController(text: widget.model?.title ?? "");
    _descriptionController = TextEditingController(
      text: widget.model?.description ?? "",
    );
    _topics = widget.model?.topics ?? {};
    _startSoundtrack = widget.model?.startSoundtrack;
    _questionSoundtrack = widget.model?.questionSoundtrack;
    _winnerSoundtrack = widget.model?.winnerSoundtrack;
    _drawSoundtrack = widget.model?.drawSoundtrack;
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _topics = {};
    super.dispose();
  }

  @override
  Widget body(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colorScheme = Theme.of(context).colorScheme;
    return Column(
      children: [
        TextFormField(
          controller: _titleController,
          decoration: InputDecoration(labelText: l10n.titleOfQuiz),
          validator: (val) =>
              val == null || val.isEmpty ? l10n.enterQuizTitle : null,
          maxLines: null,
          minLines: 1,
          keyboardType: TextInputType.multiline,
        ),
        const SizedBox(height: 16),
        TextFormField(
          controller: _descriptionController,
          decoration: InputDecoration(labelText: l10n.descriptionOfQuiz),
          maxLines: null,
          minLines: 4,
          keyboardType: TextInputType.multiline,
        ),
        const SizedBox(height: 20),
        _buildSoundtrackControl(
          context,
          label: l10n.startSound,
          soundtrack: _startSoundtrack,
          onPick: () => _pickSoundtrack(_QuizSoundtrackSlot.start),
          onPickPattern: () => _editPattern(_QuizSoundtrackSlot.start),
          onRemove: () => setState(() => _startSoundtrack = null),
        ),
        const SizedBox(height: 8),
        _buildSoundtrackControl(
          context,
          label: l10n.questionSound,
          soundtrack: _questionSoundtrack,
          onPick: () => _pickSoundtrack(_QuizSoundtrackSlot.question),
          onPickPattern: () => _editPattern(_QuizSoundtrackSlot.question),
          onRemove: () => setState(() => _questionSoundtrack = null),
        ),
        const SizedBox(height: 8),
        _buildSoundtrackControl(
          context,
          label: l10n.winnerSound,
          soundtrack: _winnerSoundtrack,
          onPick: () => _pickSoundtrack(_QuizSoundtrackSlot.winner),
          onPickPattern: () => _editPattern(_QuizSoundtrackSlot.winner),
          onRemove: () => setState(() => _winnerSoundtrack = null),
        ),
        const SizedBox(height: 8),
        _buildSoundtrackControl(
          context,
          label: l10n.drawSound,
          soundtrack: _drawSoundtrack,
          onPick: () => _pickSoundtrack(_QuizSoundtrackSlot.draw),
          onPickPattern: () => _editPattern(_QuizSoundtrackSlot.draw),
          onRemove: () => setState(() => _drawSoundtrack = null),
        ),
        const SizedBox(height: 24),
        const Divider(),
        const SizedBox(height: 12),

        Text(
          l10n.attachedTopics,
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        if (_topics.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 8.0),
            child: Text(
              l10n.noTopicsAttached,
              style: TextStyle(
                color: colorScheme.onSurfaceVariant,
                fontStyle: FontStyle.italic,
              ),
            ),
          )
        else
          Wrap(
            spacing: 8.0,
            runSpacing: 4.0,
            children: _topics.map((topic) {
              return Chip(
                label: Text(topic.title),
                avatar: Icon(
                  Icons.folder,
                  size: 16,
                  color: colorScheme.primary,
                ),
                backgroundColor: colorScheme.primaryContainer,
                deleteIcon: Icon(
                  Icons.cancel,
                  size: 16,
                  color: colorScheme.error,
                ),
                onDeleted: () {
                  // Удаление топика из текущего набора викторины
                  setState(() {
                    _topics.remove(topic);
                  });
                },
              );
            }).toList(),
          ),
        const SizedBox(height: 24),
        Row(
          children: [
            // ЗАПРОС 2: Кнопка выбора топика из пула через диалог
            Expanded(
              child: OutlinedButton.icon(
                onPressed: _topicPickerDialog, // Вызов вашего метода
                icon: const Icon(Icons.storage),
                label: Text(l10n.chooseFromPool),
              ),
            ),
            const SizedBox(width: 12),
            // Кнопка быстрого создания новой темы
            Expanded(
              child: ElevatedButton.icon(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => TopicEditForm.create(
                        repo: widget.topicRepo,
                        questionRepo: widget.questionRepo,
                      ),
                    ),
                  );
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: colorScheme.primary,
                  foregroundColor: colorScheme.onPrimary,
                ),
                icon: const Icon(Icons.add_box),
                // ИСПРАВЛЕНО: Текст изменен на Create new topic
                label: Text(l10n.addNewTopic),
              ),
            ),
          ],
        ),
      ],
    );
  }

  @override
  ResultDart<Quiz, String> buildModel() {
    final l10n = AppLocalizations.of(context)!;
    if (_titleController.text.trim().isEmpty) {
      return failureOf(l10n.quizTitleRequired);
    }
    final model = widget.model;
    if (model != null) {
      return successOf(
        model.copy(
          title: _titleController.text,
          description: _descriptionController.text,
          topics: _topics,
          startSoundtrack: _startSoundtrack,
          questionSoundtrack: _questionSoundtrack,
          clearStartSoundtrack: _startSoundtrack == null,
          clearQuestionSoundtrack: _questionSoundtrack == null,
          winnerSoundtrack: _winnerSoundtrack,
          drawSoundtrack: _drawSoundtrack,
          clearWinnerSoundtrack: _winnerSoundtrack == null,
          clearDrawSoundtrack: _drawSoundtrack == null,
        ),
      );
    }
    return successOf(
      Quiz(
        // id = 0 as default
        title: _titleController.text,
        description: _descriptionController.text,
        topics: _topics,
        startSoundtrack: _startSoundtrack,
        questionSoundtrack: _questionSoundtrack,
        winnerSoundtrack: _winnerSoundtrack,
        drawSoundtrack: _drawSoundtrack,
      ),
    );
  }

  Widget _buildSoundtrackControl(
    BuildContext context, {
    required String label,
    required QuizSoundtrack? soundtrack,
    required VoidCallback onPick,
    required VoidCallback onPickPattern,
    required VoidCallback onRemove,
  }) {
    final l10n = AppLocalizations.of(context)!;
    return Row(
      children: [
        Expanded(
          child: OutlinedButton.icon(
            onPressed: onPick,
            icon: const Icon(Icons.audio_file_outlined),
            label: Text(
              soundtrack == null
                  ? label
                  : l10n.attachedFile(soundtrack.fileName),
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ),
        IconButton(
          tooltip: l10n.createMusicPattern,
          onPressed: onPickPattern,
          icon: const Icon(Icons.queue_music),
        ),
        if (soundtrack != null)
          IconButton(
            tooltip: l10n.removeAttachment,
            onPressed: onRemove,
            icon: const Icon(Icons.delete_outline),
          ),
      ],
    );
  }

  Future<void> _editPattern(_QuizSoundtrackSlot slot) async {
    final current = switch (slot) {
      _QuizSoundtrackSlot.start => _startSoundtrack,
      _QuizSoundtrackSlot.question => _questionSoundtrack,
      _QuizSoundtrackSlot.winner => _winnerSoundtrack,
      _QuizSoundtrackSlot.draw => _drawSoundtrack,
    };
    final soundtrack = await showDialog<QuizSoundtrack>(
      context: context,
      builder: (context) => MusicPatternEditorDialog(
        sampleCatalog: IsarMusicSampleRepository(db: IsarDatabase.instance),
        initialSoundtrack: current?.pattern == null ? null : current,
      ),
    );
    if (soundtrack == null || !mounted) return;
    setState(() {
      switch (slot) {
        case _QuizSoundtrackSlot.start:
          _startSoundtrack = soundtrack;
        case _QuizSoundtrackSlot.question:
          _questionSoundtrack = soundtrack;
        case _QuizSoundtrackSlot.winner:
          _winnerSoundtrack = soundtrack;
        case _QuizSoundtrackSlot.draw:
          _drawSoundtrack = soundtrack;
      }
    });
  }

  Future<void> _pickSoundtrack(_QuizSoundtrackSlot slot) async {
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
        _showSelectionError(l10n.mediaUnavailable);
        return;
      }
      if (!mounted) return;
      setState(() {
        final soundtrack = QuizSoundtrack(
          fileName: file.name,
          sourcePath: sourcePath,
        );
        switch (slot) {
          case _QuizSoundtrackSlot.start:
            _startSoundtrack = soundtrack;
          case _QuizSoundtrackSlot.question:
            _questionSoundtrack = soundtrack;
          case _QuizSoundtrackSlot.winner:
            _winnerSoundtrack = soundtrack;
          case _QuizSoundtrackSlot.draw:
            _drawSoundtrack = soundtrack;
        }
      });
    } catch (error) {
      _showSelectionError(l10n.mediaSelectionError(error.toString()));
    }
  }

  void _showSelectionError(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  void _topicPickerDialog() {
    showDialog<Topic>(
      context: context,
      builder: (context) => Dialog(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 500, maxHeight: 600),
          child: Scaffold(
            appBar: AppBar(
              title: Text(AppLocalizations.of(context)!.chooseTopic),
            ),
            body: ModelCardList<Topic>(
              repo: widget.topicRepo,
              searchText: (topic) => [
                topic.title,
                topic.description,
                topic.easyQuestion.text,
                topic.easyQuestion.answer,
                topic.hardQuestion.text,
                topic.hardQuestion.answer,
              ].join(' '),
              cardFabric: (topic) => TopicCard.info(
                model: topic,
                onTap: (topic) {
                  Navigator.pop(context, topic);
                },
              ),
            ),
          ),
        ),
      ),
    ).then((selectedTopic) {
      if (selectedTopic != null) {
        setState(() {
          _topics.add(selectedTopic);
        });
      }
    });
  }
}
