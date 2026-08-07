import 'package:flutter/material.dart';
import 'package:quiz_master/domain/models/question.dart';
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
  Widget body(BuildContext context) => Column(
      children: [
        TextFormField(
          controller: _textController,
          decoration: const InputDecoration(labelText: "Text of question"),
          validator: (val) => val == null || val.isEmpty ? "Enter question text, it's can't be empty" : null,
          maxLines: null,
          minLines: 3,
          keyboardType: TextInputType.multiline
        ),
        const SizedBox(height: 16),
        TextFormField(
          controller: _answerController,
          decoration: const InputDecoration(labelText: "Answer of question"),
          validator: (val) => val == null || val.isEmpty ? "Enter question answer, it's can't be empty" : null,
          maxLines: null,
          minLines: 1,
          keyboardType: TextInputType.multiline,
        ),
      ],
    );

  @override
  ResultDart<Question, String> buildModel() {
    if (_textController.text.trim().isEmpty) {
      return failureOf("Text of question can't be empty");
    }
    if (_answerController.text.trim().isEmpty) {
      return failureOf("Answer of question can't be empty");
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