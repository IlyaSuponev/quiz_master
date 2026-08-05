import 'package:flutter/material.dart';
import 'package:quiz_master/data/database/isar_database.dart';
import 'package:quiz_master/data/repositories/isar_quiz_repository.dart';
import 'package:quiz_master/domain/models/quiz.dart';
import 'package:quiz_master/presentations/components/card_list.dart';
import 'package:quiz_master/presentations/components/cards/quiz_card.dart';
import 'package:quiz_master/presentations/components/title_bar.dart';

class QuizListScreen extends StatelessWidget {
  const QuizListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final repo = IsarQuizRepository(db: IsarDatabase.instance);

    return Scaffold(
      appBar: titleBar(
        context: context,
        actions: [
          IconButton(
            onPressed: () => debugPrint("Click adding new quiz"),
            tooltip: "Add quiz",
            icon: const Icon(Icons.add)
          ),
        ]
      ),
      body: ModelCardList<Quiz>(
        repo: repo,
        cardFabric: (quiz) {
          return QuizCard.demo(
            key: ValueKey(quiz.id),
            model: quiz,
            onTap: (selectedQuiz) {
              debugPrint("Choose to edit quiz: '${selectedQuiz.title}'");
            },
            onDelete: (selectedQuiz) {
              debugPrint("Delete quiz: '${selectedQuiz.title}'");
            },
          );
        },
      ),
    );
  }
}