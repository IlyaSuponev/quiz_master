import 'package:flutter/material.dart';
import 'package:quiz_master/domain/models/quiz.dart';
import 'package:quiz_master/l10n/generated/app_localizations.dart';
import 'package:quiz_master/presentations/components/cards/model_card.dart';

class QuizCard extends ModelCard<Quiz> {
  final void Function(Quiz)? onPlay;
  final int duplicateCount;
  final VoidCallback? onCompareDuplicates;

  const QuizCard.demo({
    super.key,
    required super.model,
    super.onTap,
    super.onDelete,
    this.duplicateCount = 0,
    this.onCompareDuplicates,
  }) : onPlay = null;

  const QuizCard.play({super.key, required super.model, this.onPlay})
    : duplicateCount = 0,
      onCompareDuplicates = null,
      super(onDelete: null, onTap: null);

  @override
  Widget build(BuildContext context) => Card(
    elevation: 2,
    margin: const EdgeInsets.symmetric(vertical: 8.0, horizontal: 4.0),
    child: ListTile(
      onTap: () {
        final onTap = this.onTap;
        if (onTap != null) {
          debugPrint("Tap on quiz card of $model");
          onTap(model);
        }
      },
      leading: const CircleAvatar(child: Icon(Icons.quiz)),
      title: Text(
        model.title,
        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
      ),
      subtitle: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            model.description,
            maxLines: 2,
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
          ),
          if (duplicateCount > 0)
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton.icon(
                onPressed: onCompareDuplicates,
                icon: const Icon(Icons.content_copy, size: 16),
                label: Text(
                  AppLocalizations.of(context)!
                      .possibleCopyBadge(duplicateCount),
                ),
              ),
            ),
        ],
      ),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: _trailingActions(context),
      ),
    ),
  );

  List<Widget> _trailingActions(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    var action = onDelete;
    var icon = Icons.delete;
    var color = colorScheme.error;
    if (action == null) {
      action = onPlay;
      icon = Icons.play_arrow;
      color = colorScheme.primary;
    }
    final resultAction = action;
    if (resultAction == null) {
      return const [];
    }
    return [
      IconButton(
        onPressed: () => resultAction(model),
        icon: Icon(icon, color: color),
      ),
    ];
  }
}
