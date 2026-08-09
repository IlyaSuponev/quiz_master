import 'package:flutter/material.dart';
import 'package:quiz_master/domain/models/question.dart';
import 'package:quiz_master/domain/models/topic.dart';
import 'package:quiz_master/presentations/components/cards/model_card.dart';

class TopicCard extends ModelCard<Topic> {
  final void Function(Question)? onChooseEasy;
  final void Function(Question)? onChooseHard;
  const TopicCard.info({
    super.key,
    required super.model,
    super.onTap,
    super.onDelete,
  }): onChooseEasy = null, onChooseHard = null;
  
  const TopicCard.game({
    super.key,
    required super.model,
    required this.onChooseEasy,
    required this.onChooseHard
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
      final easy = onChooseEasy;
      final hard = onChooseHard;
      if (easy == null || hard == null) return const [];
      return [
        TextButton(
          onPressed: () => easy(model.easyQuestion), 
          child: const Text("Easy question")
        ),
        TextButton(
          onPressed: () => hard(model.hardQuestion), 
          child: const Text("Hard question")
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