import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:crypto/crypto.dart';
import 'package:quiz_master/data/database/isar_database.dart';
import 'package:quiz_master/data/repositories/isar_question_repository.dart';
import 'package:quiz_master/data/repositories/isar_quiz_repository.dart';
import 'package:quiz_master/data/repositories/isar_topic_repository.dart';
import 'package:quiz_master/data/storage/video_file_storage.dart';
import 'package:quiz_master/data/transfer/quiz_package_codec.dart';
import 'package:quiz_master/domain/models/question.dart';
import 'package:quiz_master/domain/models/quiz.dart';
import 'package:quiz_master/domain/models/quiz_soundtrack.dart';
import 'package:quiz_master/domain/models/topic.dart';
import 'package:quiz_master/domain/services/duplicate_detector.dart';
import 'package:result_dart/result_dart.dart';

class MissingMediaAttachment {
  const MissingMediaAttachment({
    required this.mediaType,
    required this.quizTitle,
    required this.topicTitle,
    required this.questionText,
    required this.fileName,
    required this.reference,
  });

  final QuestionMediaType mediaType;
  final String quizTitle;
  final String topicTitle;
  final String questionText;
  final String fileName;
  final String reference;
}

class MissingMediaAttachmentsException implements Exception {
  const MissingMediaAttachmentsException(this.attachments);

  final List<MissingMediaAttachment> attachments;

  @override
  String toString() => 'Missing ${attachments.length} media attachment(s).';
}

class QuizExportResult {
  const QuizExportResult({required this.bytes, required this.omittedMedia});

  final Uint8List bytes;
  final List<MissingMediaAttachment> omittedMedia;
}

class QuizImportConflict {
  const QuizImportConflict({
    required this.kind,
    required this.incomingName,
    required this.existingName,
  });

  final String kind;
  final String incomingName;
  final String existingName;
}

class QuizImportReport {
  const QuizImportReport({
    required this.importedQuizCount,
    required this.skippedExactDuplicateCount,
    required this.conflicts,
    required this.errors,
    this.cancelled = false,
  });

  final int importedQuizCount;
  final int skippedExactDuplicateCount;
  final List<QuizImportConflict> conflicts;
  final List<String> errors;
  final bool cancelled;
}

class QuizImportCancellationToken {
  bool _isCancelled = false;

  bool get isCancelled => _isCancelled;

  void cancel() => _isCancelled = true;

  void throwIfCancelled() {
    if (_isCancelled) throw const _QuizImportCancelledException();
  }
}

class _QuizImportCancelledException implements Exception {
  const _QuizImportCancelledException();
}

class QuizPackagePreview {
  const QuizPackagePreview({
    required this.packageIndex,
    required this.fileName,
    required this.quizzes,
    this.error,
  });

  final int packageIndex;
  final String fileName;
  final List<QuizImportPreview> quizzes;
  final String? error;
}

class QuizImportPreview {
  const QuizImportPreview({
    required this.packageIndex,
    required this.quizIndex,
    required this.title,
    required this.description,
    required this.topics,
    required this.conflicts,
  });

  final int packageIndex;
  final int quizIndex;
  final String title;
  final String description;
  final List<QuizImportTopicPreview> topics;
  final List<QuizImportConflict> conflicts;

  int get questionCount => topics.length * 2;
  int get imageCount => topics.fold(0, (n, topic) => n + topic.imageCount);
  int get videoCount => topics.fold(0, (n, topic) => n + topic.videoCount);
  int get audioCount => topics.fold(0, (n, topic) => n + topic.audioCount);
}

class QuizImportTopicPreview {
  const QuizImportTopicPreview({
    required this.title,
    required this.description,
    required this.easyQuestion,
    required this.hardQuestion,
  });

  final String title;
  final String description;
  final QuizImportQuestionPreview easyQuestion;
  final QuizImportQuestionPreview hardQuestion;

  int get imageCount => [
    easyQuestion,
    hardQuestion,
  ].where((question) => question.mediaType == QuestionMediaType.image).length;
  int get videoCount => [
    easyQuestion,
    hardQuestion,
  ].where((question) => question.mediaType == QuestionMediaType.video).length;
  int get audioCount => [
    easyQuestion,
    hardQuestion,
  ].where((question) => question.mediaType == QuestionMediaType.audio).length;
}

class QuizImportQuestionPreview {
  const QuizImportQuestionPreview({
    required this.text,
    required this.answer,
    required this.mediaType,
    required this.mediaFileName,
  });

