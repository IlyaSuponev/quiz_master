import 'package:flutter/material.dart';
import 'package:quiz_master/data/database/isar_database.dart';
import 'package:quiz_master/data/repositories/isar_question_repository.dart';
import 'package:quiz_master/domain/models/question.dart';
import 'package:quiz_master/presentations/components/card_list.dart';
import 'package:quiz_master/presentations/components/cards/question_card.dart';
import 'package:quiz_master/presentations/components/title_bar.dart';

class QuestionListScreen extends StatelessWidget {
  const QuestionListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final repo = IsarQuestionRepository(db: IsarDatabase.instance);

    return Scaffold(
      appBar: titleBar(
        context: context,
        actions: [
          IconButton(
            onPressed: () => debugPrint("Click adding new question"),
            tooltip: "Add question",
            icon: const Icon(Icons.add)
          ),
        ]
      ),
      body: ModelCardList<Question>(
        repo: repo,
        cardFabric: (quiz) {
          return QuestionCard(
            key: ValueKey(quiz.id),
            model: quiz,
            onTap: (selectedQuiz) {
              debugPrint("Choose to edit question: '${selectedQuiz.text}'");
            },
            onDelete: (selectedQuiz) {
              debugPrint("Delete question: '${selectedQuiz.text}'");
            },
          );
        },
      ),
    );
  }
}