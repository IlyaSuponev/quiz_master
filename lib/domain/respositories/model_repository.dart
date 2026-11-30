import 'package:quiz_master/domain/models/model.dart';
import 'package:result_dart/result_dart.dart';

abstract class ModelRepository<M extends Model> {
  Future<Result<M>> create(M model);
  Future<Result<M>> read(int id);
  Future<Result<M>> update(M model);
  Future<Result<bool>> delete(M model);
  Future<Result<bool>> deleteById(int id);
  Future<Result<List<M>>> readAll();
  Future<Result<Unit>> clear();
  Stream<Result<List<M>>> watch();
}
