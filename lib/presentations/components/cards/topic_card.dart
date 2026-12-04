import 'package:flutter/material.dart';
import 'package:quiz_master/domain/models/game_session.dart';
import 'package:quiz_master/domain/models/question.dart';
import 'package:quiz_master/domain/models/topic.dart';
import 'package:quiz_master/l10n/generated/app_localizations.dart';
import 'package:quiz_master/presentations/components/cards/model_card.dart';

class QuestionGameInfo {
  final QuestionMetadata meta;
  final void Function(Question) onActivateQuestion;

  QuestionGameInfo({required this.meta, required this.onActivateQuestion});
}

class TopicCard extends ModelCard<Topic> {
  final QuestionGameInfo? easyQuestionGameInfo;
  final QuestionGameInfo? hardQuestionGameInfo;
  final int duplicateCount;
  final VoidCallback? onCompareDuplicates;
  final void Function(Topic, ActiveQuestionType, bool)? onQuestionFocus;

  const TopicCard.info({
    super.key,
    required super.model,
    super.onTap,
    super.onDelete,
    this.duplicateCount = 0,
    this.onCompareDuplicates,
  }) : easyQuestionGameInfo = null,
       hardQuestionGameInfo = null,
       onQuestionFocus = null;

  const TopicCard.game({
    super.key,
    required super.model,
    required this.easyQuestionGameInfo,
    required this.hardQuestionGameInfo,
    this.onQuestionFocus,
  }) : duplicateCount = 0,
       onCompareDuplicates = null;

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
      leading: const CircleAvatar(child: Icon(Icons.topic)),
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
    final action = onDelete;
    if (action == null) {
      final easy = easyQuestionGameInfo;
      final hard = hardQuestionGameInfo;
      if (easy == null || hard == null) return const [];
      final l10n = AppLocalizations.of(context)!;
      return [
        Focus(
          onFocusChange: (hasFocus) =>
              onQuestionFocus?.call(model, ActiveQuestionType.easy, hasFocus),
          child: TextButton(
            onPressed: easy.meta == QuestionMetadata.inGame
                ? () => easy.onActivateQuestion(model.easyQuestion)
                : null,
            child: Text(l10n.easyQuestion),
          ),
        ),
        Focus(
          onFocusChange: (hasFocus) =>
              onQuestionFocus?.call(model, ActiveQuestionType.hard, hasFocus),
          child: TextButton(
            onPressed: hard.meta == QuestionMetadata.inGame
                ? () => hard.onActivateQuestion(model.hardQuestion)
                : null,
            child: Text(l10n.hardQuestion),
          ),
        ),
      ];
    }
    return [
      IconButton(
        onPressed: () => action(model),
        icon: Icon(Icons.delete, color: Theme.of(context).colorScheme.error),
      ),
    ];
  }
}
