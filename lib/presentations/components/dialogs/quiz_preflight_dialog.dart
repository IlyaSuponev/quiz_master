import 'package:flutter/material.dart';
import 'package:quiz_master/data/services/quiz_preflight_checker.dart';
import 'package:quiz_master/l10n/generated/app_localizations.dart';

class QuizPreflightDialog extends StatelessWidget {
  const QuizPreflightDialog({super.key, required this.report});

  final QuizPreflightReport report;

  String _locationLabel(QuizQuestionLocation location, AppLocalizations l10n) {
    final difficulty = switch (location.difficulty) {
      QuizQuestionDifficulty.easy => l10n.easy,
      QuizQuestionDifficulty.hard => l10n.hard,
    };
    final topicTitle = location.topicTitle.isEmpty
        ? l10n.untitledTopic
        : location.topicTitle;
    return '$topicTitle ($difficulty)';
  }

  String _mediaLocationLabel(QuizPreflightIssue issue, AppLocalizations l10n) {
    final questionLocation = issue.questionLocation;
    if (questionLocation != null) {
      return _locationLabel(questionLocation, l10n);
    }
    return switch (issue.mediaLocation) {
      'start' => l10n.startSound,
      'question' => l10n.questionSound,
      'winner' => l10n.winnerSound,
      'draw' => l10n.drawSound,
      _ => issue.mediaLocation ?? '',
    };
  }

  String _issueText(
    QuizPreflightIssue issue,
    AppLocalizations l10n,
  ) => switch (issue.type) {
    QuizPreflightIssueType.noTopics => l10n.quizPreflightNoTopics,
    QuizPreflightIssueType.emptyTopic => l10n.quizPreflightEmptyTopic(
      issue.topicTitle?.isEmpty == true
          ? l10n.untitledTopic
          : issue.topicTitle ?? l10n.untitledTopic,
    ),
    QuizPreflightIssueType.emptyQuestion => l10n.quizPreflightEmptyQuestion(
      issue.topicTitle?.isEmpty == true
          ? l10n.untitledTopic
          : issue.topicTitle ?? l10n.untitledTopic,
      issue.difficulty == QuizQuestionDifficulty.easy ? l10n.easy : l10n.hard,
    ),
    QuizPreflightIssueType.duplicateQuestion =>
      l10n.quizPreflightDuplicateQuestion(
        issue.questionText ?? '',
        issue.locations
            .map((location) => _locationLabel(location, l10n))
            .join(', '),
      ),
    QuizPreflightIssueType.missingMedia => l10n.quizPreflightMissingMedia(
      issue.fileName ?? '',
      _mediaLocationLabel(issue, l10n),
    ),
    QuizPreflightIssueType.invalidPattern => l10n.quizPreflightInvalidPattern(
      issue.fileName ?? '',
      _mediaLocationLabel(issue, l10n),
    ),
  };

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = Theme.of(context).colorScheme;
    return AlertDialog(
      title: Text(l10n.quizPreflightTitle),
      content: SizedBox(
        width: 560,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(l10n.quizPreflightDescription),
            const SizedBox(height: 12),
            ConstrainedBox(
              constraints: const BoxConstraints(maxHeight: 360),
              child: ListView.separated(
                shrinkWrap: true,
                itemCount: report.issues.length,
                separatorBuilder: (_, _) => const Divider(height: 1),
                itemBuilder: (context, index) => ListTile(
                  contentPadding: EdgeInsets.zero,
                  minLeadingWidth: 28,
                  leading: Icon(Icons.warning_amber, color: colors.tertiary),
                  title: Text(_issueText(report.issues[index], l10n)),
                ),
              ),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(false),
          child: Text(l10n.backToQuiz),
        ),
        FilledButton(
          onPressed: () => Navigator.of(context).pop(true),
          child: Text(l10n.continueAnyway),
        ),
      ],
    );
  }
}
