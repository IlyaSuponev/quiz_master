import 'package:flutter/material.dart';
import 'package:quiz_master/domain/models/question.dart';
import 'package:quiz_master/domain/models/quiz.dart';
import 'package:quiz_master/domain/models/topic.dart';
import 'package:quiz_master/domain/services/duplicate_detector.dart';
import 'package:quiz_master/l10n/generated/app_localizations.dart';

typedef DuplicateComparisonFieldBuilder =
    List<DuplicateComparisonField> Function(Object first, Object second);
typedef DuplicateComparisonMatchChecker = bool Function(
  Object first,
  Object second,
);
typedef DuplicateComparisonEditAction =
    Future<DuplicateComparisonEditResult?> Function(
      Object first,
      Object second,
    );

class DuplicateComparisonEditResult {
  const DuplicateComparisonEditResult({
    required this.firstModel,
    required this.secondModel,
    this.merged = false,
  });

  final Object firstModel;
  final Object secondModel;
  final bool merged;
}

class DuplicateComparisonField {
  const DuplicateComparisonField({
    required this.label,
    required this.firstValue,
    required this.secondValue,
  });

  final String label;
  final String firstValue;
  final String secondValue;
}

class DuplicateComparisonScreen extends StatefulWidget {
  const DuplicateComparisonScreen._({
    required this.title,
    required this.firstModel,
    required this.secondModel,
    required this.nameOf,
    required this.fieldsFor,
    required this.hasMatchingKey,
    required this.onEditFirst,
    required this.onEditSecond,
  });

  final String title;
  final Object firstModel;
  final Object secondModel;
  final String Function(Object) nameOf;
  final DuplicateComparisonFieldBuilder fieldsFor;
  final DuplicateComparisonMatchChecker hasMatchingKey;
  final DuplicateComparisonEditAction onEditFirst;
  final DuplicateComparisonEditAction onEditSecond;

  static DuplicateComparisonScreen quizzes({
    required Quiz first,
    required Quiz second,
    required String noTopics,
    required String noAttachment,
    required Future<Quiz?> Function(Quiz current) onEditFirst,
    required Future<Quiz?> Function(Quiz current) onEditSecond,
  }) => DuplicateComparisonScreen._(
    title: 'quiz',
    firstModel: first,
    secondModel: second,
    nameOf: (model) => (model as Quiz).title,
    fieldsFor: (first, second) =>
        _quizFields(first as Quiz, second as Quiz, noTopics, noAttachment),
    hasMatchingKey: (first, second) =>
        normalizeDuplicateKey((first as Quiz).title) ==
        normalizeDuplicateKey((second as Quiz).title),
    onEditFirst: (firstModel, secondModel) async {
      final updated = await onEditFirst(firstModel as Quiz);
      return updated == null
          ? null
          : DuplicateComparisonEditResult(
              firstModel: updated,
              secondModel: secondModel,
            );
    },
    onEditSecond: (firstModel, secondModel) async {
      final updated = await onEditSecond(secondModel as Quiz);
      return updated == null
          ? null
          : DuplicateComparisonEditResult(
              firstModel: firstModel,
              secondModel: updated,
            );
    },
  );

  static DuplicateComparisonScreen topics({
    required Topic first,
    required Topic second,
    required String noAttachment,
    required Future<Topic?> Function(Topic current) onEditFirst,
    required Future<Topic?> Function(Topic current) onEditSecond,
  }) => DuplicateComparisonScreen._(
    title: 'topic',
    firstModel: first,
    secondModel: second,
    nameOf: (model) => (model as Topic).title,
    fieldsFor: (first, second) =>
        _topicFields(first as Topic, second as Topic, noAttachment),
    hasMatchingKey: (first, second) =>
        normalizeDuplicateKey((first as Topic).title) ==
        normalizeDuplicateKey((second as Topic).title),
    onEditFirst: (firstModel, secondModel) async {
      final updated = await onEditFirst(firstModel as Topic);
      return updated == null
          ? null
          : DuplicateComparisonEditResult(
              firstModel: updated,
              secondModel: secondModel,
            );
    },
    onEditSecond: (firstModel, secondModel) async {
      final updated = await onEditSecond(secondModel as Topic);
      return updated == null
          ? null
          : DuplicateComparisonEditResult(
              firstModel: firstModel,
              secondModel: updated,
            );
    },
  );

