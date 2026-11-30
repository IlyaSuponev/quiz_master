import 'package:quiz_master/domain/models/settings.dart';
import 'package:result_dart/result_dart.dart';

abstract interface class SettingsRepository {
  Future<Result<Settings>> read();
  Future<Result<Settings>> save(Settings settings);
}
