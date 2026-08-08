import 'package:isar_community/isar.dart';
import 'package:quiz_master/data/database/isar_database.dart';
import 'package:quiz_master/data/dtos/question_dto.dart';
import 'package:quiz_master/data/dtos/topic_dto.dart';
import 'package:quiz_master/domain/models/question.dart';
import 'package:quiz_master/domain/respositories/model_repository.dart';
import 'package:result_dart/result_dart.dart';

class IsarQuestionRepository extends ModelRepository<Question> {
  IsarQuestionRepository({required this.db});

  final IsarDatabase db;

  @override
  Future<Result<Question>> create(Question model) async => db.execute<Question>(
    (isar) async {
      return await isar.writeTxn(() async {
        final newId = await isar.questionDtos.put(QuestionDto.fromDomain(model));
        return model.copy(id: newId);
      });
    }
  );

  @override
  Future<Result<Question>> read(int id) async => db.execute<Question>(
    (isar) async {
      return await isar.txn(() async {
        final dto = await isar.questionDtos.get(id);
        if (dto == null) {
          throw Exception("Question by id $id is not founded");
        }
        return dto.domain;
      });
    }
  );

  @override
  Future<Result<List<Question>>> readAll()async => db.execute<List<Question>>(
    (isar) async {
      return await isar.txn(() async {
        final dtos = await isar.questionDtos.where().findAll();
        return dtos.map((dto) => dto.domain).toList();
      });
    }
  );

  @override
  Future<Result<Question>> update(Question model) => db.execute<Question>(
    (isar) async {
      return await isar.writeTxn(() async {
        if (model.id == 0) {
          throw Exception("Can't unpdate not saved question");
        }
        final newId = await isar.questionDtos.put(QuestionDto.fromDomain(model));
        return model.copy(id: newId);
      });
    }
  );

  @override
  Future<Result<bool>> delete(Question model) => deleteById(model.id);

  @override
  Future<Result<bool>> deleteById(int id) => db.execute<bool>(
    (isar) async {
      final usingTopics = await isar.topicDtos
          .filter()
          .easyQuestion((q) => q.idEqualTo(id))
          .or()
          .hardQuestion((q) => q.idEqualTo(id))
          .findAll();
      if (usingTopics.isNotEmpty) {
        final names = usingTopics.map((t) => "'${t.title}'").join(', ');
        throw Exception("Cannot delete question: used in topics: $names");
      }
      return await isar.writeTxn(() async {
        final bool result = await isar.questionDtos.delete(id);
        return result;
      });
    }
  );

  @override
  Future<Result<Unit>> clear() async => db.execute<Unit>(
    (isar) async {
      final topicsCount = await isar.topicDtos.where().count();

      if (topicsCount > 0) {
        throw Exception("Cannot clear questions: there are $topicsCount existing topics that depend on them. Clear topics first.");
      }
      return await isar.writeTxn(() async {
        await isar.questionDtos.clear();
        return unit;
      });
    }
  );

  @override
  Stream<Result<List<Question>>> watch() {
    return db.executeStream<List<Question>>((isar) {
      return isar.questionDtos
          .where()
          .watch(fireImmediately: true)
          .map((dtos) => dtos.map((dto) => dto.domain).toList());
    });
  }
}