  final String text;
  final String answer;
  final QuestionMediaType? mediaType;
  final String? mediaFileName;
}

class QuizTransferService {
  QuizTransferService({
    required this.db,
    QuizPackageCodec? codec,
    VideoFileStorage? videoStorage,
  }) : codec = codec ?? QuizPackageCodec(videoStorage: videoStorage),
       videoStorage = videoStorage ?? VideoFileStorage.instance,
       quizRepository = IsarQuizRepository(db: db, videoStorage: videoStorage),
       topicRepository = IsarTopicRepository(db: db),
       questionRepository = IsarQuestionRepository(
         db: db,
         videoStorage: videoStorage,
       );

  final IsarDatabase db;
  final QuizPackageCodec codec;
  final VideoFileStorage videoStorage;
  final IsarQuizRepository quizRepository;
  final IsarTopicRepository topicRepository;
  final IsarQuestionRepository questionRepository;

  Future<List<QuizPackagePreview>> previewPackages(
    List<Uint8List> packageBytes, {
    List<String>? fileNames,
  }) async {
    final existingQuizzes = _unwrap(await quizRepository.readAll());
    final existingTopics = _unwrap(await topicRepository.readAll());
    final existingQuestions = _unwrap(await questionRepository.readAll());
    final incoming = <_IncomingQuizPreviewDraft>[];
    final errors = <int, String>{};

    for (
      var packageIndex = 0;
      packageIndex < packageBytes.length;
      packageIndex++
    ) {
      DecodedQuizPackage? decoded;
      try {
        decoded = await codec.decode(packageBytes[packageIndex]);
        for (
          var quizIndex = 0;
          quizIndex < decoded.quizzes.length;
          quizIndex++
        ) {
          final quiz = decoded.quizzes[quizIndex];
          incoming.add(
            _IncomingQuizPreviewDraft(
              packageIndex: packageIndex,
              quizIndex: quizIndex,
              title: quiz.title,
              description: quiz.description,
              topics: [
                for (final topic in quiz.topics)
                  QuizImportTopicPreview(
                    title: topic.title,
                    description: topic.description,
                    easyQuestion: _questionPreview(topic.easyQuestion),
                    hardQuestion: _questionPreview(topic.hardQuestion),
                  ),
              ],
            ),
          );
        }
      } catch (error) {
        errors[packageIndex] = error.toString();
      } finally {
        await decoded?.dispose();
      }
    }

    final incomingTopics = incoming.expand((entry) => entry.topics);
    final incomingQuestions = incomingTopics.expand(
      (topic) => [topic.easyQuestion, topic.hardQuestion],
    );
    final conflictsByQuiz = <(int, int), List<QuizImportConflict>>{};
    for (final entry in incoming) {
      final conflicts = <QuizImportConflict>[];
      final seen = <String>{};
      for (final existing in existingQuizzes) {
        if (normalizeDuplicateKey(existing.title) ==
            normalizeDuplicateKey(entry.title)) {
          _addConflict('quiz', entry.title, existing.title, conflicts, seen);
        }
      }
      for (final other in incoming) {
        if (!identical(other, entry) &&
            normalizeDuplicateKey(other.title) ==
                normalizeDuplicateKey(entry.title)) {
          _addConflict('quiz', entry.title, other.title, conflicts, seen);
        }
      }

      for (final topic in entry.topics) {
        for (final existing in existingTopics) {
          if (normalizeDuplicateKey(existing.title) ==
              normalizeDuplicateKey(topic.title)) {
            _addConflict('topic', topic.title, existing.title, conflicts, seen);
          }
        }
        for (final other in incomingTopics) {
          if (!identical(other, topic) &&
              normalizeDuplicateKey(other.title) ==
                  normalizeDuplicateKey(topic.title)) {
            _addConflict('topic', topic.title, other.title, conflicts, seen);
          }
        }

        for (final question in [topic.easyQuestion, topic.hardQuestion]) {
          for (final existing in existingQuestions) {
            if (normalizeDuplicateKey(existing.text) ==
                normalizeDuplicateKey(question.text)) {
              _addConflict(
                'question',
                question.text,
                existing.text,
                conflicts,
                seen,
              );
            }
          }
          for (final other in incomingQuestions) {
            if (!identical(other, question) &&
                normalizeDuplicateKey(other.text) ==
                    normalizeDuplicateKey(question.text)) {
              _addConflict(
                'question',
                question.text,
                other.text,
                conflicts,
                seen,
              );
            }
          }
        }
      }
      conflictsByQuiz[(entry.packageIndex, entry.quizIndex)] =
          List.unmodifiable(conflicts);
    }

    final previewsByPackage = <int, List<QuizImportPreview>>{};
    for (final entry in incoming) {
      previewsByPackage
          .putIfAbsent(entry.packageIndex, () => [])
          .add(
            QuizImportPreview(
              packageIndex: entry.packageIndex,
              quizIndex: entry.quizIndex,
              title: entry.title,
              description: entry.description,
              topics: List.unmodifiable(entry.topics),
              conflicts:
                  conflictsByQuiz[(entry.packageIndex, entry.quizIndex)]!,
            ),
          );
    }

    return List.unmodifiable([
      for (var index = 0; index < packageBytes.length; index++)
        QuizPackagePreview(
          packageIndex: index,
          fileName: fileNames != null && index < fileNames.length
              ? fileNames[index]
              : 'Package ${index + 1}',
          quizzes: List.unmodifiable(previewsByPackage[index] ?? const []),
          error: errors[index],
        ),
    ]);
  }

