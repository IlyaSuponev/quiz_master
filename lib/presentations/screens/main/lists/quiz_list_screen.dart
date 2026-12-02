import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:quiz_master/data/database/isar_database.dart';
import 'package:quiz_master/data/repositories/isar_question_repository.dart';
import 'package:quiz_master/data/repositories/isar_quiz_repository.dart';
import 'package:quiz_master/data/repositories/isar_topic_repository.dart';
import 'package:quiz_master/data/services/cascade_delete_service.dart';
import 'package:quiz_master/data/transfer/quiz_transfer_service.dart';
import 'package:quiz_master/domain/models/question.dart';
import 'package:quiz_master/domain/models/quiz.dart';
import 'package:quiz_master/domain/services/duplicate_detector.dart';
import 'package:quiz_master/l10n/generated/app_localizations.dart';
import 'package:quiz_master/presentations/components/card_list.dart';
import 'package:quiz_master/presentations/components/cards/quiz_card.dart';
import 'package:quiz_master/presentations/components/delete_dialog.dart';
import 'package:quiz_master/presentations/components/title_bar.dart';
import 'package:quiz_master/presentations/screens/main/duplicate_comparison_screen.dart';
import 'package:quiz_master/presentations/screens/main/edit_forms/quiz_edit_form.dart';
import 'package:quiz_master/presentations/screens/main/lists/import_preview_dialog.dart';

class QuizListScreen extends StatefulWidget {
  const QuizListScreen({super.key});

  @override
  State<QuizListScreen> createState() => _QuizListScreenState();
}

class _QuizListScreenState extends State<QuizListScreen> {
  final _db = IsarDatabase.instance;

