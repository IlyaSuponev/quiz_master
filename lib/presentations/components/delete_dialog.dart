import 'package:flutter/material.dart';
import 'package:quiz_master/domain/models/model.dart';
import 'package:quiz_master/domain/models/question.dart';
import 'package:quiz_master/domain/models/quiz.dart';
import 'package:quiz_master/domain/models/topic.dart';
import 'package:quiz_master/l10n/generated/app_localizations.dart';
import 'package:quiz_master/domain/respositories/model_repository.dart';
import 'package:result_dart/result_dart.dart';

enum _DeleteChoice { regular, cascade }

void showDeleteConfirmationDialog<M extends Model>(
  BuildContext context,
  ModelRepository<M> repo,
  M model,
  String Function(M) toName, {
  Future<Result<bool>> Function(M model)? cascadeDelete,
}) {
  final l10n = AppLocalizations.of(context)!;
  final colorScheme = Theme.of(context).colorScheme;
  final itemType = switch (model) {
    Quiz() => l10n.quizItem,
    Topic() => l10n.topicItem,
    Question() => l10n.questionItem,
    _ => model.runtimeType.toString().toLowerCase(),
  };
  final itemName = toName(model);

  showDialog<_DeleteChoice>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      title: Text(l10n.deleting),
      content: Text(l10n.deleteConfirmation(itemType, itemName)),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(dialogContext),
          child: Text(l10n.cancel),
        ),
        ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: colorScheme.error,
            foregroundColor: colorScheme.onError,
          ),
          onPressed: () => Navigator.pop(dialogContext, _DeleteChoice.regular),
          child: Text(l10n.delete),
        ),
        if (cascadeDelete != null)
          OutlinedButton(
            style: OutlinedButton.styleFrom(
              foregroundColor: colorScheme.error,
              side: BorderSide(color: colorScheme.error),
            ),
            onPressed: () =>
                Navigator.pop(dialogContext, _DeleteChoice.cascade),
            child: Text(l10n.cascadeDelete),
          ),
      ],
    ),
  ).then((choice) async {
    if (choice == null || !context.mounted) return;

    if (choice == _DeleteChoice.cascade) {
      final confirmed = await showDialog<bool>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          icon: Icon(Icons.warning_amber, color: colorScheme.error),
          title: Text(l10n.cascadeDelete),
          content: Text(l10n.cascadeDeleteWarning(itemName)),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: Text(l10n.cancel),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: colorScheme.error,
                foregroundColor: colorScheme.onError,
              ),
              onPressed: () => Navigator.pop(dialogContext, true),
              child: Text(l10n.cascadeDelete),
            ),
          ],
        ),
      );
      if (confirmed != true || !context.mounted) return;
    }

    final result = choice == _DeleteChoice.regular
        ? await repo.delete(model)
        : await cascadeDelete!(model);

    result.fold(
      (isDeleted) {
        if (isDeleted && context.mounted) {
          ScaffoldMessenger.of(context)
              .showSnackBar(SnackBar(content: Text(l10n.itemDeleted)));
        }
      },
      (exception) {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                l10n.deleteError(
                  exception.toString().replaceAll('Exception: ', ''),
                ),
              ),
              backgroundColor: colorScheme.error,
              duration: const Duration(seconds: 4),
            ),
          );
        }
      },
    );
  });
}
