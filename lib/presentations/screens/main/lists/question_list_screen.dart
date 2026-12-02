import 'package:flutter/material.dart';
import 'package:quiz_master/data/database/isar_database.dart';
import 'package:quiz_master/data/repositories/isar_question_repository.dart';
import 'package:quiz_master/data/services/cascade_delete_service.dart';
import 'package:quiz_master/domain/models/question.dart';
import 'package:quiz_master/domain/services/duplicate_detector.dart';
import 'package:quiz_master/l10n/generated/app_localizations.dart';
import 'package:quiz_master/presentations/components/card_list.dart';
import 'package:quiz_master/presentations/components/cards/question_card.dart';
import 'package:quiz_master/presentations/components/delete_dialog.dart';
import 'package:quiz_master/presentations/components/title_bar.dart';
import 'package:quiz_master/presentations/screens/main/duplicate_comparison_screen.dart';
import 'package:quiz_master/presentations/screens/main/edit_forms/question_edit_form.dart';

class QuestionListScreen extends StatelessWidget {
  const QuestionListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final repo = IsarQuestionRepository(db: IsarDatabase.instance);
    final cascadeDeleteService = CascadeDeleteService(
      database: IsarDatabase.instance,
    );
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
                MaterialPageRoute(
                  builder: (context) => QuestionEditForm.create(repo: repo),
                ),
              );
            },
            tooltip: l10n.addQuestion,
            icon: const Icon(Icons.add),
          ),
        ],
      ),
      body: ModelCardList<Question>(
        repo: repo,
        searchText: (question) => '${question.text} ${question.answer}',
        filters: [
          ModelCardListFilter(
            label: l10n.allItems,
            matches: (question, _) => true,
          ),
          ModelCardListFilter(
            label: l10n.possibleCopiesFilter,
            matches: (question, all) => DuplicateDetector.questionsWithSameText(
              question,
              all,
            ).isNotEmpty,
          ),
          ModelCardListFilter(
            label: l10n.withMediaFilter,
            matches: (question, _) => question.media != null,
          ),
          ModelCardListFilter(
            label: l10n.withoutMediaFilter,
            matches: (question, _) => question.media == null,
          ),
        ],
        cardFabric: (question) => QuestionCard(
          key: ValueKey(question.id),
          model: question,
          onTap: (question) => _editQuestion(context, repo, question),
          onDelete: (question) => showDeleteConfirmationDialog(
            context,
            repo,
            question,
            (q) => q.text,
            cascadeDelete: cascadeDeleteService.cascadeDelete,
          ),
        ),
        cardFabricWithItems: (question, allQuestions) {
          final matches = DuplicateDetector.questionsWithSameText(
            question,
            allQuestions,
          );
          return QuestionCard(
            key: ValueKey(question.id),
            model: question,
            duplicateCount: matches.length,
            onCompareDuplicates: matches.isEmpty
                ? null
                : () => _compareQuestion(context, question, matches, repo),
            onTap: (question) => _editQuestion(context, repo, question),
            onDelete: (question) => showDeleteConfirmationDialog(
              context,
              repo,
              question,
              (q) => q.text,
              cascadeDelete: cascadeDeleteService.cascadeDelete,
            ),
          );
        },
      ),
    );
  }

  Future<Question?> _editQuestion(
    BuildContext context,
    IsarQuestionRepository repo,
    Question question,
  ) {
    return Navigator.push<Question>(
      context,
      MaterialPageRoute<Question>(
        builder: (context) =>
            QuestionEditForm.edit(repo: repo, model: question),
      ),
    );
  }

  Future<void> _compareQuestion(
    BuildContext context,
    Question question,
    List<Question> matches,
    IsarQuestionRepository repo,
  ) async {
    final l10n = AppLocalizations.of(context)!;
    final other = await selectDuplicatePeer<Question>(
      context: context,
      title: l10n.possibleCopyBadge(matches.length),
      candidates: matches,
      labelOf: (candidate) =>
          '${candidate.text}\n${l10n.answerOfQuestion}: ${candidate.answer}',
    );
    if (other == null || !context.mounted) return;
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => DuplicateComparisonScreen.questions(
          first: question,
          second: other,
          noAttachment: l10n.noAttachment,
          onEditFirst: (current) => _editQuestion(context, repo, current),
          onEditSecond: (current) => _editQuestion(context, repo, current),
          mergeIfDuplicate: (survivor, duplicate) async {
            final result = await repo.mergeIfIdenticalQuestions(
              survivor,
              duplicate,
            );
            return result.fold((merged) => merged ? survivor : null, (error) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(
                    AppLocalizations.of(context)!
                        .databaseError(error.toString()),
                  ),
                  backgroundColor: Theme.of(context).colorScheme.error,
                ),
              );
              return null;
            });
          },
        ),
      ),
    );
  }
}