  static DuplicateComparisonScreen questions({
    required Question first,
    required Question second,
    required String noAttachment,
    required Future<Question?> Function(Question current) onEditFirst,
    required Future<Question?> Function(Question current) onEditSecond,
    required Future<Question?> Function(Question survivor, Question duplicate)
    mergeIfDuplicate,
  }) => DuplicateComparisonScreen._(
    title: 'question',
    firstModel: first,
    secondModel: second,
    nameOf: (model) => (model as Question).text,
    fieldsFor: (first, second) =>
        _questionFields(first as Question, second as Question, noAttachment),
    hasMatchingKey: (first, second) =>
        normalizeDuplicateKey((first as Question).text) ==
        normalizeDuplicateKey((second as Question).text),
    onEditFirst: (firstModel, secondModel) async {
      final first = firstModel as Question;
      final second = secondModel as Question;
      final updated = await onEditFirst(first);
      if (updated == null) return null;
      final canonical = await mergeIfDuplicate(second, updated);
      return canonical == null
          ? DuplicateComparisonEditResult(
              firstModel: updated,
              secondModel: second,
            )
          : DuplicateComparisonEditResult(
              firstModel: canonical,
              secondModel: canonical,
              merged: true,
            );
    },
    onEditSecond: (firstModel, secondModel) async {
      final first = firstModel as Question;
      final second = secondModel as Question;
      final updated = await onEditSecond(second);
      if (updated == null) return null;
      final canonical = await mergeIfDuplicate(first, updated);
      return canonical == null
          ? DuplicateComparisonEditResult(
              firstModel: first,
              secondModel: updated,
            )
          : DuplicateComparisonEditResult(
              firstModel: canonical,
              secondModel: canonical,
              merged: true,
            );
    },
  );

  static List<DuplicateComparisonField> _quizFields(
    Quiz first,
    Quiz second,
    String noTopics,
    String noAttachment,
  ) => [
    DuplicateComparisonField(
      label: 'title',
      firstValue: first.title,
      secondValue: second.title,
    ),
    DuplicateComparisonField(
      label: 'description',
      firstValue: first.description,
      secondValue: second.description,
    ),
    DuplicateComparisonField(
      label: 'topicsAndQuestions',
      firstValue: _quizContents(first, noTopics, noAttachment),
      secondValue: _quizContents(second, noTopics, noAttachment),
    ),
  ];

  static List<DuplicateComparisonField> _topicFields(
    Topic first,
    Topic second,
    String noAttachment,
  ) => [
    DuplicateComparisonField(
      label: 'title',
      firstValue: first.title,
      secondValue: second.title,
    ),
    DuplicateComparisonField(
      label: 'description',
      firstValue: first.description,
      secondValue: second.description,
    ),
    DuplicateComparisonField(
      label: 'easyQuestion',
      firstValue: _questionContents(first.easyQuestion, noAttachment),
      secondValue: _questionContents(second.easyQuestion, noAttachment),
    ),
    DuplicateComparisonField(
      label: 'hardQuestion',
      firstValue: _questionContents(first.hardQuestion, noAttachment),
      secondValue: _questionContents(second.hardQuestion, noAttachment),
    ),
  ];

  static List<DuplicateComparisonField> _questionFields(
    Question first,
    Question second,
    String noAttachment,
  ) => [
    DuplicateComparisonField(
      label: 'text',
      firstValue: first.text,
      secondValue: second.text,
    ),
    DuplicateComparisonField(
      label: 'answer',
      firstValue: first.answer,
      secondValue: second.answer,
    ),
    DuplicateComparisonField(
      label: 'media',
      firstValue: _mediaName(first.media, noAttachment),
      secondValue: _mediaName(second.media, noAttachment),
    ),
  ];

  static String _quizContents(Quiz quiz, String noTopics, String noAttachment) {
    if (quiz.topics.isEmpty) return noTopics;
    final topics = quiz.topics.toList()
      ..sort((a, b) => a.title.toLowerCase().compareTo(b.title.toLowerCase()));
    return topics
        .map(
          (topic) =>
              '${topic.title}\n${topic.description}\n'
              '• ${_questionContents(topic.easyQuestion, noAttachment)}\n'
              '• ${_questionContents(topic.hardQuestion, noAttachment)}',
        )
        .join('\n\n');
  }

  static String _questionContents(Question question, String noAttachment) =>
      '${question.text}\n${question.answer}\n'
      '${_mediaName(question.media, noAttachment)}';

  static String _mediaName(QuestionMedia? media, String noAttachment) =>
      media == null ? noAttachment : '${media.type.name}: ${media.fileName}';

  @override
  State<DuplicateComparisonScreen> createState() =>
      _DuplicateComparisonScreenState();
}

class _DuplicateComparisonScreenState extends State<DuplicateComparisonScreen> {
  late Object _firstModel;
  late Object _secondModel;
  bool _isEditing = false;
  bool _identicalQuestionsMerged = false;

  @override
  void initState() {
    super.initState();
    _firstModel = widget.firstModel;
    _secondModel = widget.secondModel;
  }

