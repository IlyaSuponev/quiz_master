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
        await _tryDeleteVideo(prepared.importedVideoId);
      }
      return result;
    } catch (error) {
      await _tryDeleteVideo(prepared?.importedVideoId);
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
    String? previousVideoId;
    try {
      prepared = await _prepareQuestion(model);
      final questionToSave = prepared.question;
      final result = await db.execute<Question>((isar) async {
        return isar.writeTxn(() async {
          final existing = await isar.questionDtos.get(model.id);
          if (existing == null) {
            throw Exception('Question by id ${model.id} is not found');
          }
          previousVideoId = existing.visualAttachment?.videoFileId;
          final newId = await isar.questionDtos.put(
            QuestionDto.fromDomain(questionToSave),
          );
          return questionToSave.copy(id: newId);
        });
      });

      if (!result.isSuccess()) {
        await _tryDeleteVideo(prepared.importedVideoId);
        return result;
      }

      if (previousVideoId != prepared.question.media?.videoFileId) {
        await _tryDeleteVideo(previousVideoId);
      }
      return result;
    } catch (error) {
      await _tryDeleteVideo(prepared?.importedVideoId);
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

      String? duplicateVideoId;
      final result = await db.execute<bool>((isar) async {
        final survivorDto = await isar.questionDtos.get(survivor.id);
        final duplicateDto = await isar.questionDtos.get(duplicate.id);
        if (survivorDto == null || duplicateDto == null) {
          throw Exception('A question to merge no longer exists.');
        }
        duplicateVideoId = duplicateDto.visualAttachment?.videoFileId;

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

      if (result.isSuccess() &&
          result.getOrThrow() &&
          duplicateVideoId != null) {
        final questionsResult = await readAll();
        final isUnused = questionsResult.fold(
          (questions) => !questions.any(
            (question) => question.media?.videoFileId == duplicateVideoId,
          ),
          (_) => false,
        );
        if (isUnused) await _tryDeleteVideo(duplicateVideoId);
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
        final path =
            media.sourcePath ??
            await _videoStorage.resolveVideo(media.videoFileId!);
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
    String? deletedVideoId;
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
        deletedVideoId = question?.visualAttachment?.videoFileId;
        return isar.questionDtos.delete(id);
      });
    });

    if (result.isSuccess() && result.getOrThrow()) {
      await _tryDeleteVideo(deletedVideoId);
    }
    return result;
  }

  @override
  Future<Result<Unit>> clear() async {
    final videoIds = <String>[];
    final result = await db.execute<Unit>((isar) async {
      final topicsCount = await isar.topicDtos.where().count();
      if (topicsCount > 0) {
        throw Exception(
          "Cannot clear questions: there are $topicsCount existing topics that depend on them. Clear topics first.",
        );
      }

      return isar.writeTxn(() async {
        final questions = await isar.questionDtos.where().findAll();
        videoIds.addAll(
          questions
              .map((question) => question.visualAttachment?.videoFileId)
              .whereType<String>(),
        );
        await isar.questionDtos.clear();
        return unit;
      });
    });

    if (result.isSuccess()) {
      for (final videoId in videoIds) {
        await _tryDeleteVideo(videoId);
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
    if (media?.type != QuestionMediaType.video || media!.sourcePath == null) {
      return _PreparedQuestion(question, null);
    }

    final videoId = await _videoStorage.importVideo(
      sourcePath: media.sourcePath!,
      fileName: media.fileName,
    );
    final importedMedia = QuestionMedia.video(
      fileName: media.fileName,
      videoFileId: videoId,
    );
    return _PreparedQuestion(
      question.copy(mediaGenerator: () => importedMedia),
      videoId,
    );
  }

  Future<void> _tryDeleteVideo(String? videoId) async {
    if (videoId == null) return;
    try {
      await _videoStorage.deleteVideo(videoId);
    } catch (_) {
      // A leftover managed media file is safer than failing an already saved DB update.
    }
  }
}

class _PreparedQuestion {
  const _PreparedQuestion(this.question, this.importedVideoId);

  final Question question;
  final String? importedVideoId;
}
