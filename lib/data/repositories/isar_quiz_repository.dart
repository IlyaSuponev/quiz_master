import 'package:isar_community/isar.dart';
import 'package:quiz_master/data/database/isar_database.dart';
import 'package:quiz_master/data/dtos/quiz_dto.dart';
import 'package:quiz_master/domain/models/quiz.dart';
import 'package:quiz_master/domain/models/quiz_soundtrack.dart';
import 'package:quiz_master/data/storage/video_file_storage.dart';
import 'package:quiz_master/domain/respositories/model_repository.dart';
import 'package:result_dart/result_dart.dart';

class IsarQuizRepository extends ModelRepository<Quiz> {
  IsarQuizRepository({required this.db, VideoFileStorage? videoStorage})
    : videoStorage = videoStorage ?? VideoFileStorage.instance;

  final IsarDatabase db;
  final VideoFileStorage videoStorage;

  Future<Quiz> _saveQuiz(Isar isar, Quiz model) async {
    final oldDto = model.id == 0 ? null : await isar.quizDtos.get(model.id);
    final importedIds = <String>[];
    Future<QuizSoundtrack?> persist(QuizSoundtrack? soundtrack) async {
      if (soundtrack == null) return null;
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
      final storedQuiz = model.copy(
        startSoundtrack: startSoundtrack,
        questionSoundtrack: questionSoundtrack,
        winnerSoundtrack: winnerSoundtrack,
        drawSoundtrack: drawSoundtrack,
        clearStartSoundtrack: model.startSoundtrack == null,
        clearQuestionSoundtrack: model.questionSoundtrack == null,
        clearWinnerSoundtrack: model.winnerSoundtrack == null,
        clearDrawSoundtrack: model.drawSoundtrack == null,
      );
      final dto = QuizDto.fromDomain(storedQuiz);
      final newId = await isar.quizDtos.put(dto);
      await dto.topics.save();

      final retainedIds = {
        storedQuiz.startSoundtrack?.fileId,
        storedQuiz.questionSoundtrack?.fileId,
        storedQuiz.winnerSoundtrack?.fileId,
        storedQuiz.drawSoundtrack?.fileId,
      };
      for (final oldId in [
        oldDto?.trackStartSoundtrackFileId,
        oldDto?.trackQuestionSoundtrackFileId,
        oldDto?.zWinnerSoundtrackFileId,
        oldDto?.zDrawSoundtrackFileId,
      ]) {
        if (oldId != null && !retainedIds.contains(oldId)) {
          await videoStorage.deleteAudio(oldId);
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
  Future<Result<Quiz>> create(Quiz model) async =>
      db.execute<Quiz>((isar) async {
        return await isar.writeTxn(() async {
          return await _saveQuiz(isar, model);
        });
      });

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
  Future<Result<Quiz>> update(Quiz model) => db.execute<Quiz>((isar) async {
    if (model.id == 0) {
      throw Exception("Can't unpdate not saved topic");
    }
    return await isar.writeTxn(() async {
      return await _saveQuiz(isar, model);
    });
  });

  @override
  Future<Result<bool>> delete(Quiz model) => deleteById(model.id);

  @override
  Future<Result<bool>> deleteById(int id) => db.execute<bool>((isar) async {
    final dto = await isar.quizDtos.get(id);
    final result = await isar.writeTxn(() => isar.quizDtos.delete(id));
    if (result && dto != null) {
      for (final fileId in [
        dto.trackStartSoundtrackFileId,
        dto.trackQuestionSoundtrackFileId,
        dto.zWinnerSoundtrackFileId,
        dto.zDrawSoundtrackFileId,
      ]) {
        if (fileId != null) await videoStorage.deleteAudio(fileId);
      }
    }
    return result;
  });

  @override
  Future<Result<Unit>> clear() async => db.execute<Unit>((isar) async {
    final dtos = await isar.quizDtos.where().findAll();
    await isar.writeTxn(() async {
      await isar.quizDtos.clear();
    });
    for (final dto in dtos) {
      for (final fileId in [
        dto.trackStartSoundtrackFileId,
        dto.trackQuestionSoundtrackFileId,
        dto.zWinnerSoundtrackFileId,
        dto.zDrawSoundtrackFileId,
      ]) {
        if (fileId != null) await videoStorage.deleteAudio(fileId);
      }
    }
    return unit;
  });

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
