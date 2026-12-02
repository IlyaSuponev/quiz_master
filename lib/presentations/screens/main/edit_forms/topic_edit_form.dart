import 'package:flutter/material.dart';
import 'package:quiz_master/domain/models/question.dart';
import 'package:quiz_master/domain/models/topic.dart';
import 'package:quiz_master/l10n/generated/app_localizations.dart';
import 'package:quiz_master/domain/respositories/model_repository.dart';
import 'package:quiz_master/presentations/components/card_list.dart';
import 'package:quiz_master/presentations/components/cards/question_card.dart';
import 'package:quiz_master/presentations/components/model_edit_form.dart';
import 'package:quiz_master/presentations/screens/main/edit_forms/question_edit_form.dart';
import 'package:result_dart/functions.dart';
import 'package:result_dart/result_dart.dart';

class TopicEditForm extends ModelEditForm<Topic> {
  final ModelRepository<Question> questionRepo;

  const TopicEditForm.create({
    super.key,
    required super.repo,
    required this.questionRepo,
  }) : super.create();
  const TopicEditForm.edit({
    super.key,
    required super.repo,
    required super.model,
    required this.questionRepo,
  }) : super.edit();

  @override
  ModelEditFormState<Topic, TopicEditForm> createState() =>
      _TopicEditFormState();
}

class _TopicEditFormState extends ModelEditFormState<Topic, TopicEditForm> {
  late final TextEditingController _titleController;
  late final TextEditingController _descriptionController;
  late Question? easyQuestion;
  late Question? hardQuestion;

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController(text: widget.model?.title ?? "");
    _descriptionController = TextEditingController(
      text: widget.model?.description ?? "",
    );
    easyQuestion = widget.model?.easyQuestion;
    hardQuestion = widget.model?.hardQuestion;
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    easyQuestion = null;
    hardQuestion = null;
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
          decoration: InputDecoration(labelText: l10n.titleOfTopic),
          validator: (val) =>
              val == null || val.isEmpty ? l10n.enterTopicTitle : null,
          maxLines: null,
          minLines: 1,
          keyboardType: TextInputType.multiline,
        ),
        const SizedBox(height: 16),
        TextFormField(
          controller: _descriptionController,
          decoration: InputDecoration(labelText: l10n.descriptionOfTopic),
          maxLines: null,
          minLines: 4,
          keyboardType: TextInputType.multiline,
        ),
        const SizedBox(height: 24),
        const Divider(),
        const SizedBox(height: 12),
        _buildQuestionSection(
          label: l10n.easyQuestion,
          question: easyQuestion,
          isEasy: true,
        ),
        _buildQuestionSection(
          label: l10n.hardQuestion,
          question: hardQuestion,
          isEasy: false,
        ),
        const SizedBox(height: 24),
        ElevatedButton.icon(
          onPressed: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) =>
                    QuestionEditForm.create(repo: widget.questionRepo),
              ),
            );
          },
          style: ElevatedButton.styleFrom(
            backgroundColor: colorScheme.primary,
            foregroundColor: colorScheme.onPrimary,
          ),
          icon: const Icon(Icons.add_box),
          label: Text(l10n.addNewQuestion),
        ),
      ],
    );
  }

  @override
  ResultDart<Topic, String> buildModel() {
    final l10n = AppLocalizations.of(context)!;
    if (_titleController.text.trim().isEmpty) {
      return failureOf(l10n.topicTitleRequired);
    }
    final easy = easyQuestion;
    final hard = hardQuestion;
    if (easy == null) {
      return failureOf(l10n.missingEasyQuestion);
    }
    if (hard == null) {
      return failureOf(l10n.missingHardQuestion);
    }
    final model = widget.model;
    if (model != null) {
      return successOf(
        model.copy(
          title: _titleController.text,
          description: _descriptionController.text,
          easyQuestion: easy,
          hardQuestion: hard,
        ),
      );
    }
    return successOf(
      Topic(
        // id = 0 as default
        title: _titleController.text,
        description: _descriptionController.text,
        easyQuestion: easy,
        hardQuestion: hard,
      ),
    );
  }

  void _questionPickerDialog(bool isEasy) {
    showDialog<Question>(
      context: context,
      builder: (context) => Dialog(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 500, maxHeight: 600),
          child: Scaffold(
            appBar: AppBar(
              title: Text(AppLocalizations.of(context)!.chooseQuestion),
            ),
            body: ModelCardList<Question>(
              repo: widget.questionRepo,
              searchText: (question) => '${question.text} ${question.answer}',
              cardFabric: (question) => QuestionCard(
                model: question,
                onTap: (question) {
                  Navigator.pop(context, question);
                },
              ),
            ),
          ),
        ),
      ),
    ).then((selectedQuestion) {
      if (selectedQuestion != null) {
        setState(() {
          if (isEasy) {
            easyQuestion = selectedQuestion;
          } else {
            hardQuestion = selectedQuestion;
          }
        });
      }
    });
  }

  Widget _buildQuestionSection({
    required String label,
    required Question? question,
    required bool isEasy,
  }) {
    final colorScheme = Theme.of(context).colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: question == null
                ? colorScheme.surfaceContainerHighest
                : colorScheme.primaryContainer,
            border: Border.all(
              color: question == null
                  ? colorScheme.outline
                  : colorScheme.primary,
            ),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Row(
            children: [
              Icon(
                question == null ? Icons.error_outline : Icons.check_circle,
                color: question == null
                    ? colorScheme.error
                    : colorScheme.primary,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  question?.text ??
                      AppLocalizations.of(context)!.questionIsNotChosen,
                  style: TextStyle(
                    color: question == null
                        ? colorScheme.onSurfaceVariant
                        : colorScheme.onPrimaryContainer,
                    fontStyle: question == null
                        ? FontStyle.italic
                        : FontStyle.normal,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 8),
        SizedBox(
          width: double.infinity,
          child: OutlinedButton.icon(
            onPressed: () => _questionPickerDialog(isEasy),
            icon: const Icon(Icons.storage),
            label: Text(AppLocalizations.of(context)!.chooseQuestionButton),
          ),
        ),
        const SizedBox(height: 20),
      ],
    );
  }
}
