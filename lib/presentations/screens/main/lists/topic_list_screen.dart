import 'package:flutter/material.dart';
import 'package:quiz_master/data/database/isar_database.dart';
import 'package:quiz_master/data/repositories/isar_question_repository.dart';
import 'package:quiz_master/data/repositories/isar_topic_repository.dart';
import 'package:quiz_master/data/services/cascade_delete_service.dart';
import 'package:quiz_master/domain/models/topic.dart';
import 'package:quiz_master/domain/services/duplicate_detector.dart';
import 'package:quiz_master/l10n/generated/app_localizations.dart';
import 'package:quiz_master/presentations/components/card_list.dart';
import 'package:quiz_master/presentations/components/cards/topic_card.dart';
import 'package:quiz_master/presentations/components/delete_dialog.dart';
import 'package:quiz_master/presentations/components/title_bar.dart';
import 'package:quiz_master/presentations/screens/main/duplicate_comparison_screen.dart';
import 'package:quiz_master/presentations/screens/main/edit_forms/topic_edit_form.dart';

class TopicListScreen extends StatelessWidget {
  const TopicListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final repo = IsarTopicRepository(db: IsarDatabase.instance);
    final cascadeDeleteService = CascadeDeleteService(
      database: IsarDatabase.instance,
    );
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
                  builder: (context) =>
                      TopicEditForm.create(repo: repo, questionRepo: qRepo),
                ),
              );
            },
            tooltip: l10n.addTopic,
            icon: const Icon(Icons.add),
          ),
        ],
      ),
      body: ModelCardList<Topic>(
        repo: repo,
        searchText: (topic) => [
          topic.title,
          topic.description,
          topic.easyQuestion.text,
          topic.easyQuestion.answer,
          topic.hardQuestion.text,
          topic.hardQuestion.answer,
        ].join(' '),
        filters: [
          ModelCardListFilter(
            label: l10n.allItems,
            matches: (topic, _) => true,
          ),
          ModelCardListFilter(
            label: l10n.possibleCopiesFilter,
            matches: (topic, all) =>
                DuplicateDetector.topicsWithSameTitle(topic, all).isNotEmpty,
          ),
        ],
        cardFabric: (topic) => TopicCard.info(
          key: ValueKey(topic.id),
          model: topic,
          onTap: (topic) => _editTopic(context, repo, qRepo, topic),
          onDelete: (topic) => showDeleteConfirmationDialog(
            context,
            repo,
            topic,
            (t) => t.title,
            cascadeDelete: cascadeDeleteService.cascadeDelete,
          ),
        ),
        cardFabricWithItems: (topic, allTopics) {
          final matches = DuplicateDetector.topicsWithSameTitle(
            topic,
            allTopics,
          );
          return TopicCard.info(
            key: ValueKey(topic.id),
            model: topic,
            duplicateCount: matches.length,
            onCompareDuplicates: matches.isEmpty
                ? null
                : () => _compareTopic(context, topic, matches, repo, qRepo),
            onTap: (topic) => _editTopic(context, repo, qRepo, topic),
            onDelete: (topic) => showDeleteConfirmationDialog(
              context,
              repo,
              topic,
              (t) => t.title,
              cascadeDelete: cascadeDeleteService.cascadeDelete,
            ),
          );
        },
      ),
    );
  }

  Future<Topic?> _editTopic(
    BuildContext context,
    IsarTopicRepository repo,
    IsarQuestionRepository questionRepo,
    Topic topic,
  ) {
    return Navigator.push<Topic>(
      context,
      MaterialPageRoute<Topic>(
        builder: (context) => TopicEditForm.edit(
          repo: repo,
          questionRepo: questionRepo,
          model: topic,
        ),
      ),
    );
  }

  Future<void> _compareTopic(
    BuildContext context,
    Topic topic,
    List<Topic> matches,
    IsarTopicRepository repo,
    IsarQuestionRepository questionRepo,
  ) async {
    final l10n = AppLocalizations.of(context)!;
    final other = await selectDuplicatePeer<Topic>(
      context: context,
      title: l10n.possibleCopyBadge(matches.length),
      candidates: matches,
      labelOf: (candidate) =>
          '${candidate.title}\n${candidate.description}\n'
          '${candidate.easyQuestion.text}\n${candidate.hardQuestion.text}',
    );
    if (other == null || !context.mounted) return;
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => DuplicateComparisonScreen.topics(
          first: topic,
          second: other,
          noAttachment: l10n.noAttachment,
          onEditFirst: (current) =>
              _editTopic(context, repo, questionRepo, current),
          onEditSecond: (current) =>
              _editTopic(context, repo, questionRepo, current),
        ),
      ),
    );
  }
}
