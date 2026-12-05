import 'dart:convert';

import 'package:isar_community/isar.dart';
import 'package:quiz_master/data/database/isar_database.dart';
import 'package:quiz_master/data/dtos/quiz_dto.dart';
import 'package:quiz_master/data/storage/managed_media_cleanup_service.dart';
import 'package:quiz_master/data/storage/video_file_storage.dart';
import 'package:quiz_master/domain/models/question.dart';
import 'package:quiz_master/domain/models/quiz.dart';
import 'package:quiz_master/domain/models/quiz_soundtrack.dart';
import 'package:quiz_master/domain/music/music_pattern_soundtrack.dart';
import 'package:quiz_master/domain/respositories/model_repository.dart';
import 'package:result_dart/functions.dart';
import 'package:result_dart/result_dart.dart';

class IsarQuizRepository extends ModelRepository<Quiz> {
  IsarQuizRepository({required this.db, VideoFileStorage? videoStorage})
    : videoStorage = videoStorage ?? VideoFileStorage.instance,
      _mediaCleanup = ManagedMediaCleanupService(
        database: db,
        videoStorage: videoStorage ?? VideoFileStorage.instance,
      );

  final IsarDatabase db;
  final VideoFileStorage videoStorage;
  final ManagedMediaCleanupService _mediaCleanup;

  Set<String?> _audioIds(QuizSoundtrack? soundtrack) => {
    soundtrack?.fileId,
    ...?soundtrack?.pattern?.samples.values.map((sample) => sample.fileId),
  };

  Set<String> _patternAudioIds(String? json) {
    if (json == null) return const {};
    try {
      final decoded = jsonDecode(json);
      if (decoded is! Map<String, dynamic>) return const {};
      return {
        for (final value in decoded.values)
          for (final sample in MusicPatternSoundtrack.fromJson(
            value,
          ).samples.values)
            if (sample.fileId != null) sample.fileId!,
      };
    } on FormatException {
      return const {};
    }
  }

  Future<Quiz> _saveQuiz(
    Isar isar,
    Quiz model,
    Set<String> obsoleteAudioFileIds,
  ) async {
    final oldDto = model.id == 0 ? null : await isar.quizDtos.get(model.id);
    final importedIds = <String>[];
    Future<QuizSoundtrack?> persist(QuizSoundtrack? soundtrack) async {
      if (soundtrack == null) return null;
      final pattern = soundtrack.pattern;
      if (pattern != null) {
        pattern.validatedPattern;
        final persistedSamples = <String, MusicPatternSample>{};
        for (final entry in pattern.samples.entries) {
          final sample = entry.value;
          final sourcePath = sample.sourcePath;
          if (sourcePath == null) {
            if (sample.fileId == null) {
              throw FormatException(
                'Pattern sample "${sample.fileName}" has no audio file.',
              );
            }
            persistedSamples[entry.key] = sample;
          } else {
            final fileId = await videoStorage.importAudio(
              sourcePath: sourcePath,
              fileName: sample.fileName,
            );
            importedIds.add(fileId);
            persistedSamples[entry.key] = MusicPatternSample(
              fileName: sample.fileName,
              fileId: fileId,
            );
          }
        }
        return QuizSoundtrack(
          fileName: soundtrack.fileName,
          pattern: pattern.copy(samples: persistedSamples),
        );
      }
      final sourcePath = soundtrack.sourcePath;
      if (sourcePath == null) return soundtrack;
      final fileId = await videoStorage.importAudio(
        sourcePath: sourcePath,
        fileName: soundtrack.fileName,
      );
      importedIds.add(fileId);
      return QuizSoundtrack(fileName: soundtrack.fileName, fileId: fileId);
    }

    try {
      final startSoundtrack = await persist(model.startSoundtrack);
      final questionSoundtrack = await persist(model.questionSoundtrack);
      final winnerSoundtrack = await persist(model.winnerSoundtrack);
      final drawSoundtrack = await persist(model.drawSoundtrack);
      final backgroundSoundtrack = await persist(model.backgroundSoundtrack);
      final storedQuiz = model.copy(
        startSoundtrack: startSoundtrack,
        questionSoundtrack: questionSoundtrack,
        winnerSoundtrack: winnerSoundtrack,
        drawSoundtrack: drawSoundtrack,
        backgroundSoundtrack: backgroundSoundtrack,
        clearBackgroundSoundtrack: model.backgroundSoundtrack == null,
        clearStartSoundtrack: model.startSoundtrack == null,
        clearQuestionSoundtrack: model.questionSoundtrack == null,
        clearWinnerSoundtrack: model.winnerSoundtrack == null,
        clearDrawSoundtrack: model.drawSoundtrack == null,
      );
      final dto = QuizDto.fromDomain(storedQuiz);
      final newId = await isar.quizDtos.put(dto);
      await dto.topics.save();

      final retainedIds = <String?>{
        for (final soundtrack in [
          storedQuiz.startSoundtrack,
          storedQuiz.questionSoundtrack,
          storedQuiz.winnerSoundtrack,
          storedQuiz.drawSoundtrack,
          storedQuiz.backgroundSoundtrack,
        ])
          ..._audioIds(soundtrack),
      };
      for (final oldId in [
        oldDto?.trackStartSoundtrackFileId,
        oldDto?.trackQuestionSoundtrackFileId,
        oldDto?.zWinnerSoundtrackFileId,
        oldDto?.zDrawSoundtrackFileId,
        oldDto?.zzzBackgroundSoundtrackFileId,
        ..._patternAudioIds(oldDto?.zzSoundtrackPatternsJson),
      ]) {
        if (oldId != null && !retainedIds.contains(oldId)) {
          obsoleteAudioFileIds.add(oldId);
        }
      }
      return storedQuiz.copy(id: newId);
    } catch (_) {
      for (final fileId in importedIds) {
        await videoStorage.deleteAudio(fileId);
      }
      rethrow;
    }
  }