  QuizImportQuestionPreview _questionPreview(Question question) =>
      QuizImportQuestionPreview(
        text: question.text,
        answer: question.answer,
        mediaType: question.media?.type,
        mediaFileName: question.media?.fileName,
      );

  Future<QuizExportResult> exportQuizzes(
    List<Quiz> quizzes, {
    bool omitMissingMedia = false,
  }) async {
    final missingMedia = await _findMissingMedia(quizzes);
    if (missingMedia.isNotEmpty && !omitMissingMedia) {
      throw MissingMediaAttachmentsException(missingMedia);
    }

    final bytes = await codec.encode(
      quizzes,
      omittedMediaReferences: {
        for (final media in missingMedia) media.reference,
      },
    );
    return QuizExportResult(bytes: bytes, omittedMedia: missingMedia);
  }

  Future<List<MissingMediaAttachment>> _findMissingMedia(
    List<Quiz> quizzes,
  ) async {
    final missing = <MissingMediaAttachment>[];
    for (final quiz in quizzes) {
      for (final soundtrack in [
        quiz.startSoundtrack,
        quiz.questionSoundtrack,
        quiz.winnerSoundtrack,
        quiz.drawSoundtrack,
        quiz.backgroundSoundtrack,
      ]) {
        if (soundtrack == null) continue;
        final pattern = soundtrack.pattern;
        if (pattern != null) {
          for (final sample in pattern.samples.values) {
            final reference = sample.sourcePath ?? sample.fileId ?? '';
            var exists = false;
            try {
              final path =
                  sample.sourcePath ??
                  await videoStorage.resolveAudio(sample.fileId!);
              exists = await File(path).exists();
            } on FileSystemException {
              exists = false;
            } on FormatException {
              exists = false;
            }
            if (!exists) {
              missing.add(
                MissingMediaAttachment(
                  mediaType: QuestionMediaType.audio,
                  quizTitle: quiz.title,
                  topicTitle: 'Pattern sample',
                  questionText: sample.fileName,
                  fileName: sample.fileName,
                  reference: reference,
                ),
              );
            }
          }
          continue;
        }
        final reference = soundtrack.sourcePath ?? soundtrack.fileId ?? '';
        var exists = false;
        try {
          final path =
              soundtrack.sourcePath ??
              await videoStorage.resolveAudio(soundtrack.fileId!);
          exists = await File(path).exists();
        } on FileSystemException {
          exists = false;
        } on FormatException {
          exists = false;
        }
        if (!exists) {
          missing.add(
            MissingMediaAttachment(
              mediaType: QuestionMediaType.audio,
              quizTitle: quiz.title,
              topicTitle: 'Soundtrack',
              questionText: soundtrack.fileName,
              fileName: soundtrack.fileName,
              reference: reference,
            ),
          );
        }
      }
      for (final topic in quiz.topics) {
        for (final question in [topic.easyQuestion, topic.hardQuestion]) {
          final media = question.media;
          if (media == null || media.type == QuestionMediaType.image) continue;
          final reference =
              media.sourcePath ?? media.videoFileId ?? media.audioFileId ?? '';
          var exists = false;
          try {
            final path =
                media.sourcePath ??
                switch (media.type) {
                  QuestionMediaType.image => throw StateError(
                    'Image attachments are stored as bytes.',
                  ),
                  QuestionMediaType.video => await videoStorage.resolveVideo(
                    media.videoFileId!,
                  ),
                  QuestionMediaType.audio => await videoStorage.resolveAudio(
                    media.audioFileId!,
                  ),
                };
            exists = await File(path).exists();
          } on FileSystemException {
            exists = false;
          } on FormatException {
            exists = false;
          }
          if (!exists) {
            missing.add(
              MissingMediaAttachment(
                mediaType: media.type,
                quizTitle: quiz.title,
                topicTitle: topic.title,
                questionText: question.text,
                fileName: media.fileName,
                reference: reference,
              ),
            );
          }
        }
      }
    }
    return missing;
  }

