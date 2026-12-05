import 'dart:io';

import 'package:quiz_master/data/storage/video_file_storage.dart';
import 'package:quiz_master/domain/models/question.dart';
import 'package:quiz_master/domain/models/quiz.dart';
import 'package:quiz_master/domain/models/quiz_soundtrack.dart';
import 'package:quiz_master/domain/models/topic.dart';

enum QuizPreflightIssueType {
  noTopics,
  emptyTopic,
  emptyQuestion,
  duplicateQuestion,
  missingMedia,
  invalidPattern,
}

enum QuizQuestionDifficulty { easy, hard }

enum QuizMediaKind { audio, video }

class QuizQuestionLocation {
  const QuizQuestionLocation({
    required this.topicTitle,
    required this.difficulty,
  });

  final String topicTitle;
  final QuizQuestionDifficulty difficulty;
}

class QuizPreflightIssue {
  const QuizPreflightIssue({
    required this.type,
    this.topicTitle,
    this.difficulty,
    this.questionText,
    this.locations = const [],
    this.fileName,
    this.mediaLocation,
    this.questionLocation,
  });

  final QuizPreflightIssueType type;
  final String? topicTitle;
  final QuizQuestionDifficulty? difficulty;
  final String? questionText;
  final List<QuizQuestionLocation> locations;
  final String? fileName;
  final String? mediaLocation;
  final QuizQuestionLocation? questionLocation;
}

class QuizPreflightReport {
  const QuizPreflightReport(this.issues);

  final List<QuizPreflightIssue> issues;
  bool get hasWarnings => issues.isNotEmpty;
}

/// Checks likely content problems before the host configures and starts a game.
class QuizPreflightChecker {
  QuizPreflightChecker({
    VideoFileStorage? storage,
    Future<bool> Function(QuizMediaKind kind, String fileId)? mediaExists,
  }) : _storage = storage ?? VideoFileStorage.instance,
       _mediaExistsOverride = mediaExists;

  final VideoFileStorage _storage;
  final Future<bool> Function(QuizMediaKind kind, String fileId)?
  _mediaExistsOverride;

  Future<QuizPreflightReport> check(Quiz quiz) async {
    final issues = <QuizPreflightIssue>[];
    if (quiz.topics.isEmpty) {
      issues.add(
        const QuizPreflightIssue(type: QuizPreflightIssueType.noTopics),
      );
    }

    final questionsByText = <String, List<QuizQuestionLocation>>{};
    final originalQuestionText = <String, String>{};
    for (final topic
        in quiz.topics.toList()..sort(
          (a, b) => a.title.toLowerCase().compareTo(b.title.toLowerCase()),
        )) {
      final title = topic.title.trim();
      final easyText = topic.easyQuestion.text.trim();
      final hardText = topic.hardQuestion.text.trim();
      if (title.isEmpty || (easyText.isEmpty && hardText.isEmpty)) {
        issues.add(
          QuizPreflightIssue(
            type: QuizPreflightIssueType.emptyTopic,
            topicTitle: title,
          ),
        );
      }
      await _checkQuestion(
        topic: topic,
        question: topic.easyQuestion,
        difficulty: QuizQuestionDifficulty.easy,
        issues: issues,
        questionsByText: questionsByText,
        originalQuestionText: originalQuestionText,
      );
      await _checkQuestion(
        topic: topic,
        question: topic.hardQuestion,
        difficulty: QuizQuestionDifficulty.hard,
        issues: issues,
        questionsByText: questionsByText,
        originalQuestionText: originalQuestionText,
      );
    }

    for (final entry in questionsByText.entries) {
      if (entry.value.length < 2) continue;
      issues.add(
        QuizPreflightIssue(
          type: QuizPreflightIssueType.duplicateQuestion,
          questionText: originalQuestionText[entry.key] ?? entry.key,
          locations: List.unmodifiable(entry.value),
        ),
      );
    }

    for (final entry in <(String, QuizSoundtrack?)>[
      ('start', quiz.startSoundtrack),
      ('question', quiz.questionSoundtrack),
      ('winner', quiz.winnerSoundtrack),
      ('draw', quiz.drawSoundtrack),
      ('background', quiz.backgroundSoundtrack),
    ]) {
      final (slot, soundtrack) = entry;
      if (soundtrack != null) {
        await _checkSoundtrack(soundtrack, slot, issues);
      }
    }

    return QuizPreflightReport(List.unmodifiable(issues));
  }

