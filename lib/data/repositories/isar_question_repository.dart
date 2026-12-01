import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:isar_community/isar.dart';
import 'package:quiz_master/data/database/isar_database.dart';
import 'package:quiz_master/data/dtos/question_dto.dart';
import 'package:quiz_master/data/dtos/topic_dto.dart';
import 'package:quiz_master/data/storage/video_file_storage.dart';
import 'package:quiz_master/domain/models/question.dart';
import 'package:quiz_master/domain/services/duplicate_detector.dart';
import 'package:quiz_master/domain/respositories/model_repository.dart';
import 'package:result_dart/functions.dart';
import 'package:result_dart/result_dart.dart';

class IsarQuestionRepository extends ModelRepository<Question> {
  IsarQuestionRepository({required this.db, VideoFileStorage? videoStorage})
    : _videoStorage = videoStorage ?? VideoFileStorage.instance;

  final IsarDatabase db;
  final VideoFileStorage _videoStorage;

  @override
  Future<Result<Question>> create(Question model) async {
    _PreparedQuestion? prepared;
    try {
      prepared = await _prepareQuestion(model);
      final questionToSave = prepared.question;
      final result = await db.execute<Question>((isar) async {
        return isar.writeTxn(() async {
          final newId = await isar.questionDtos.put(
            QuestionDto.fromDomain(questionToSave),
          );
          return questionToSave.copy(id: newId);
        });
      });
      if (!result.isSuccess()) {
        await _tryDeletePreparedMedia(prepared);
      }
      return result;
    } catch (error) {
      await _tryDeletePreparedMedia(prepared);
      return failureOf(
        error is Exception ? error : Exception(error.toString()),
      );
    }
  }

  @override
  Future<Result<Question>> read(int id) async =>
      db.execute<Question>((isar) async {
        return isar.txn(() async {
          final dto = await isar.questionDtos.get(id);
          if (dto == null) {
            throw Exception("Question by id $id is not founded");
          }
          return dto.domain;
        });
      });

  @override
  Future<Result<List<Question>>> readAll() async =>
      db.execute<List<Question>>((isar) async {
        return isar.txn(() async {
          final dtos = await isar.questionDtos.where().findAll();
          return dtos.map((dto) => dto.domain).toList();
        });
      });

  @override
  Future<Result<Question>> update(Question model) async {
    if (model.id == 0) {
      return failureOf(Exception("Can't update not saved question"));
    }

    _PreparedQuestion? prepared;
    QuestionMedia? previousMedia;
    try {
      prepared = await _prepareQuestion(model);
      final questionToSave = prepared.question;
      final result = await db.execute<Question>((isar) async {
        return isar.writeTxn(() async {
          final existing = await isar.questionDtos.get(model.id);
          if (existing == null) {
            throw Exception('Question by id ${model.id} is not found');
          }
          previousMedia = existing.visualAttachment?.domain;
          final newId = await isar.questionDtos.put(
            QuestionDto.fromDomain(questionToSave),
          );
          return questionToSave.copy(id: newId);
        });
      });

      if (!result.isSuccess()) {
        await _tryDeletePreparedMedia(prepared);
        return result;
      }

      if (!_sameManagedMedia(previousMedia, prepared.question.media)) {
        await _tryDeleteMedia(previousMedia);
      }
      return result;
    } catch (error) {
      await _tryDeletePreparedMedia(prepared);
      return failureOf(
        error is Exception ? error : Exception(error.toString()),
      );
    }
  }

  Future<Result<bool>> mergeIfIdenticalQuestions(
    Question survivor,
    Question duplicate,
  ) async {
    if (survivor.id == duplicate.id) return successOf(false);

    try {
      if (await _questionContentKey(survivor) !=
          await _questionContentKey(duplicate)) {
        return successOf(false);
      }

      QuestionMedia? duplicateMedia;
      final result = await db.execute<bool>((isar) async {
        final survivorDto = await isar.questionDtos.get(survivor.id);
        final duplicateDto = await isar.questionDtos.get(duplicate.id);
        if (survivorDto == null || duplicateDto == null) {
          throw Exception('A question to merge no longer exists.');
        }
        duplicateMedia = duplicateDto.visualAttachment?.domain;

        final easyTopics = await isar.topicDtos
            .filter()
            .easyQuestion((question) => question.idEqualTo(duplicate.id))
            .findAll();
        final hardTopics = await isar.topicDtos
            .filter()
            .hardQuestion((question) => question.idEqualTo(duplicate.id))
            .findAll();

        return isar.writeTxn(() async {
          for (final topic in easyTopics) {
            topic.easyQuestion.value = survivorDto;
            await topic.easyQuestion.save();
          }
          for (final topic in hardTopics) {
            topic.hardQuestion.value = survivorDto;
            await topic.hardQuestion.save();
          }
          await isar.questionDtos.delete(duplicate.id);
          return true;
        });
      });

      if (result.isSuccess() && result.getOrThrow()) {
        await _tryDeleteMediaIfUnused(duplicateMedia);
      }
      return result;
    } catch (error) {
      return failureOf(
        error is Exception ? error : Exception(error.toString()),
      );
    }
  }