  Future<QuizImportReport> importPackages(
    List<Uint8List> packageBytes, {
    Map<int, Set<int>>? selectedQuizIndices,
    QuizImportCancellationToken? cancellationToken,
    void Function(int packageIndex, int completed, int total)? onProgress,
  }) async {
    var importedQuizCount = 0;
    var skippedExactDuplicateCount = 0;
    var cancelled = false;
    final conflicts = <QuizImportConflict>[];
    final errors = <String>[];

    for (var index = 0; index < packageBytes.length; index++) {
      if (cancellationToken?.isCancelled ?? false) {
        cancelled = true;
        break;
      }
      if (selectedQuizIndices != null &&
          (selectedQuizIndices[index]?.isEmpty ?? true)) {
        continue;
      }
      DecodedQuizPackage? decoded;
      try {
        decoded = await codec.decode(packageBytes[index]);
        cancellationToken?.throwIfCancelled();
        final selected = selectedQuizIndices?[index];
        final quizzes = selected == null
            ? decoded.quizzes
            : [
                for (
                  var quizIndex = 0;
                  quizIndex < decoded.quizzes.length;
                  quizIndex++
                )
                  if (selected.contains(quizIndex)) decoded.quizzes[quizIndex],
              ];
        final invalidIndices = selected?.where(
          (quizIndex) => quizIndex < 0 || quizIndex >= decoded!.quizzes.length,
        );
        if (invalidIndices != null && invalidIndices.isNotEmpty) {
          errors.add(
            'Package ${index + 1}: selected quiz index is out of range.',
          );
          continue;
        }
        final result = await _importPackage(
          quizzes,
          conflicts,
          cancellationToken: cancellationToken,
          onProgress: onProgress == null
              ? null
              : (completed, total) => onProgress(index, completed, total),
        );
        importedQuizCount += result.imported;
        skippedExactDuplicateCount += result.skipped;
      } on _QuizImportCancelledException {
        cancelled = true;
        break;
      } catch (error) {
        errors.add('Package ${index + 1}: $error');
      } finally {
        await decoded?.dispose();
      }
    }

    return QuizImportReport(
      importedQuizCount: importedQuizCount,
      skippedExactDuplicateCount: skippedExactDuplicateCount,
      conflicts: List.unmodifiable(conflicts),
      errors: List.unmodifiable(errors),
      cancelled: cancelled,
    );
  }

