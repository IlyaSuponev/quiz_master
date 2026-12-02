import 'dart:convert';

import 'package:isar_community/isar.dart';
import 'package:quiz_master/domain/models/music_sample.dart';
import 'package:quiz_master/domain/music/music_pattern_soundtrack.dart';

part 'music_sample_dto.g.dart';

@collection
class MusicSampleDto {
  MusicSampleDto();

  Id id = Isar.autoIncrement;
  late String name;
  late String fileName;
  String? fileId;
  String? builtInKey;
  String? zzPatternJson;

  factory MusicSampleDto.fromDomain(MusicSample sample) {
    final dto = MusicSampleDto()
      ..name = sample.name
      ..fileName = sample.fileName
      ..fileId = sample.fileId
      ..builtInKey = sample.builtInKey
      ..zzPatternJson = sample.pattern == null
          ? null
          : jsonEncode(sample.pattern!.toJson());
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
    pattern: zzPatternJson == null
        ? null
        : MusicPatternSoundtrack.fromJson(jsonDecode(zzPatternJson!)),
  );
}
