import 'package:flutter/material.dart';
import 'package:quiz_master/domain/models/model.dart';
import 'package:quiz_master/domain/models/question.dart';
import 'package:quiz_master/domain/models/quiz.dart';
import 'package:quiz_master/domain/models/topic.dart';
import 'package:quiz_master/l10n/generated/app_localizations.dart';
import 'package:quiz_master/domain/respositories/model_repository.dart';

void showDeleteConfirmationDialog<M extends Model>(
    BuildContext context, 
    ModelRepository<M> repo, 
    M model,
    String Function(M) toName,
  ) {
    final l10n = AppLocalizations.of(context)!;
    final colorScheme = Theme.of(context).colorScheme;
    final itemType = switch (model) {
      Quiz() => l10n.quizItem,
      Topic() => l10n.topicItem,
      Question() => l10n.questionItem,
      _ => model.runtimeType.toString().toLowerCase(),
    };
    showDialog<bool>(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text(l10n.deleting),
          content: Text(l10n.deleteConfirmation(itemType, toName(model))),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: Text(l10n.cancel),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: colorScheme.error,
                foregroundColor: colorScheme.onError,
              ),
              onPressed: () => Navigator.pop(context, true),
              child: Text(l10n.delete),
            ),
          ],
        );
      },
    ).then((bool? isConfirmed) async {
      if (isConfirmed == true) {
        final result = await repo.delete(model);

        result.fold(
          (isDeleted) {
            if (isDeleted && context.mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text(l10n.itemDeleted)),
              );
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
      }
    });
  }