  Future<void> _edit(bool first) async {
    if (_isEditing) return;
    setState(() => _isEditing = true);
    try {
      final result = await (first
          ? widget.onEditFirst(_firstModel, _secondModel)
          : widget.onEditSecond(_firstModel, _secondModel));
      if (!mounted) return;
      setState(() {
        if (result != null) {
          _firstModel = result.firstModel;
          _secondModel = result.secondModel;
          _identicalQuestionsMerged = result.merged;
        }
        _isEditing = false;
      });
    } catch (_) {
      if (mounted) setState(() => _isEditing = false);
      rethrow;
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final stillMatches = widget.hasMatchingKey(_firstModel, _secondModel);
    final fields = widget.fieldsFor(_firstModel, _secondModel);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.comparePossibleCopies)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _comparisonStatus(context, l10n, stillMatches),
          const SizedBox(height: 12),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: _entityHeader(
                  l10n.firstCopy,
                  widget.nameOf(_firstModel),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _entityHeader(
                  l10n.secondCopy,
                  widget.nameOf(_secondModel),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          for (final field in fields) _fieldCard(context, l10n, field),
          const SizedBox(height: 12),
          Wrap(
            alignment: WrapAlignment.end,
            spacing: 12,
            runSpacing: 8,
            children: [
              OutlinedButton.icon(
                onPressed: _isEditing ? null : () => _edit(true),
                icon: const Icon(Icons.edit_outlined),
                label: Text(l10n.editFirstCopy),
              ),
              FilledButton.icon(
                onPressed: _isEditing ? null : () => _edit(false),
                icon: const Icon(Icons.edit),
                label: Text(l10n.editSecondCopy),
              ),
              if (_isEditing)
                const Padding(
                  padding: EdgeInsets.all(8),
                  child: SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _comparisonStatus(
    BuildContext context,
    AppLocalizations l10n,
    bool stillMatches,
  ) {
    final colorScheme = Theme.of(context).colorScheme;
    return Card(
      color: stillMatches
          ? colorScheme.errorContainer
          : colorScheme.primaryContainer,
      child: ListTile(
        leading: Icon(
          stillMatches ? Icons.warning_amber_rounded : Icons.check_circle,
          color: stillMatches
              ? colorScheme.onErrorContainer
              : colorScheme.onPrimaryContainer,
        ),
        title: Text(
          _identicalQuestionsMerged
              ? l10n.identicalQuestionsMerged
              : stillMatches
              ? l10n.possibleCopyStillExists
              : l10n.possibleCopyResolved,
        ),
      ),
    );
  }

  Widget _entityHeader(String label, String name) => Card(
    child: Padding(
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: const TextStyle(fontWeight: FontWeight.bold)),
          const SizedBox(height: 4),
          Text(name, maxLines: 3, overflow: TextOverflow.ellipsis),
        ],
      ),
    ),
  );

  Widget _fieldCard(
    BuildContext context,
    AppLocalizations l10n,
    DuplicateComparisonField field,
  ) {
    final differs = field.firstValue != field.secondValue;
    final color = differs
        ? Theme.of(context).colorScheme.tertiaryContainer
        : Theme.of(context).colorScheme.surfaceContainerHighest;
    final label = switch (field.label) {
      'title' => switch (widget.title) {
        'quiz' => l10n.titleOfQuiz,
        'topic' => l10n.titleOfTopic,
        _ => l10n.titleOfQuestion,
      },
      'description' =>
        widget.title == 'topic'
            ? l10n.descriptionOfTopic
            : l10n.descriptionOfQuiz,
      'topicsAndQuestions' => l10n.topicsAndQuestions,
      'easyQuestion' => l10n.easyQuestion,
      'hardQuestion' => l10n.hardQuestion,
      'text' => l10n.titleOfQuestion,
      'answer' => l10n.answerOfQuestion,
      'media' => l10n.questionMediaLabel,
      _ => field.label,
    };
    return Card(
      color: color,
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    label,
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
                if (differs)
                  Chip(
                    avatar: const Icon(Icons.compare_arrows, size: 16),
                    label: Text(l10n.valuesDiffer),
                    visualDensity: VisualDensity.compact,
                    padding: EdgeInsets.zero,
                  ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(child: SelectableText(field.firstValue)),
                const SizedBox(width: 12),
                Expanded(child: SelectableText(field.secondValue)),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

Future<T?> selectDuplicatePeer<T>({
  required BuildContext context,
  required String title,
  required List<T> candidates,
  required String Function(T) labelOf,
}) async {
  if (candidates.length == 1) return candidates.single;
  return showDialog<T>(
    context: context,
    builder: (context) {
      var query = '';
      return StatefulBuilder(
        builder: (context, setState) {
          final l10n = AppLocalizations.of(context)!;
          final visibleCandidates = candidates
              .where(
                (candidate) =>
                    labelOf(candidate)
                        .toLowerCase()
                        .contains(query.trim().toLowerCase()),
              )
              .toList();
          return AlertDialog(
            title: Text(title),
            content: SizedBox(
              width: 480,
              height: 420,
              child: Column(
                children: [
                  TextField(
                    autofocus: true,
                    onChanged: (value) => setState(() => query = value),
                    decoration: InputDecoration(
                      hintText: l10n.search,
                      prefixIcon: const Icon(Icons.search),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Expanded(
                    child: visibleCandidates.isEmpty
                        ? Center(child: Text(l10n.noSearchResults))
                        : ListView(
                            children: [
                              for (final candidate in visibleCandidates)
                                ListTile(
                                  title: Text(labelOf(candidate)),
                                  onTap: () =>
                                      Navigator.pop(context, candidate),
                                ),
                            ],
                          ),
                  ),
                ],
              ),
            ),
          );
        },
      );
    },
  );
}