  Future<void> _checkQuestion({
    required Topic topic,
    required Question question,
    required QuizQuestionDifficulty difficulty,
    required List<QuizPreflightIssue> issues,
    required Map<String, List<QuizQuestionLocation>> questionsByText,
    required Map<String, String> originalQuestionText,
  }) async {
    final location = QuizQuestionLocation(
      topicTitle: topic.title.trim(),
      difficulty: difficulty,
    );
    final normalizedText = question.text.trim().toLowerCase().replaceAll(
      RegExp(r'\s+'),
      ' ',
    );
    if (normalizedText.isEmpty) {
      issues.add(
        QuizPreflightIssue(
          type: QuizPreflightIssueType.emptyQuestion,
          topicTitle: topic.title.trim(),
          difficulty: difficulty,
        ),
      );
    } else {
      originalQuestionText.putIfAbsent(
        normalizedText,
        () => question.text.trim(),
      );
      questionsByText.putIfAbsent(normalizedText, () => []).add(location);
    }

    final media = question.media;
    if (media == null) return;
    final exists = switch (media.type) {
      QuestionMediaType.image => media.imageBytes?.isNotEmpty == true,
      QuestionMediaType.video => await _exists(
        QuizMediaKind.video,
        media.videoFileId,
        media.sourcePath,
      ),
      QuestionMediaType.audio => await _exists(
        QuizMediaKind.audio,
        media.audioFileId,
        media.sourcePath,
      ),
    };
    if (!exists) {
      issues.add(
        QuizPreflightIssue(
          type: QuizPreflightIssueType.missingMedia,
          fileName: media.fileName,
          questionLocation: location,
        ),
      );
    }
  }

  Future<void> _checkSoundtrack(
    QuizSoundtrack soundtrack,
    String slot,
    List<QuizPreflightIssue> issues,
  ) async {
    final pattern = soundtrack.pattern;
    if (pattern != null) {
      try {
        pattern.validatedPattern;
      } on Object {
        issues.add(
          QuizPreflightIssue(
            type: QuizPreflightIssueType.invalidPattern,
            fileName: soundtrack.fileName,
            mediaLocation: slot,
          ),
        );
        return;
      }
      for (final sample in pattern.samples.values) {
        if (!await _exists(
          QuizMediaKind.audio,
          sample.fileId,
          sample.sourcePath,
        )) {
          issues.add(
            QuizPreflightIssue(
              type: QuizPreflightIssueType.missingMedia,
              fileName: sample.fileName,
              mediaLocation: slot,
            ),
          );
        }
      }
      return;
    }
    if (!await _exists(
      QuizMediaKind.audio,
      soundtrack.fileId,
      soundtrack.sourcePath,
    )) {
      issues.add(
        QuizPreflightIssue(
          type: QuizPreflightIssueType.missingMedia,
          fileName: soundtrack.fileName,
          mediaLocation: slot,
        ),
      );
    }
  }

  Future<bool> _exists(
    QuizMediaKind kind,
    String? fileId,
    String? sourcePath,
  ) async {
    if (sourcePath != null) {
      try {
        return await File(sourcePath).exists();
      } on Object {
        return false;
      }
    }
    if (fileId == null) return false;
    if (_mediaExistsOverride != null) {
      return _mediaExistsOverride(kind, fileId);
    }
    try {
      if (kind == QuizMediaKind.video) {
        await _storage.resolveVideo(fileId);
      } else {
        await _storage.resolveAudio(fileId);
      }
      return true;
    } on Object {
      return false;
    }
  }
}
