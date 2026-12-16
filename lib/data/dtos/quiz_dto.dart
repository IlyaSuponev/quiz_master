import 'package:isar_community/isar.dart';
import 'package:quiz_master/data/dtos/topic_dto.dart';
import 'package:quiz_master/domain/models/quiz.dart';
import 'package:quiz_master/domain/models/quiz_soundtrack.dart';

part 'quiz_dto.g.dart';

@collection
class QuizDto {
  QuizDto();

  Id id = Isar.autoIncrement;
  late String title;
  late String description;
  final topics = IsarLinks<TopicDto>();
  String? trackQuestionSoundtrackFileId;
  String? trackQuestionSoundtrackFileName;
  String? trackStartSoundtrackFileId;
  String? trackStartSoundtrackFileName;
  String? zDrawSoundtrackFileId;
  String? zDrawSoundtrackFileName;
  String? zWinnerSoundtrackFileId;
  String? zWinnerSoundtrackFileName;
  // Legacy Isar property retained for storage compatibility; never used by the app.
  String? zzSoundtrackPatternsJson;
  String? zzzBackgroundSoundtrackFileId;
  String? zzzBackgroundSoundtrackFileName;
  int? zzzzBackgroundMusicVolumePercent;

  factory QuizDto.fromDomain(Quiz q) {
    final dto = QuizDto();
    dto
      ..title = q.title
      ..description = q.description
      ..trackQuestionSoundtrackFileId = q.questionSoundtrack?.fileId
      ..trackQuestionSoundtrackFileName = q.questionSoundtrack?.fileName
      ..trackStartSoundtrackFileId = q.startSoundtrack?.fileId
      ..trackStartSoundtrackFileName = q.startSoundtrack?.fileName
      ..zDrawSoundtrackFileId = q.drawSoundtrack?.fileId
      ..zDrawSoundtrackFileName = q.drawSoundtrack?.fileName
      ..zWinnerSoundtrackFileId = q.winnerSoundtrack?.fileId
      ..zWinnerSoundtrackFileName = q.winnerSoundtrack?.fileName
      ..zzzBackgroundSoundtrackFileId = q.backgroundSoundtrack?.fileId
      ..zzzBackgroundSoundtrackFileName = q.backgroundSoundtrack?.fileName
      ..zzzzBackgroundMusicVolumePercent = q.backgroundMusicVolumePercent
      ..topics.addAll(q.topics.map((t) => TopicDto.fromDomain(t)));

    if (q.id != 0) {
      dto.id = q.id;
    }
    return dto;
  }

  @ignore
  Quiz get domain {
    if (!topics.isLoaded) {
      throw StateError("Trying to get quiz domain before loading its topics");
    }

    QuizSoundtrack? soundtrack({
      required String? fileId,
      required String? fileName,
    }) {
      if (fileId == null) return null;
      return QuizSoundtrack(fileName: fileName ?? fileId, fileId: fileId);
    }

    return Quiz(
      id: id,
      title: title,
      topics: topics.map((dto) => dto.domain).toSet(),
      description: description,
      questionSoundtrack: soundtrack(
        fileId: trackQuestionSoundtrackFileId,
        fileName: trackQuestionSoundtrackFileName,
      ),
      startSoundtrack: soundtrack(
        fileId: trackStartSoundtrackFileId,
        fileName: trackStartSoundtrackFileName,
      ),
      drawSoundtrack: soundtrack(
        fileId: zDrawSoundtrackFileId,
        fileName: zDrawSoundtrackFileName,
      ),
      winnerSoundtrack: soundtrack(
        fileId: zWinnerSoundtrackFileId,
        fileName: zWinnerSoundtrackFileName,
      ),
      backgroundSoundtrack: zzzBackgroundSoundtrackFileId == null
          ? null
          : QuizSoundtrack(
              fileId: zzzBackgroundSoundtrackFileId,
              fileName:
                  zzzBackgroundSoundtrackFileName ??
                  zzzBackgroundSoundtrackFileId!,
            ),
      backgroundMusicVolumePercent:
          (zzzzBackgroundMusicVolumePercent ??
                  Quiz.defaultBackgroundMusicVolumePercent)
              .clamp(0, 100),
    );
  }
}
