import 'package:isar_community/isar.dart';
import 'package:quiz_master/data/database/isar_database.dart';
import 'package:quiz_master/data/dtos/quiz_dto.dart';
import 'package:quiz_master/domain/models/quiz.dart';
import 'package:quiz_master/domain/respositories/model_repository.dart';
import 'package:result_dart/result_dart.dart';

class IsarQuizRepository extends ModelRepository<Quiz> {
  IsarQuizRepository({required this.db});

  final IsarDatabase db;

  @override
  Future<Result<Quiz>> create(Quiz model) async => db.execute<Quiz>(
    (isar) async {
      return await isar.writeTxn(() async {
        final dto = QuizDto.fromDomain(model);
        final newId = await isar.quizDtos.put(dto);
        await dto.topics.save();
        return model.copy(id: newId);
      });
    }
  );

  @override
  Future<Result<Quiz>> read(int id) async => db.execute<Quiz>(
    (isar) async {
      final dto = await  isar.txn(() async { return isar.quizDtos.get(id); });
      if (dto == null) {
        throw Exception("Topic by id $id is not founded");
      }
      await dto.topics.load();
      for (final topicDto in dto.topics) {
        await topicDto.easyQuestion.load();
        await topicDto.hardQuestion.load();
      }
      return dto.domain;
    }
  );

  @override
  Future<Result<List<Quiz>>> readAll()async => db.execute<List<Quiz>>(
    (isar) async {
      final dtos = await isar.txn(() async { return isar.quizDtos.where().findAll(); });
      for (final quizDto in dtos) {
        await quizDto.topics.load();
        for (final topicDto in quizDto.topics) {
          await topicDto.easyQuestion.load();
          await topicDto.hardQuestion.load();
        }
      }
      return dtos.map((dto) => dto.domain).toList();
    }
  );

  @override
  Future<Result<Quiz>> update(Quiz model) => db.execute<Quiz>(
    (isar) async {
      if (model.id == 0) {
        throw Exception("Can't unpdate not saved topic");
      }
      return await isar.writeTxn(() async {
        final dto = QuizDto.fromDomain(model);
        final newId = await isar.quizDtos.put(dto);
        await dto.topics.save();
        return model.copy(id: newId);
      });
    }
  );

  @override
  Future<Result<bool>> delete(Quiz model) => deleteById(model.id);

  @override
  Future<Result<bool>> deleteById(int id) => db.execute<bool>(
    (isar) async {
      return await isar.writeTxn(() async {
        final bool result = await isar.quizDtos.delete(id);
        return result;
      });
    }
  );

  @override
  Future<Result<Unit>> clear() async => db.execute<Unit>(
    (isar) async {
      return await isar.writeTxn(() async {
        await isar.quizDtos.clear();
        return unit;
      });
    }
  );

    @override
  Stream<Result<List<Quiz>>> watch() {
    return db.executeStream<List<Quiz>>((isar) {
      return isar.quizDtos
          .where()
          .watch(fireImmediately: true)
          .asyncMap((dtos) async {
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
