import 'package:flutter/material.dart';
import 'package:quiz_master/domain/models/question.dart';
import 'package:quiz_master/domain/models/topic.dart';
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
    required this.questionRepo
  }) : super.create();
  const TopicEditForm.edit({
    super.key, 
    required super.repo, 
    required super.model, 
    required this.questionRepo
  }) : super.edit();

  @override
  ModelEditFormState<Topic, TopicEditForm> createState() => _TopicEditFormState();
}

class _TopicEditFormState extends ModelEditFormState<Topic, TopicEditForm> {
  late final TextEditingController _titleController;
  late final TextEditingController _descriptionController;
  late Question? easyQuestion;
  late Question? hardQuestion;
  
  
  @override
  void initState() {
     super.initState();
    _titleController = TextEditingController(
      text: widget.model?.title ?? ""
    );
    _descriptionController = TextEditingController(
      text: widget.model?.description ?? ""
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
  Widget body(BuildContext context) => Column(
      children: [
        TextFormField(
          controller: _titleController,
          decoration: const InputDecoration(labelText: "Title of topic"),
          validator: (val) => val == null || val.isEmpty ? "Enter topic title, it's can't be empty" : null,
          maxLines: null,
          minLines: 1,
          keyboardType: TextInputType.multiline
        ),
        const SizedBox(height: 16),
        TextFormField(
          controller: _descriptionController,
          decoration: const InputDecoration(labelText: "Description of topic"),
          maxLines: null,
          minLines: 4,
          keyboardType: TextInputType.multiline,
        ),
        const SizedBox(height: 24),
        const Divider(),
        const SizedBox(height: 12),
        _buildQuestionSection(
          label: "Easy question",
          question: easyQuestion,
          isEasy: true
        ),
        _buildQuestionSection(
          label: "Hard question",
          question: hardQuestion,
          isEasy: false
        ),
        const SizedBox(height: 24),
        ElevatedButton.icon(
          onPressed: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => QuestionEditForm.create(repo: widget.questionRepo),
              ),
            );
          },
          style: ElevatedButton.styleFrom(backgroundColor: Colors.teal.shade700, foregroundColor: Colors.white),
          icon: const Icon(Icons.add_box),
          label: const Text("Create new question"),
        ),
      ],
    );

  @override
  ResultDart<Topic, String> buildModel() {
    if (_titleController.text.trim().isEmpty) {
      return failureOf("Title of topic can't be empty");
    }
    final easy = easyQuestion;
    final hard = hardQuestion;
    if (easy == null) {
      return failureOf("Can't save topic with no choosen easy question");
    }
    if (hard == null) {
      return failureOf("Can't save topic with no choosen hard question");
    }
    final model = widget.model;
    if (model != null) {
      return successOf(
        model.copy(
          title: _titleController.text,
          description: _descriptionController.text,
          easyQuestion: easy,
          hardQuestion: hard
        )
      );
    }
    return successOf(
      Topic( // id = 0 as default
        title: _titleController.text,
        description: _descriptionController.text,
        easyQuestion: easy,
        hardQuestion: hard
      )
    );
  }

  void _questionPickerDialog(bool isEasy) {
    showDialog<Question>(
      context: context,
      builder: (context) => Dialog(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 500, maxHeight: 600),
          child: Scaffold(
            appBar: AppBar(title: const Text("Choose question")),
            body: ModelCardList<Question>(
              repo: widget.questionRepo,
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

  Widget _buildQuestionSection({required String label, required Question? question, required bool isEasy}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: question == null ? Colors.grey.shade100 : Colors.teal.shade50,
            border: Border.all(color: question == null ? Colors.grey.shade300 : Colors.teal),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Row(
            children: [
              Icon(
                question == null ? Icons.error_outline : Icons.check_circle,
                color: question == null ? Colors.orange : Colors.teal,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  question?.text ?? "Question is not choosen",
                  style: TextStyle(
                    color: question == null ? Colors.black54 : Colors.teal.shade900,
                    fontStyle: question == null ? FontStyle.italic : FontStyle.normal,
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
            label: const Text("Choose question"),
          ),
        ),
        const SizedBox(height: 20),
      ],
    );
  }
}