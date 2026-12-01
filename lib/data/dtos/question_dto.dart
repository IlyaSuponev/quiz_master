import 'dart:convert';

import 'package:isar_community/isar.dart';
import 'package:quiz_master/domain/models/question.dart';

part 'question_dto.g.dart';

@embedded
class QuestionMediaDto {
  QuestionMediaDto();

  late String type;
  late String fileName;
  late String? imageBase64;
  late String? videoFileId;
  late String? audioFileId;

  factory QuestionMediaDto.fromDomain(QuestionMedia media) {
    if (media.type == QuestionMediaType.video && media.videoFileId == null) {
      throw StateError('Video must be imported before it is stored');
    }
    if (media.type == QuestionMediaType.audio && media.audioFileId == null) {
      throw StateError('Audio must be imported before it is stored');
    }

    return QuestionMediaDto()
      ..type = media.type.name
      ..fileName = media.fileName
      ..imageBase64 = media.imageBytes == null
          ? null
          : base64Encode(media.imageBytes!)
      ..videoFileId = media.videoFileId
      ..audioFileId = media.audioFileId;
  }

  @ignore
  QuestionMedia get domain {
    final mediaType = QuestionMediaType.values.byName(type);
    return switch (mediaType) {
      QuestionMediaType.image => QuestionMedia.image(
        fileName: fileName,
        bytes: base64Decode(imageBase64 ?? ''),
      ),
      QuestionMediaType.video => QuestionMedia.video(
        fileName: fileName,
        videoFileId: videoFileId!,
      ),
      QuestionMediaType.audio => QuestionMedia.audio(
        fileName: fileName,
        audioFileId: audioFileId!,
      ),
    };
  }
}

@collection
class QuestionDto {
  QuestionDto();

  Id id = Isar.autoIncrement;

  late String text;
  late String answer;
  late QuestionMediaDto? visualAttachment;

  factory QuestionDto.fromDomain(Question q) {
    final dto = QuestionDto();
    dto
      ..text = q.text
      ..answer = q.answer
      ..visualAttachment = q.media == null
          ? null
          : QuestionMediaDto.fromDomain(q.media!);

    if (q.id != 0) {
      dto.id = q.id;
    }
    return dto;
  }

  @ignore
  Question get domain => Question(
    id: id,
    text: text,
    answer: answer,
    media: visualAttachment?.domain,
  );
}
