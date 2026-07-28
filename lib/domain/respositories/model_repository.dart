import 'package:quiz_master/domain/models/model.dart';
import 'package:result_dart/result_dart.dart';

abstract class ModelRepository<M extends Model> {
  Future<Result<Unit>> create(M model);
  Future<Result<M>> read(int id);
  Future<Result<Unit>> update(M model);
  Future<Result<Unit>> delete(M model);
  Future<Result<Unit>> deleteById(int id);
  Future<Result<List<M>>> readAll();
}
