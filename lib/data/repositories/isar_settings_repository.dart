import 'package:quiz_master/data/database/isar_database.dart';
import 'package:quiz_master/data/dtos/settings_dto.dart';
import 'package:quiz_master/domain/models/settings.dart';
import 'package:quiz_master/domain/respositories/settings_repository.dart';
import 'package:result_dart/result_dart.dart';

class IsarSettingsRepository implements SettingsRepository {
  IsarSettingsRepository({required this.db});

  final IsarDatabase db;

  @override
  Future<Result<Settings>> read() => db.execute<Settings>((isar) async {
    final dto = await isar.settingsDtos.get(1);
    return dto?.domain ?? const Settings.system();
  });

  @override
  Future<Result<Settings>> save(Settings settings) =>
      db.execute<Settings>((isar) async {
        return isar.writeTxn(() async {
          final dto = SettingsDto.fromDomain(settings);
          await isar.settingsDtos.put(dto);
          return dto.domain;
        });
      });
}
