import 'package:flutter/material.dart';
import 'package:quiz_master/domain/models/question.dart';
import 'package:quiz_master/l10n/generated/app_localizations.dart';
import 'package:quiz_master/presentations/components/model_edit_form.dart';
import 'package:result_dart/functions.dart';
import 'package:result_dart/result_dart.dart';

class QuestionEditForm extends ModelEditForm<Question> {
  const QuestionEditForm.create({super.key, required super.repo}) : super.create();
  const QuestionEditForm.edit({super.key, required super.repo, required super.model}) : super.edit();

  @override
  ModelEditFormState<Question, QuestionEditForm> createState() => _QuestionEditFormState();
}

class _QuestionEditFormState extends ModelEditFormState<Question, QuestionEditForm> {
  late final TextEditingController _textController;
  late final TextEditingController _answerController;
  
  @override
  void initState() {
    super.initState();
    _textController = TextEditingController(
      text: widget.model?.text ?? ""
    );
    _answerController = TextEditingController(
      text: widget.model?.answer ?? ""
    );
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
          validator: (val) => val == null || val.isEmpty ? l10n.enterQuestionText : null,
          maxLines: null,
          minLines: 3,
          keyboardType: TextInputType.multiline
        ),
        const SizedBox(height: 16),
        TextFormField(
          controller: _answerController,
          decoration: InputDecoration(labelText: l10n.answerOfQuestion),
          validator: (val) => val == null || val.isEmpty ? l10n.enterQuestionAnswer : null,
          maxLines: null,
          minLines: 1,
          keyboardType: TextInputType.multiline,
        ),
      ],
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
          answer: _answerController.text
        )
      );
    }
    return successOf(
      Question( // id = 0 as default
        text: _textController.text, 
        answer: _answerController.text
      )
    );
  }
}