import 'package:isar_community/isar.dart';
import 'package:quiz_master/data/database/isar_database.dart';
import 'package:quiz_master/data/dtos/game_session_dto.dart';
import 'package:quiz_master/domain/models/game_session.dart';
import 'package:quiz_master/domain/respositories/model_repository.dart';
import 'package:result_dart/result_dart.dart';

class IsarGameSessionRepository extends ModelRepository<GameSession> {
  IsarGameSessionRepository({required this.db});

  final IsarDatabase db;

  @override
  Future<Result<GameSession>> create(GameSession model) async => db.execute<GameSession>(
    (isar) async {
      return await isar.writeTxn(() async {
        final dto = GameSessionDto.fromDomain(model);
        await isar.gameSessionDtos.put(dto);
        await dto.quiz.save();
        await dto.activeTopic.save();
        return model;
      });
    }
  );

  @override
  Future<Result<GameSession>> read(int id) async => db.execute<GameSession>(
    (isar) async {
      return await isar.txn(() async {
        final dto = await isar.gameSessionDtos.get(id);
        if (dto == null) {
          throw Exception("GameSession by id $id is not founded");
        }
        await _loadDtoLinks(dto);
        return dto.domain;
      });
    }
  );

  @override
  Future<Result<List<GameSession>>> readAll()async => db.execute<List<GameSession>>(
    (isar) async {
      return await isar.txn(() async {
        final dtos = await isar.gameSessionDtos.where().findAll();
        for (final dto in dtos) {
          await _loadDtoLinks(dto);
        }
        return dtos.map((dto) => dto.domain).toList();
      });
    }
  );

  @override
  Future<Result<GameSession>> update(GameSession model) => db.execute<GameSession>(
    (isar) async {
      return await isar.writeTxn(() async {
        if (model.id == 0) {
          throw Exception("Can't unpdate not saved game session");
        }
        final dto = GameSessionDto.fromDomain(model);
        await isar.gameSessionDtos.put(dto);
        
        await dto.quiz.save();
        await dto.activeTopic.save();
        return model;
      });
    }
  );

  @override
  Future<Result<bool>> delete(GameSession model) => deleteById(model.id);

  @override
  Future<Result<bool>> deleteById(int id) => db.execute<bool>(
    (isar) async {
      return await isar.writeTxn(() async {
        final bool result = await isar.gameSessionDtos.delete(id);
        return result;
      });
    }
  );

  @override
  Future<Result<Unit>> clear() async => db.execute<Unit>(
    (isar) async {
      return await isar.writeTxn(() async {
        await isar.gameSessionDtos.clear();
        return unit;
      });
    }
  );

  @override
  Stream<Result<List<GameSession>>> watch() {
    return db.executeStream<List<GameSession>>((isar) {
      return isar.gameSessionDtos
          .where()
          .watch(fireImmediately: true)
          .asyncMap((dtos) async {
            for (final dto in dtos) {
              await _loadDtoLinks(dto);
            }
            return dtos.map((s) => s.domain).toList();
          });
    });
  }

  Future<void> _loadDtoLinks(final GameSessionDto dto) async {
    await dto.quiz.load();
    final quiz = dto.quiz.value;
    if (quiz != null) {
      await quiz.topics.load();
      for (final topic in quiz.topics) {
        await topic.easyQuestion.load();
        await topic.hardQuestion.load();
      }
    }
    
    await dto.activeTopic.load();
    final topic = dto.activeTopic.value;
    if (topic != null) {
      await topic.easyQuestion.load();
      await topic.hardQuestion.load();
    }
  }
}