  @override
  Widget build(BuildContext context) {
    final repo = IsarQuizRepository(db: _db);
    final cascadeDeleteService = CascadeDeleteService(database: _db);
    final l10n = AppLocalizations.of(context)!;
    final questionRepo = IsarQuestionRepository(db: _db);
    final topicRepo = IsarTopicRepository(db: _db);

    return Scaffold(
      appBar: titleBar(
        context: context,
        actions: [
          IconButton(
            onPressed: () => _importPackages(),
            tooltip: l10n.importQuizzes,
            icon: const Icon(Icons.file_open_outlined),
          ),
          IconButton(
            onPressed: () => _chooseQuizzesToExport(repo),
            tooltip: l10n.exportQuizzes,
            icon: const Icon(Icons.file_download_outlined),
          ),
          IconButton(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => QuizEditForm.create(
                    repo: repo,
                    topicRepo: topicRepo,
                    questionRepo: questionRepo,
                  ),
                ),
              );
            },
            tooltip: l10n.addQuiz,
            icon: const Icon(Icons.add),
          ),
        ],
      ),
      body: ModelCardList<Quiz>(
        repo: repo,
        searchText: (quiz) => '${quiz.title} ${quiz.description}',
        filters: [
          ModelCardListFilter(label: l10n.allItems, matches: (quiz, _) => true),
          ModelCardListFilter(
            label: l10n.possibleCopiesFilter,
            matches: (quiz, all) =>
                DuplicateDetector.quizzesWithSameTitle(quiz, all).isNotEmpty,
          ),
        ],
        cardFabric: (quiz) => QuizCard.demo(
          key: ValueKey(quiz.id),
          model: quiz,
          onTap: (selectedQuiz) =>
              _editQuiz(selectedQuiz, repo, topicRepo, questionRepo),
          onDelete: (selectedQuiz) => showDeleteConfirmationDialog(
            context,
            repo,
            selectedQuiz,
            (q) => q.title,
            cascadeDelete: cascadeDeleteService.cascadeDelete,
          ),
        ),
        cardFabricWithItems: (quiz, allQuizzes) {
          final matches = DuplicateDetector.quizzesWithSameTitle(
            quiz,
            allQuizzes,
          );
          return QuizCard.demo(
            key: ValueKey(quiz.id),
            model: quiz,
            duplicateCount: matches.length,
            onCompareDuplicates: matches.isEmpty
                ? null
                : () => _compareQuiz(
                    quiz,
                    matches,
                    repo,
                    topicRepo,
                    questionRepo,
                  ),
            onTap: (selectedQuiz) =>
                _editQuiz(selectedQuiz, repo, topicRepo, questionRepo),
            onDelete: (selectedQuiz) => showDeleteConfirmationDialog(
              context,
              repo,
              selectedQuiz,
              (q) => q.title,
              cascadeDelete: cascadeDeleteService.cascadeDelete,
            ),
          );
        },
      ),
    );
  }

  Future<Quiz?> _editQuiz(
    Quiz quiz,
    IsarQuizRepository repo,
    IsarTopicRepository topicRepo,
    IsarQuestionRepository questionRepo,
  ) {
    return Navigator.push<Quiz>(
      context,
      MaterialPageRoute<Quiz>(
        builder: (context) => QuizEditForm.edit(
          model: quiz,
          repo: repo,
          topicRepo: topicRepo,
          questionRepo: questionRepo,
        ),
      ),
    );
  }

  Future<void> _compareQuiz(
    Quiz quiz,
    List<Quiz> matches,
    IsarQuizRepository repo,
    IsarTopicRepository topicRepo,
    IsarQuestionRepository questionRepo,
  ) async {
    final l10n = AppLocalizations.of(context)!;
    final other = await selectDuplicatePeer<Quiz>(
      context: context,
      title: l10n.possibleCopyBadge(matches.length),
      candidates: matches,
      labelOf: (candidate) => '${candidate.title}\n${candidate.description}',
    );
    if (other == null || !mounted) return;

    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => DuplicateComparisonScreen.quizzes(
          first: quiz,
          second: other,
          noTopics: l10n.noTopicsForComparison,
          noAttachment: l10n.noAttachment,
          onEditFirst: (current) =>
              _editQuiz(current, repo, topicRepo, questionRepo),
          onEditSecond: (current) =>
              _editQuiz(current, repo, topicRepo, questionRepo),
        ),
      ),
    );
  }

  Future<void> _chooseQuizzesToExport(IsarQuizRepository repo) async {
    final l10n = AppLocalizations.of(context)!;
    final quizzes = (await repo.readAll()).fold(
      (items) => items,
      (error) => throw error,
    );
    if (quizzes.isEmpty || !mounted) return;

    final selected = await showDialog<List<Quiz>>(
      context: context,
      builder: (context) => _ExportQuizSelectionDialog(quizzes: quizzes),
    );
    if (selected == null || selected.isEmpty || !mounted) return;

    try {
      final service = QuizTransferService(db: _db);
      QuizExportResult exportResult;
      try {
        exportResult = await service.exportQuizzes(selected);
      } on MissingMediaAttachmentsException catch (error) {
        if (!mounted) return;
        final omitMissing = await _confirmOmittingMissingMedia(
          error.attachments,
        );
        if (!omitMissing || !mounted) return;
        exportResult = await service.exportQuizzes(
          selected,
          omitMissingMedia: true,
        );
      }

      final suggestedName = selected.length == 1
          ? '${_safeFileName(selected.single.title)}.quizmaster'
          : 'quizmaster_bundle.quizmaster';
      final result = await FilePicker.saveFile(
        fileName: suggestedName,
        bytes: exportResult.bytes,
        mimeType: 'application/zip',
        dialogTitle: l10n.exportQuizzes,
      );
      if (result != null && mounted) {
        final message = exportResult.omittedMedia.isEmpty
            ? l10n.exportedQuizCount(selected.length)
            : l10n.exportedQuizCountWithMissingMedia(
                selected.length,
                exportResult.omittedMedia.length,
              );
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(message)));
      }
    } catch (error) {
      if (mounted) _showTransferError(error.toString());
    }
  }

  Future<bool> _confirmOmittingMissingMedia(
    List<MissingMediaAttachment> attachments,
  ) async {
    final l10n = AppLocalizations.of(context)!;
    return await showDialog<bool>(
          context: context,
          builder: (context) => AlertDialog(
            title: Text(l10n.missingMediaExportTitle),
            content: SizedBox(
              width: 520,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(l10n.missingMediaExportMessage),
                  const SizedBox(height: 12),
                  SizedBox(
                    height: 240,
                    child: ListView(
                      children: [
                        for (final attachment in attachments)
                          ListTile(
                            dense: true,
                            leading: Icon(switch (attachment.mediaType) {
                              QuestionMediaType.image => Icons.image_outlined,
                              QuestionMediaType.video =>
                                Icons.video_file_outlined,
                              QuestionMediaType.audio =>
                                Icons.audio_file_outlined,
                            }),
                            title: Text(attachment.questionText),
                            subtitle: Text(
                              '${_mediaTypeName(l10n, attachment.mediaType)} · '
                              '${attachment.quizTitle} › '
                              '${attachment.topicTitle} · '
                              '${attachment.fileName}',
                            ),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: Text(l10n.cancel),
              ),
              FilledButton(
                onPressed: () => Navigator.pop(context, true),
                child: Text(l10n.exportWithoutMissingMedia),
              ),
            ],
          ),
        ) ??
        false;
  }

  Future<void> _importPackages() async {
    final l10n = AppLocalizations.of(context)!;
    try {
      final files = await FilePicker.pickFiles(
        dialogTitle: l10n.importQuizzes,
        type: FileType.custom,
        allowedExtensions: const ['quizmaster'],
      );
      if (files.isEmpty || !mounted) return;

      final packageBytes = <Uint8List>[];
      for (final file in files) {
        packageBytes.add(await file.readAsBytes());
      }
      final service = QuizTransferService(db: _db);
      final previews = await service.previewPackages(
        packageBytes,
        fileNames: files.map((file) => file.name).toList(),
      );
      if (!mounted) return;

      final selectedQuizIndices = await showDialog<Map<int, Set<int>>>(
        context: context,
        builder: (context) => ImportPreviewDialog(packages: previews),
      );
      if (selectedQuizIndices == null || !mounted) return;

      final cancellationToken = QuizImportCancellationToken();
      final progressDialogClosed = showDialog<void>(
        context: context,
        barrierDismissible: false,
        builder: (dialogContext) =>
            _ImportProgressDialog(onCancel: cancellationToken.cancel),
      );
      late final QuizImportReport report;
      try {
        report = await service.importPackages(
          packageBytes,
          selectedQuizIndices: selectedQuizIndices,
          cancellationToken: cancellationToken,
        );
      } finally {
        if (mounted) Navigator.of(context).pop();
        await progressDialogClosed;
      }
      if (!mounted) return;
      final previewErrors = previews
          .where((preview) => preview.error != null)
          .map((preview) => '${preview.fileName}: ${preview.error}')
          .toList();
      final allErrors = [...previewErrors, ...report.errors];
      await showDialog<void>(
        context: context,
        builder: (context) => AlertDialog(
          title: Text(l10n.importComplete),
          content: SizedBox(
            width: 520,
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (report.cancelled) ...[
                    Text(l10n.importCancelled),
                    const SizedBox(height: 8),
                  ],
                  Text(
                    l10n.importSummary(
                      report.importedQuizCount,
                      report.skippedExactDuplicateCount,
                    ),
                  ),
                  if (report.conflicts.isNotEmpty) ...[
                    const SizedBox(height: 12),
                    Text(l10n.possibleConflicts(report.conflicts.length)),
                    const SizedBox(height: 8),
                    for (final conflict in report.conflicts)
                      ListTile(
                        dense: true,
                        leading: const Icon(Icons.content_copy),
                        title: Text(conflict.incomingName),
                        subtitle: Text(
                          '${_localizedConflictKind(l10n, conflict.kind)}: '
                          '${conflict.existingName}',
                        ),
                      ),
                  ],
                  if (allErrors.isNotEmpty) ...[
                    const SizedBox(height: 12),
                    Text(l10n.importErrors(allErrors.join('\n'))),
                  ],
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(l10n.close),
            ),
          ],
        ),
      );
    } catch (error) {
      if (mounted) _showTransferError(error.toString());
    }
  }

  String _mediaTypeName(AppLocalizations l10n, QuestionMediaType type) =>
      switch (type) {
        QuestionMediaType.image => l10n.attachImage,
        QuestionMediaType.video => l10n.attachVideo,
        QuestionMediaType.audio => l10n.attachAudio,
      };

  String _localizedConflictKind(AppLocalizations l10n, String kind) =>
      switch (kind) {
        'quiz' => l10n.quizItem,
        'topic' => l10n.topicItem,
        'question' => l10n.questionItem,
        _ => kind,
      };

  String _safeFileName(String value) {
    final safe = value
        .trim()
        .replaceAll(RegExp(r'[\\/:*?"<>|]'), '_')
        .replaceAll(RegExp(r'\s+'), '_');
    return safe.isEmpty ? 'quiz' : safe;
  }

  void _showTransferError(String error) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(AppLocalizations.of(context)!.transferError(error)),
        backgroundColor: Theme.of(context).colorScheme.error,
      ),
    );
  }
}