  Future<({int imported, int skipped})> _importPackage(
    List<Quiz> incomingQuizzes,
    List<QuizImportConflict> conflicts, {
    QuizImportCancellationToken? cancellationToken,
    void Function(int completed, int total)? onProgress,
  }) async {
    final existingQuizzes = _unwrap(await quizRepository.readAll());
    final existingTopics = _unwrap(await topicRepository.readAll());
    final existingQuestions = _unwrap(await questionRepository.readAll());

    final questionByContent = <String, Question>{};
    for (final question in existingQuestions) {
      questionByContent.putIfAbsent(
        await _questionKey(question),
        () => question,
      );
    }
    final topicByContent = <String, Topic>{};
    for (final topic in existingTopics) {
      topicByContent.putIfAbsent(await _topicKey(topic), () => topic);
    }
    final quizKeys = <String>{};
    for (final quiz in existingQuizzes) {
      quizKeys.add(await _quizKey(quiz));
    }

    final createdQuestions = <Question>[];
    final createdTopics = <Topic>[];
    final createdQuizzes = <Quiz>[];
    var imported = 0;
    var skipped = 0;
    final seenConflictKeys = <String>{};

    try {
      var completed = 0;
      for (final incomingQuiz in incomingQuizzes) {
        cancellationToken?.throwIfCancelled();
        final quizKey = await _quizKey(incomingQuiz);
        if (quizKeys.contains(quizKey)) {
          skipped++;
          completed++;
          onProgress?.call(completed, incomingQuizzes.length);
          cancellationToken?.throwIfCancelled();
          continue;
        }
        _recordQuizTitleConflicts(
          incomingQuiz,
          [...existingQuizzes, ...createdQuizzes],
          conflicts,
          seenConflictKeys,
        );

        final importedTopics = <Topic>{};
        for (final incomingTopic in incomingQuiz.topics) {
          final easyQuestion = await _findOrCreateQuestion(
            incomingTopic.easyQuestion,
            questionByContent,
            createdQuestions,
            [...existingQuestions, ...createdQuestions],
            conflicts,
            seenConflictKeys,
          );
          final hardQuestion = await _findOrCreateQuestion(
            incomingTopic.hardQuestion,
            questionByContent,
            createdQuestions,
            [...existingQuestions, ...createdQuestions],
            conflicts,
            seenConflictKeys,
          );
          final resolvedTopic = incomingTopic.copy(
            id: 0,
            easyQuestion: easyQuestion,
            hardQuestion: hardQuestion,
          );
          final topicKey = await _topicKey(resolvedTopic);
          final existingTopic = topicByContent[topicKey];
          late final Topic savedTopic;
          if (existingTopic == null) {
            _recordTopicTitleConflicts(
              resolvedTopic,
              [...existingTopics, ...createdTopics],
              conflicts,
              seenConflictKeys,
            );
            savedTopic = _unwrap(await topicRepository.create(resolvedTopic));
            createdTopics.add(savedTopic);
            topicByContent[topicKey] = savedTopic;
          } else {
            savedTopic = existingTopic;
          }
          importedTopics.add(savedTopic);
        }

        final quizToSave = incomingQuiz.copy(id: 0, topics: importedTopics);
        final savedQuiz = _unwrap(await quizRepository.create(quizToSave));
        createdQuizzes.add(savedQuiz);
        quizKeys.add(quizKey);
        imported++;
        completed++;
        onProgress?.call(completed, incomingQuizzes.length);
        cancellationToken?.throwIfCancelled();
      }
    } catch (_) {
      for (final quiz in createdQuizzes.reversed) {
        await quizRepository.delete(quiz);
      }
      for (final topic in createdTopics.reversed) {
        await topicRepository.delete(topic);
      }
      for (final question in createdQuestions.reversed) {
        await questionRepository.delete(question);
      }
      rethrow;
    }

    return (imported: imported, skipped: skipped);
  }

  Future<Question> _findOrCreateQuestion(
    Question incoming,
    Map<String, Question> questionByContent,
    List<Question> createdQuestions,
    List<Question> allCandidates,
    List<QuizImportConflict> conflicts,
    Set<String> seenConflictKeys,
  ) async {
    final key = await _questionKey(incoming);
    final existing = questionByContent[key];
    if (existing != null) return existing;

    _recordQuestionTextConflicts(
      incoming,
      allCandidates,
      conflicts,
      seenConflictKeys,
    );
    final savedQuestion = _unwrap(await questionRepository.create(incoming));
    createdQuestions.add(savedQuestion);
    questionByContent[key] = savedQuestion;
    return savedQuestion;
  }

  void _recordQuizTitleConflicts(
    Quiz incoming,
    Iterable<Quiz> existing,
    List<QuizImportConflict> conflicts,
    Set<String> seen,
  ) {
    for (final item in existing) {
      if (normalizeDuplicateKey(item.title) !=
          normalizeDuplicateKey(incoming.title)) {
        continue;
      }
      _addConflict('quiz', incoming.title, item.title, conflicts, seen);
    }
  }

  void _recordTopicTitleConflicts(
    Topic incoming,
    Iterable<Topic> existing,
    List<QuizImportConflict> conflicts,
    Set<String> seen,
  ) {
    for (final item in existing) {
      if (normalizeDuplicateKey(item.title) !=
          normalizeDuplicateKey(incoming.title)) {
        continue;
      }
      _addConflict('topic', incoming.title, item.title, conflicts, seen);
    }
  }