  @override
  Future<Result<Quiz>> create(Quiz model) async {
    final obsoleteAudioFileIds = <String>{};
    final result = await db.execute<Quiz>((isar) async {
      return isar.writeTxn(() => _saveQuiz(isar, model, obsoleteAudioFileIds));
    });
    if (result.isSuccess()) {
      await _deleteUnusedAudioFiles(obsoleteAudioFileIds);
    }
    return result;
  }

  @override
  Future<Result<Quiz>> read(int id) async => db.execute<Quiz>((isar) async {
    final dto = await isar.txn(() async {
      return isar.quizDtos.get(id);
    });
    if (dto == null) {
      throw Exception("Topic by id $id is not founded");
    }
    await dto.topics.load();
    for (final topicDto in dto.topics) {
      await topicDto.easyQuestion.load();
      await topicDto.hardQuestion.load();
    }
    return dto.domain;
  });

  @override
  Future<Result<List<Quiz>>> readAll() async =>
      db.execute<List<Quiz>>((isar) async {
        final dtos = await isar.txn(() async {
          return isar.quizDtos.where().findAll();
        });
        for (final quizDto in dtos) {
          await quizDto.topics.load();
          for (final topicDto in quizDto.topics) {
            await topicDto.easyQuestion.load();
            await topicDto.hardQuestion.load();
          }
        }
        return dtos.map((dto) => dto.domain).toList();
      });

  @override
  Future<Result<Quiz>> update(Quiz model) async {
    if (model.id == 0) {
      return failureOf(Exception("Can't unpdate not saved topic"));
    }
    final obsoleteAudioFileIds = <String>{};
    final result = await db.execute<Quiz>((isar) async {
      return isar.writeTxn(() => _saveQuiz(isar, model, obsoleteAudioFileIds));
    });
    if (result.isSuccess()) {
      await _deleteUnusedAudioFiles(obsoleteAudioFileIds);
    }
    return result;
  }

  @override
  Future<Result<bool>> delete(Quiz model) => deleteById(model.id);

  @override
  Future<Result<bool>> deleteById(int id) async {
    final deletedAudioFileIds = <String>{};
    final result = await db.execute<bool>((isar) async {
      final dto = await isar.quizDtos.get(id);
      final deleted = await isar.writeTxn(() => isar.quizDtos.delete(id));
      if (deleted && dto != null) {
        deletedAudioFileIds.addAll(_audioFileIds(dto));
      }
      return deleted;
    });

    if (result.isSuccess() && result.getOrThrow()) {
      await _deleteUnusedAudioFiles(deletedAudioFileIds);
    }
    return result;
  }

  @override
  Future<Result<Unit>> clear() async {
    final deletedAudioFileIds = <String>{};
    final result = await db.execute<Unit>((isar) async {
      final dtos = await isar.quizDtos.where().findAll();
      await isar.writeTxn(() async {
        await isar.quizDtos.clear();
      });
      for (final dto in dtos) {
        deletedAudioFileIds.addAll(_audioFileIds(dto));
      }
      return unit;
    });

    if (result.isSuccess()) {
      await _deleteUnusedAudioFiles(deletedAudioFileIds);
    }
    return result;
  }

  Set<String> _audioFileIds(QuizDto dto) => {
    if (dto.trackStartSoundtrackFileId != null) dto.trackStartSoundtrackFileId!,
    if (dto.trackQuestionSoundtrackFileId != null)
      dto.trackQuestionSoundtrackFileId!,
    if (dto.zWinnerSoundtrackFileId != null) dto.zWinnerSoundtrackFileId!,
    if (dto.zDrawSoundtrackFileId != null) dto.zDrawSoundtrackFileId!,
    ..._patternAudioIds(dto.zzSoundtrackPatternsJson),
  };

  Future<void> _deleteUnusedAudioFiles(Set<String> fileIds) async {
    for (final fileId in fileIds) {
      await _mediaCleanup.deleteIfUnreferenced(
        type: QuestionMediaType.audio,
        fileId: fileId,
      );
    }
  }

  @override
  Stream<Result<List<Quiz>>> watch() {
    return db.executeStream<List<Quiz>>((isar) {
      return isar.quizDtos.where().watch(fireImmediately: true).asyncMap((
        dtos,
      ) async {
        for (final quizDto in dtos) {
          await quizDto.topics.load();
          for (final topicDto in quizDto.topics) {
            await topicDto.easyQuestion.load();
            await topicDto.hardQuestion.load();
          }
        }
        return dtos.map((dto) => dto.domain).toList();
      });
    });
  }
}
