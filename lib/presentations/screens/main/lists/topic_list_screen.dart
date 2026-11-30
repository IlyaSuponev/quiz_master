import 'package:flutter/material.dart';
import 'package:quiz_master/data/database/isar_database.dart';
import 'package:quiz_master/data/repositories/isar_question_repository.dart';
import 'package:quiz_master/data/repositories/isar_topic_repository.dart';
import 'package:quiz_master/domain/models/topic.dart';
import 'package:quiz_master/l10n/generated/app_localizations.dart';
import 'package:quiz_master/presentations/components/card_list.dart';
import 'package:quiz_master/presentations/components/cards/topic_card.dart';
import 'package:quiz_master/presentations/components/delete_dialog.dart';
import 'package:quiz_master/presentations/components/title_bar.dart';
import 'package:quiz_master/presentations/screens/main/edit_forms/topic_edit_form.dart';

class TopicListScreen extends StatelessWidget {
  const TopicListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final repo = IsarTopicRepository(db: IsarDatabase.instance);
    final l10n = AppLocalizations.of(context)!;
    final qRepo = IsarQuestionRepository(db: IsarDatabase.instance);

    return Scaffold(
      appBar: titleBar(
        context: context,
        actions: [
          IconButton(
            onPressed: () {
              debugPrint("Click adding new topic");
              Navigator.push(
                context, 
                MaterialPageRoute(
                  builder: (context) => TopicEditForm.create(repo: repo, questionRepo: qRepo)
                )
              );
            },
            tooltip: l10n.addTopic,
            icon: const Icon(Icons.add)
          ),
        ]
      ),
      body: ModelCardList<Topic>(
        repo: repo,
        cardFabric: (topic) {
          return TopicCard.info(
            key: ValueKey(topic.id),
            model: topic,
            onTap: (topic) {
              debugPrint("Choose to edit topic: '${topic.title}'");
              Navigator.push(
                context, 
                MaterialPageRoute(
                  builder: (context) => TopicEditForm.edit(repo: repo, questionRepo: qRepo, model: topic)
                )
              );
            },
            onDelete: (topic) {
              debugPrint("Delete topic: '${topic.title}'");
              showDeleteConfirmationDialog(context, repo, topic, (t) => t.title);
            },
          );
        },
      ),
    );
  }
}