  Future<String> _questionContentKey(Question question) async {
    final media = question.media;
    String? mediaHash;
    if (media != null) {
      if (media.type == QuestionMediaType.image) {
        mediaHash = sha256.convert(media.imageBytes!).toString();
      } else {
        final path = await _resolveMediaPath(media);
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

  @override
  Future<Result<bool>> delete(Question model) => deleteById(model.id);

  @override
  Future<Result<bool>> deleteById(int id) async {
    QuestionMedia? deletedMedia;
    final result = await db.execute<bool>((isar) async {
      final usingTopics = await isar.topicDtos
          .filter()
          .easyQuestion((question) => question.idEqualTo(id))
          .or()
          .hardQuestion((question) => question.idEqualTo(id))
          .findAll();
      if (usingTopics.isNotEmpty) {
        final names = usingTopics.map((topic) => "'${topic.title}'").join(', ');
        throw Exception("Cannot delete question: used in topics: $names");
      }

      return isar.writeTxn(() async {
        final question = await isar.questionDtos.get(id);
        deletedMedia = question?.visualAttachment?.domain;
        return isar.questionDtos.delete(id);
      });
    });

    if (result.isSuccess() && result.getOrThrow()) {
      await _tryDeleteMedia(deletedMedia);
    }
    return result;
  }

  @override
  Future<Result<Unit>> clear() async {
    final deletedMedia = <QuestionMedia>[];
    final result = await db.execute<Unit>((isar) async {
      final topicsCount = await isar.topicDtos.where().count();
      if (topicsCount > 0) {
        throw Exception(
          "Cannot clear questions: there are $topicsCount existing topics that depend on them. Clear topics first.",
        );
      }

      return isar.writeTxn(() async {
        final questions = await isar.questionDtos.where().findAll();
        deletedMedia.addAll(
          questions
              .map((question) => question.visualAttachment?.domain)
              .whereType<QuestionMedia>(),
        );
        await isar.questionDtos.clear();
        return unit;
      });
    });

    if (result.isSuccess()) {
      for (final media in deletedMedia) {
        await _tryDeleteMedia(media);
      }
    }
    return result;
  }

  @override
  Stream<Result<List<Question>>> watch() {
    return db.executeStream<List<Question>>((isar) {
      return isar.questionDtos
          .where()
          .watch(fireImmediately: true)
          .map((dtos) => dtos.map((dto) => dto.domain).toList());
    });
  }

  Future<_PreparedQuestion> _prepareQuestion(Question question) async {
    final media = question.media;
    if (media == null || media.type == QuestionMediaType.image) {
      return _PreparedQuestion(question);
    }
    final sourcePath = media.sourcePath;
    if (sourcePath == null) return _PreparedQuestion(question);

    final fileId = switch (media.type) {
      QuestionMediaType.video => await _videoStorage.importVideo(
        sourcePath: sourcePath,
        fileName: media.fileName,
      ),
      QuestionMediaType.audio => await _videoStorage.importAudio(
        sourcePath: sourcePath,
        fileName: media.fileName,
      ),
      QuestionMediaType.image => throw StateError(
        'Image attachments do not have a managed file.',
      ),
    };
    final importedMedia = switch (media.type) {
      QuestionMediaType.video => QuestionMedia.video(
        fileName: media.fileName,
        videoFileId: fileId,
      ),
      QuestionMediaType.audio => QuestionMedia.audio(
        fileName: media.fileName,
        audioFileId: fileId,
      ),
      QuestionMediaType.image => throw StateError(
        'Image attachments do not have a managed file.',
      ),
    };
    return _PreparedQuestion(
      question.copy(mediaGenerator: () => importedMedia),
      media.type,
      fileId,
    );
  }

  Future<String> _resolveMediaPath(QuestionMedia media) => switch (media.type) {
    QuestionMediaType.image => throw StateError(
      'Image attachments are stored as bytes.',
    ),
    QuestionMediaType.video => _videoStorage.resolveVideo(media.videoFileId!),
    QuestionMediaType.audio => _videoStorage.resolveAudio(media.audioFileId!),
  };

  String? _managedMediaId(QuestionMedia? media) {
    if (media == null) return null;
    return switch (media.type) {
      QuestionMediaType.image => null,
      QuestionMediaType.video => media.videoFileId,
      QuestionMediaType.audio => media.audioFileId,
    };
  }

  bool _sameManagedMedia(QuestionMedia? first, QuestionMedia? second) {
    if (first == null || second == null || first.type != second.type) {
      return false;
    }
    if (first.type == QuestionMediaType.image) return true;
    return _managedMediaId(first) == _managedMediaId(second);
  }

  Future<void> _tryDeletePreparedMedia(_PreparedQuestion? prepared) async {
    if (prepared == null) return;
    await _tryDeleteManagedFile(
      prepared.importedMediaType,
      prepared.importedFileId,
    );
  }

  Future<void> _tryDeleteMedia(QuestionMedia? media) async {
    if (media == null) return;
    await _tryDeleteManagedFile(media.type, _managedMediaId(media));
  }

  Future<void> _tryDeleteMediaIfUnused(QuestionMedia? media) async {
    if (_managedMediaId(media) == null) return;
    final questionsResult = await readAll();
    final isUnused = questionsResult.fold(
      (questions) => !questions.any(
        (question) => _sameManagedMedia(question.media, media),
      ),
      (_) => false,
    );
    if (isUnused) await _tryDeleteMedia(media);
  }

  Future<void> _tryDeleteManagedFile(
    QuestionMediaType? type,
    String? fileId,
  ) async {
    if (type == null || fileId == null) return;
    try {
      switch (type) {
        case QuestionMediaType.image:
          return;
        case QuestionMediaType.video:
          await _videoStorage.deleteVideo(fileId);
        case QuestionMediaType.audio:
          await _videoStorage.deleteAudio(fileId);
      }
    } catch (_) {
      // A leftover managed media file is safer than failing an already saved DB update.
    }
  }
}

class _PreparedQuestion {
  const _PreparedQuestion(
    this.question, [
    this.importedMediaType,
    this.importedFileId,
  ]);

  final Question question;
  final QuestionMediaType? importedMediaType;
  final String? importedFileId;
}
