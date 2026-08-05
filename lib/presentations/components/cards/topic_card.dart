import 'package:flutter/material.dart';
import 'package:quiz_master/domain/models/topic.dart';
import 'package:quiz_master/presentations/components/cards/model_card.dart';

class TopicCard extends ModelCard<Topic> {
  const TopicCard({
    super.key,
    required super.model,
    super.onTap,
    super.onDelete,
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
      return const [];
    }
    return [
      IconButton(
        onPressed: () => action(model), 
        icon: const Icon(Icons.delete, color: Colors.red)
      ),
    ];
  }
}