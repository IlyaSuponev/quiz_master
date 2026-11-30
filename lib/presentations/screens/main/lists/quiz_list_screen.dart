import 'package:flutter/material.dart';
import 'package:quiz_master/data/database/isar_database.dart';
import 'package:quiz_master/data/repositories/isar_question_repository.dart';
import 'package:quiz_master/data/repositories/isar_quiz_repository.dart';
import 'package:quiz_master/data/repositories/isar_topic_repository.dart';
import 'package:quiz_master/domain/models/quiz.dart';
import 'package:quiz_master/l10n/generated/app_localizations.dart';
import 'package:quiz_master/presentations/components/card_list.dart';
import 'package:quiz_master/presentations/components/cards/quiz_card.dart';
import 'package:quiz_master/presentations/components/delete_dialog.dart';
import 'package:quiz_master/presentations/components/title_bar.dart';
import 'package:quiz_master/presentations/screens/main/edit_forms/quiz_edit_form.dart';

class QuizListScreen extends StatelessWidget {
  const QuizListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final repo = IsarQuizRepository(db: IsarDatabase.instance);
    final l10n = AppLocalizations.of(context)!;
    final qRepo = IsarQuestionRepository(db: IsarDatabase.instance);
    final tRepo = IsarTopicRepository(db: IsarDatabase.instance);

    return Scaffold(
      appBar: titleBar(
        context: context,
        actions: [
          IconButton(
            onPressed: () {
              debugPrint("Click adding new quiz");
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => QuizEditForm.create(repo: repo, topicRepo: tRepo, questionRepo: qRepo)
                )
              );
            },
            tooltip: l10n.addQuiz,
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
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => QuizEditForm.edit(model: quiz, repo: repo, topicRepo: tRepo, questionRepo: qRepo)
                )
              );
            },
            onDelete: (selectedQuiz) {
              debugPrint("Delete quiz: '${selectedQuiz.title}'");
              showDeleteConfirmationDialog(context, repo, selectedQuiz, (q) => q.title);
            },
          );
        },
      ),
    );
  }
}