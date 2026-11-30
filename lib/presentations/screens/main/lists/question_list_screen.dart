import 'package:flutter/material.dart';
import 'package:quiz_master/data/database/isar_database.dart';
import 'package:quiz_master/data/repositories/isar_question_repository.dart';
import 'package:quiz_master/domain/models/question.dart';
import 'package:quiz_master/l10n/generated/app_localizations.dart';
import 'package:quiz_master/presentations/components/card_list.dart';
import 'package:quiz_master/presentations/components/cards/question_card.dart';
import 'package:quiz_master/presentations/components/delete_dialog.dart';
import 'package:quiz_master/presentations/components/title_bar.dart';
import 'package:quiz_master/presentations/screens/main/edit_forms/question_edit_form.dart';

class QuestionListScreen extends StatelessWidget {
  const QuestionListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final repo = IsarQuestionRepository(db: IsarDatabase.instance);
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      appBar: titleBar(
        context: context,
        actions: [
          IconButton(
            onPressed: () {
              debugPrint("Click adding new question");
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => QuestionEditForm.create(repo: repo))
              );
            },
            tooltip: l10n.addQuestion,
            icon: const Icon(Icons.add)
          ),
        ]
      ),
      body: ModelCardList<Question>(
        repo: repo,
        cardFabric: (question) {
          return QuestionCard(
            key: ValueKey(question.id),
            model: question,
            onTap: (question) {
              debugPrint("Choose to edit question: '${question.text}'");
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => QuestionEditForm.edit(repo: repo, model: question))
              );
            },
            onDelete: (question) {
              debugPrint("Delete question: '${question.text}'");
              showDeleteConfirmationDialog(context, repo, question, (q) => q.text);
            },
          );
        },
      ),
    );
  }
}