  void _recordQuestionTextConflicts(
    Question incoming,
    Iterable<Question> existing,
    List<QuizImportConflict> conflicts,
    Set<String> seen,
  ) {
    for (final item in existing) {
      if (normalizeDuplicateKey(item.text) !=
          normalizeDuplicateKey(incoming.text)) {
        continue;
      }
      _addConflict('question', incoming.text, item.text, conflicts, seen);
    }
  }

  void _addConflict(
    String kind,
    String incomingName,
    String existingName,
    List<QuizImportConflict> conflicts,
    Set<String> seen,
  ) {
    final key =
        '$kind\u0000${normalizeDuplicateKey(incomingName)}\u0000'
        '${normalizeDuplicateKey(existingName)}';
    if (seen.add(key)) {
      conflicts.add(
        QuizImportConflict(
          kind: kind,
          incomingName: incomingName,
          existingName: existingName,
        ),
      );
    }
  }

  Future<String> _questionKey(Question question) async {
    final media = question.media;
    String? mediaHash;
    if (media != null) {
      if (media.type == QuestionMediaType.image) {
        mediaHash = sha256.convert(media.imageBytes!).toString();
      } else {
        final path =
            media.sourcePath ??
            switch (media.type) {
              QuestionMediaType.image => throw StateError(
                'Image attachments are stored as bytes.',
              ),
              QuestionMediaType.video => await videoStorage.resolveVideo(
                media.videoFileId!,
              ),
              QuestionMediaType.audio => await videoStorage.resolveAudio(
                media.audioFileId!,
              ),
            };
        mediaHash = (await sha256.bind(File(path).openRead()).first).toString();
      }
    }
    return sha256
        .convert(
          utf8.encode(
            jsonEncode([
              normalizeDuplicateKey(question.text),
              normalizeDuplicateKey(question.answer),
              media?.type.name,
              mediaHash,
            ]),
          ),
        )
        .toString();
  }

  Future<String> _topicKey(Topic topic) async {
    final easyKey = await _questionKey(topic.easyQuestion);
    final hardKey = await _questionKey(topic.hardQuestion);
    return sha256
        .convert(
          utf8.encode(
            jsonEncode([
              normalizeDuplicateKey(topic.title),
              normalizeDuplicateKey(topic.description),
              easyKey,
              hardKey,
            ]),
          ),
        )
        .toString();
  }

  Future<String?> _soundtrackKey(QuizSoundtrack? soundtrack) async {
    if (soundtrack == null) return null;
    final pattern = soundtrack.pattern;
    if (pattern != null) {
      final sampleHashes = <String, String>{};
      for (final entry in pattern.samples.entries) {
        final path =
            entry.value.sourcePath ??
            await videoStorage.resolveAudio(entry.value.fileId!);
        sampleHashes[entry.key] =
            (await sha256.bind(File(path).openRead()).first).toString();
      }
      return sha256
          .convert(utf8.encode(jsonEncode([pattern.source, sampleHashes])))
          .toString();
    }
    final path =
        soundtrack.sourcePath ??
        await videoStorage.resolveAudio(soundtrack.fileId!);
    return (await sha256.bind(File(path).openRead()).first).toString();
  }

  Future<String> _quizKey(Quiz quiz) async {
    final topicKeys = <String>[];
    for (final topic in quiz.topics) {
      topicKeys.add(await _topicKey(topic));
    }
    topicKeys.sort();
    return sha256
        .convert(
          utf8.encode(
            jsonEncode([
              normalizeDuplicateKey(quiz.title),
              normalizeDuplicateKey(quiz.description),
              await _soundtrackKey(quiz.startSoundtrack),
              await _soundtrackKey(quiz.questionSoundtrack),
              await _soundtrackKey(quiz.winnerSoundtrack),
              await _soundtrackKey(quiz.drawSoundtrack),
              await _soundtrackKey(quiz.backgroundSoundtrack),
              quiz.backgroundMusicVolumePercent,
              topicKeys,
            ]),
          ),
        )
        .toString();
  }

  T _unwrap<T extends Object>(Result<T> result) =>
      result.fold<T>((value) => value, (error) => throw error);
}

class _IncomingQuizPreviewDraft {
  const _IncomingQuizPreviewDraft({
    required this.packageIndex,
    required this.quizIndex,
    required this.title,
    required this.description,
    required this.topics,
  });

  final int packageIndex;
  final int quizIndex;
  final String title;
  final String description;
  final List<QuizImportTopicPreview> topics;
}
