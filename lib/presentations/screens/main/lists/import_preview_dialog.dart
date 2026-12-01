import 'package:flutter/material.dart';
import 'package:quiz_master/data/transfer/quiz_transfer_service.dart';
import 'package:quiz_master/domain/models/question.dart';
import 'package:quiz_master/l10n/generated/app_localizations.dart';

class ImportPreviewDialog extends StatefulWidget {
  const ImportPreviewDialog({super.key, required this.packages});

  final List<QuizPackagePreview> packages;

  @override
  State<ImportPreviewDialog> createState() => _ImportPreviewDialogState();
}

class _ImportPreviewDialogState extends State<ImportPreviewDialog> {
  late final Set<String> _selected = {
    for (final package in widget.packages)
      for (final quiz in package.quizzes) _key(quiz),
  };
  var _query = '';
  final _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<QuizImportPreview> get _allQuizzes => [
    for (final package in widget.packages) ...package.quizzes,
  ];

  String _key(QuizImportPreview quiz) =>
      '${quiz.packageIndex}:${quiz.quizIndex}';

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final quizzes = _allQuizzes;
    final normalizedQuery = _query.trim().toLowerCase();
    final visiblePackages = widget.packages.where((package) {
      return normalizedQuery.isEmpty ||
          package.fileName.toLowerCase().contains(normalizedQuery) ||
          package.quizzes.any(_matchesQuiz);
    }).toList();
    final allSelected =
        quizzes.isNotEmpty && _selected.length == quizzes.length;
    return AlertDialog(
      title: Text(l10n.reviewImport),
      content: SizedBox(
        width: 680,
        height: 540,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(l10n.importPreviewHint),
            const SizedBox(height: 8),
            TextField(
              controller: _searchController,
              onChanged: (value) => setState(() => _query = value),
              decoration: InputDecoration(
                hintText: l10n.search,
                prefixIcon: const Icon(Icons.search),
                suffixIcon: normalizedQuery.isEmpty
                    ? null
                    : IconButton(
                        tooltip: l10n.clearSearch,
                        onPressed: () {
                          _searchController.clear();
                          setState(() => _query = '');
                        },
                        icon: const Icon(Icons.clear),
                      ),
              ),
            ),
            const SizedBox(height: 8),
            CheckboxListTile(
              value: allSelected,
              title: Text(l10n.selectAll),
              controlAffinity: ListTileControlAffinity.leading,
              onChanged: quizzes.isEmpty
                  ? null
                  : (selected) => setState(() {
                      _selected
                        ..clear()
                        ..addAll(
                          selected == true
                              ? quizzes.map(_key)
                              : const <String>[],
                        );
                    }),
            ),
            const Divider(height: 1),
            const SizedBox(height: 6),
            Expanded(
              child: ListView(
                children: [
                  if (visiblePackages.isEmpty)
                    Padding(
                      padding: const EdgeInsets.all(16),
                      child: Text(l10n.noSearchResults),
                    ),
                  for (final package in visiblePackages)
                    _packageTile(context, l10n, package),
                ],
              ),
            ),
            if (quizzes.isEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(l10n.noImportableQuizzes),
              ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(l10n.cancel),
        ),
        FilledButton(
          onPressed: _selected.isEmpty
              ? null
              : () {
                  final result = <int, Set<int>>{};
                  for (final quiz in quizzes) {
                    if (_selected.contains(_key(quiz))) {
                      result
                          .putIfAbsent(quiz.packageIndex, () => <int>{})
                          .add(quiz.quizIndex);
                    }
                  }
                  Navigator.pop(context, result);
                },
          child: Text(l10n.importSelectedQuizzes),
        ),
      ],
    );
  }

  Widget _packageTile(
    BuildContext context,
    AppLocalizations l10n,
    QuizPackagePreview package,
  ) {
    final topicCount = package.quizzes.fold<int>(
      0,
      (count, quiz) => count + quiz.topics.length,
    );
    final questionCount = package.quizzes.fold<int>(
      0,
      (count, quiz) => count + quiz.questionCount,
    );
    final imageCount = package.quizzes.fold<int>(
      0,
      (count, quiz) => count + quiz.imageCount,
    );
    final videoCount = package.quizzes.fold<int>(
      0,
      (count, quiz) => count + quiz.videoCount,
    );
    final audioCount = package.quizzes.fold<int>(
      0,
      (count, quiz) => count + quiz.audioCount,
    );
    return ExpansionTile(
      initiallyExpanded: widget.packages.length == 1,
      leading: Icon(
        package.error == null ? Icons.archive_outlined : Icons.error_outline,
        color: package.error == null
            ? null
            : Theme.of(context).colorScheme.error,
      ),
      title: Text(package.fileName),
      subtitle: package.error == null
          ? Text(
              l10n.importPreviewCounts(
                topicCount,
                questionCount,
                imageCount,
                videoCount,
                audioCount,
              ),
            )
          : Text(
              l10n.importErrors(package.error!),
              style: TextStyle(color: Theme.of(context).colorScheme.error),
            ),
      children: [
        for (final quiz in package.quizzes)
          if (_matchesQuiz(quiz)) _quizTile(context, l10n, quiz),
      ],
    );
  }

  Widget _quizTile(
    BuildContext context,
    AppLocalizations l10n,
    QuizImportPreview quiz,
  ) {
    final quizKey = _key(quiz);
    return ExpansionTile(
      leading: Checkbox(
        value: _selected.contains(quizKey),
        onChanged: (selected) => setState(() {
          if (selected == true) {
            _selected.add(quizKey);
          } else {
            _selected.remove(quizKey);
          }
        }),
      ),
      title: Text(quiz.title),
      subtitle: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (quiz.description.isNotEmpty) Text(quiz.description),
          Text(
            l10n.importPreviewCounts(
              quiz.topics.length,
              quiz.questionCount,
              quiz.imageCount,
              quiz.videoCount,
              quiz.audioCount,
            ),
          ),
          if (quiz.conflicts.isNotEmpty)
            Text(
              l10n.possibleConflicts(quiz.conflicts.length),
              style: TextStyle(color: Theme.of(context).colorScheme.error),
            ),
        ],
      ),
      children: [
        if (quiz.conflicts.isNotEmpty)
          ListTile(
            dense: true,
            leading: Icon(
              Icons.warning_amber_rounded,
              color: Theme.of(context).colorScheme.error,
            ),
            title: Text(l10n.possibleConflicts(quiz.conflicts.length)),
            subtitle: Text(
              quiz.conflicts
                  .map(
                    (conflict) =>
                        '${_localizedConflictKind(l10n, conflict.kind)}: '
                        '${conflict.incomingName} ↔ ${conflict.existingName}',
                  )
                  .join('\n'),
            ),
          ),
        for (final topic in quiz.topics)
          ExpansionTile(
            title: Text(topic.title),
            subtitle: topic.description.isEmpty
                ? null
                : Text(topic.description),
            children: [
              _questionTile(l10n.easyQuestion, topic.easyQuestion, l10n),
              _questionTile(l10n.hardQuestion, topic.hardQuestion, l10n),
            ],
          ),
      ],
    );
  }

  bool _matchesQuiz(QuizImportPreview quiz) {
    final query = _query.trim().toLowerCase();
    if (query.isEmpty) return true;
    final searchableText = [
      quiz.title,
      quiz.description,
      for (final topic in quiz.topics) ...[
        topic.title,
        topic.description,
        topic.easyQuestion.text,
        topic.easyQuestion.answer,
        topic.easyQuestion.mediaFileName ?? '',
        topic.hardQuestion.text,
        topic.hardQuestion.answer,
        topic.hardQuestion.mediaFileName ?? '',
      ],
      for (final conflict in quiz.conflicts)
        '${conflict.incomingName} ${conflict.existingName}',
    ].join(' ').toLowerCase();
    return searchableText.contains(query);
  }

  String _localizedConflictKind(AppLocalizations l10n, String kind) =>
      switch (kind) {
        'quiz' => l10n.quizItem,
        'topic' => l10n.topicItem,
        'question' => l10n.questionItem,
        _ => kind,
      };

  Widget _questionTile(
    String label,
    QuizImportQuestionPreview question,
    AppLocalizations l10n,
  ) {
    final mediaDescription = question.mediaFileName == null
        ? l10n.noAttachment
        : '${switch (question.mediaType) {
            QuestionMediaType.image => l10n.attachImage,
            QuestionMediaType.video => l10n.attachVideo,
            QuestionMediaType.audio => l10n.attachAudio,
            null => l10n.noAttachment,
          }}: ${question.mediaFileName}';
    return ListTile(
      dense: true,
      leading: const Icon(Icons.help_outline),
      title: Text('$label: ${question.text}'),
      subtitle: Text(
        '${l10n.answerOfQuestion}: ${question.answer}\n$mediaDescription',
      ),
    );
  }
}
