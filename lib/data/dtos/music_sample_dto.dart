import 'package:isar_community/isar.dart';
import 'package:quiz_master/domain/models/music_sample.dart';

part 'music_sample_dto.g.dart';

@collection
class MusicSampleDto {
  MusicSampleDto();

  Id id = Isar.autoIncrement;
  late String name;
  late String fileName;
  late String fileId;
  String? builtInKey;

  factory MusicSampleDto.fromDomain(MusicSample sample) {
    final dto = MusicSampleDto()
      ..name = sample.name
      ..fileName = sample.fileName
      ..fileId = sample.fileId
      ..builtInKey = sample.builtInKey;
    if (sample.id != 0) dto.id = sample.id;
    return dto;
  }

  @ignore
  MusicSample get domain => MusicSample(
    id: id,
    name: name,
    fileName: fileName,
    fileId: fileId,
    builtInKey: builtInKey,
  );
}
