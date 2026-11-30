import 'package:isar_community/isar.dart';
import 'package:quiz_master/data/database/isar_database.dart';
import 'package:quiz_master/data/dtos/quiz_dto.dart';
import 'package:quiz_master/data/dtos/topic_dto.dart';
import 'package:quiz_master/domain/models/topic.dart';
import 'package:quiz_master/domain/respositories/model_repository.dart';
import 'package:result_dart/result_dart.dart';

class IsarTopicRepository extends ModelRepository<Topic> {
  IsarTopicRepository({required this.db});

  final IsarDatabase db;

  @override
  Future<Result<Topic>> create(Topic model) async => db.execute<Topic>(
    (isar) async {
      return isar.writeTxn(() async {
        final dto = TopicDto.fromDomain(model);
        final newId = await isar.topicDtos.put(dto);
        await dto.easyQuestion.save();
        await dto.hardQuestion.save();
        return model.copy(id: newId);
      });
    }
  );

  @override
  Future<Result<Topic>> read(int id) async => db.execute<Topic>(
    (isar) async {
      final dto = await isar.txn(() async { return isar.topicDtos.get(id); });
      if (dto == null) {
        throw Exception("Topic by id $id is not founded");
      }
      await dto.easyQuestion.load();
      await dto.hardQuestion.load();
      return dto.domain;
    }
  );

  @override
  Future<Result<List<Topic>>> readAll()async => db.execute<List<Topic>>(
    (isar) async {
      final dtos = await isar.txn(() async { return isar.topicDtos.where().findAll(); });
      for (final topicDto in dtos) {
        await topicDto.easyQuestion.load();
        await topicDto.hardQuestion.load();
      }
      return dtos.map((dto) => dto.domain).toList();
    }
  );

  @override
  Future<Result<Topic>> update(Topic model) => db.execute<Topic>(
    (isar) async {
      if (model.id == 0) {
        throw Exception("Can't unpdate not saved topic");
      }
      return await isar.writeTxn(() async {
        final dto = TopicDto.fromDomain(model);
        final newId = await isar.topicDtos.put(dto);
        await dto.easyQuestion.save();
        await dto.hardQuestion.save();
        return model.copy(id: newId);
      });
    }
  );

  @override
  Future<Result<bool>> delete(Topic model) => deleteById(model.id);

  @override
  Future<Result<bool>> deleteById(int id) => db.execute<bool>(
    (isar) async {
      final usingQuizes = await isar.quizDtos
          .filter()
          .topics((t) => t.idEqualTo(id))
          .findAll();
      if (usingQuizes.isNotEmpty) {
        final names = usingQuizes.map((q) => "'${q.title}'").join(', ');
        throw Exception("Cannot delete topic: used in quizes: $names");
      }
      return await isar.writeTxn(() async {
        final bool result = await isar.topicDtos.delete(id);
        return result;
      });
    }
  );

  @override
  Future<Result<Unit>> clear() async => db.execute<Unit>(
    (isar) async {
      final quizesCount = await isar.topicDtos.where().count();

      if (quizesCount > 0) {
        throw Exception("Cannot clear topics: there are $quizesCount existing quizes that depend on them. Clear quizes first.");
      }
      return await isar.writeTxn(() async {
        await isar.topicDtos.clear();
        return unit;
      });
    }
  );

    @override
  Stream<Result<List<Topic>>> watch() {
    return db.executeStream<List<Topic>>((isar) {
      return isar.topicDtos
          .where()
          .watch(fireImmediately: true)
          .asyncMap((dtos) async {
            for (final topicDto in dtos) {
              await topicDto.easyQuestion.load();
              await topicDto.hardQuestion.load();
            }
            return dtos.map((dto) => dto.domain).toList();
          });
    });
  }

}
