import 'package:flutter/material.dart';
import 'package:quiz_master/domain/models/game_session.dart';
import 'package:quiz_master/domain/models/question.dart';
import 'package:quiz_master/domain/models/topic.dart';
import 'package:quiz_master/l10n/generated/app_localizations.dart';
import 'package:quiz_master/presentations/components/cards/model_card.dart';

class QuestionGameInfo {
  final QuestionMetadata meta;
  final void Function(Question) onActivateQuestion;

  QuestionGameInfo({
    required this.meta,
    required this.onActivateQuestion
  });
}

class TopicCard extends ModelCard<Topic> {
  final QuestionGameInfo? easyQuestionGameInfo;
  final QuestionGameInfo? hardQuestionGameInfo;

  const TopicCard.info({
    super.key,
    required super.model,
    super.onTap,
    super.onDelete,
  }): easyQuestionGameInfo = null, hardQuestionGameInfo = null;
  
  const TopicCard.game({
    super.key,
    required super.model,
    required this.easyQuestionGameInfo,
    required this.hardQuestionGameInfo
  });
  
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
        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)
      ),
      subtitle: Text(
        model.description,
        maxLines: 2, 
        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)
      ),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: _trailingActions(context)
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
        TextButton(
          onPressed: easy.meta == QuestionMetadata.inGame ? () => easy.onActivateQuestion(model.easyQuestion) : null, 
          child: Text(l10n.easyQuestion)
        ),
        TextButton(
          onPressed: hard.meta == QuestionMetadata.inGame ? () => hard.onActivateQuestion(model.easyQuestion) : null,
          child: Text(l10n.hardQuestion)
        ),
      ];
    }
    return [
      IconButton(
        onPressed: () => action(model), 
        icon: const Icon(Icons.delete, color: Colors.red)
      ),
    ];
  }
}