class _ImportProgressDialog extends StatefulWidget {
  const _ImportProgressDialog({required this.onCancel});

  final VoidCallback onCancel;

  @override
  State<_ImportProgressDialog> createState() => _ImportProgressDialogState();
}

class _ImportProgressDialogState extends State<_ImportProgressDialog> {
  var _cancelRequested = false;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return AlertDialog(
      content: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const SizedBox(
            width: 24,
            height: 24,
            child: CircularProgressIndicator(strokeWidth: 2.5),
          ),
          const SizedBox(width: 16),
          Flexible(child: Text(l10n.importInProgress)),
        ],
      ),
      actions: [
        TextButton(
          onPressed: _cancelRequested
              ? null
              : () {
                  setState(() => _cancelRequested = true);
                  widget.onCancel();
                },
          child: Text(_cancelRequested ? l10n.cancellingImport : l10n.cancel),
        ),
      ],
    );
  }
}

class _ExportQuizSelectionDialog extends StatefulWidget {
  const _ExportQuizSelectionDialog({required this.quizzes});

  final List<Quiz> quizzes;

  @override
  State<_ExportQuizSelectionDialog> createState() =>
      _ExportQuizSelectionDialogState();
}

class _ExportQuizSelectionDialogState
    extends State<_ExportQuizSelectionDialog> {
  late final Set<int> _selectedIds = widget.quizzes
      .map((quiz) => quiz.id)
      .toSet();
  final _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final query = _searchController.text.trim().toLowerCase();
    final visibleQuizzes = widget.quizzes
        .where(
          (quiz) =>
              '${quiz.title} ${quiz.description}'.toLowerCase().contains(query),
        )
        .toList();
    return AlertDialog(
      title: Text(l10n.selectQuizzesToExport),
      content: SizedBox(
        width: 460,
        height: 420,
        child: Column(
          children: [
            TextField(
              controller: _searchController,
              onChanged: (_) => setState(() {}),
              decoration: InputDecoration(
                hintText: l10n.search,
                prefixIcon: const Icon(Icons.search),
                suffixIcon: query.isEmpty
                    ? null
                    : IconButton(
                        tooltip: l10n.clearSearch,
                        onPressed: () {
                          _searchController.clear();
                          setState(() {});
                        },
                        icon: const Icon(Icons.clear),
                      ),
              ),
            ),
            const SizedBox(height: 8),
            Expanded(
              child: ListView(
                children: [
                  CheckboxListTile(
                    value: _selectedIds.length == widget.quizzes.length,
                    title: Text(l10n.selectAll),
                    controlAffinity: ListTileControlAffinity.leading,
                    onChanged: (selected) => setState(() {
                      _selectedIds
                        ..clear()
                        ..addAll(
                          selected == true
                              ? widget.quizzes.map((quiz) => quiz.id)
                              : const <int>[],
                        );
                    }),
                  ),
                  const Divider(),
                  if (visibleQuizzes.isEmpty)
                    ListTile(title: Text(l10n.noSearchResults)),
                  for (final quiz in visibleQuizzes)
                    CheckboxListTile(
                      value: _selectedIds.contains(quiz.id),
                      title: Text(quiz.title),
                      subtitle: Text(quiz.description, maxLines: 2),
                      controlAffinity: ListTileControlAffinity.leading,
                      onChanged: (selected) => setState(() {
                        if (selected == true) {
                          _selectedIds.add(quiz.id);
                        } else {
                          _selectedIds.remove(quiz.id);
                        }
                      }),
                    ),
                ],
              ),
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
          onPressed: _selectedIds.isEmpty
              ? null
              : () => Navigator.pop(
                  context,
                  widget.quizzes
                      .where((quiz) => _selectedIds.contains(quiz.id))
                      .toList(),
                ),
          child: Text(l10n.exportQuizzes),
        ),
      ],
    );
  }
}
