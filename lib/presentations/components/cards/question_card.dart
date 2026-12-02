import 'package:flutter/material.dart';
import 'package:quiz_master/domain/models/question.dart';
import 'package:quiz_master/l10n/generated/app_localizations.dart';
import 'package:quiz_master/presentations/components/cards/model_card.dart';

class QuestionCard extends ModelCard<Question> {
  const QuestionCard({
    super.key,
    required super.model,
    super.onTap,
    super.onDelete,
    this.duplicateCount = 0,
    this.onCompareDuplicates,
  });

  final int duplicateCount;
  final VoidCallback? onCompareDuplicates;
  @override
  Widget build(BuildContext context) {
    final mediaIcon = switch (model.media?.type) {
      QuestionMediaType.image => Icons.image_outlined,
      QuestionMediaType.video => Icons.video_file_outlined,
      QuestionMediaType.audio => Icons.audio_file_outlined,
      null => Icons.question_mark,
    };
    return Card(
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
        leading: CircleAvatar(child: Icon(mediaIcon)),
        title: Text(
          model.text,
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              AppLocalizations.of(context)!.answerForQuestion(model.answer),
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
  }

  List<Widget> _trailingActions(BuildContext context) {
    final action = onDelete;
    if (action == null) {
      return const [];
    }
    return [
      IconButton(
        onPressed: () => action(model),
        icon: Icon(
          Icons.delete,
          color: Theme.of(context).colorScheme.error,
        ),
      ),
    ];
  }
}
