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

    return Quiz(
      id: id,
      title: title,
      topics: topics.map((dto) => dto.domain).toSet(),
      description: description,
      questionSoundtrack: trackQuestionSoundtrackFileId == null
          ? null
          : QuizSoundtrack(
              fileName:
                  trackQuestionSoundtrackFileName ??
                  trackQuestionSoundtrackFileId!,
              fileId: trackQuestionSoundtrackFileId,
            ),
      startSoundtrack: trackStartSoundtrackFileId == null
          ? null
          : QuizSoundtrack(
              fileName:
                  trackStartSoundtrackFileName ?? trackStartSoundtrackFileId!,
              fileId: trackStartSoundtrackFileId,
            ),
      drawSoundtrack: zDrawSoundtrackFileId == null
          ? null
          : QuizSoundtrack(
              fileName: zDrawSoundtrackFileName ?? zDrawSoundtrackFileId!,
              fileId: zDrawSoundtrackFileId,
            ),
      winnerSoundtrack: zWinnerSoundtrackFileId == null
          ? null
          : QuizSoundtrack(
              fileName: zWinnerSoundtrackFileName ?? zWinnerSoundtrackFileId!,
              fileId: zWinnerSoundtrackFileId,
            ),
    );
  }
}
