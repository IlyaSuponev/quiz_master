import 'package:flutter/material.dart';
import 'package:quiz_master/data/database/isar_database.dart';
import 'package:quiz_master/data/repositories/isar_topic_repository.dart';
import 'package:quiz_master/domain/models/topic.dart';
import 'package:quiz_master/presentations/components/card_list.dart';
import 'package:quiz_master/presentations/components/cards/topic_card.dart';
import 'package:quiz_master/presentations/components/title_bar.dart';

class TopicListScreen extends StatelessWidget {
  const TopicListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final repo = IsarTopicRepository(db: IsarDatabase.instance);

    return Scaffold(
      appBar: titleBar(
        context: context,
        actions: [
          IconButton(
            onPressed: () => debugPrint("Click adding new topic"),
            tooltip: "Add topic",
            icon: const Icon(Icons.add)
          ),
        ]
      ),
      body: ModelCardList<Topic>(
        repo: repo,
        cardFabric: (quiz) {
          return TopicCard(
            key: ValueKey(quiz.id),
            model: quiz,
            onTap: (selectedQuiz) {
              debugPrint("Choose to edit topic: '${selectedQuiz.title}'");
            },
            onDelete: (selectedQuiz) {
              debugPrint("Delete topic: '${selectedQuiz.title}'");
            },
          );
        },
      ),
    );
  }
}