import 'dart:convert';

import 'package:isar_community/isar.dart';
import 'package:quiz_master/data/dtos/topic_dto.dart';
import 'package:quiz_master/domain/models/quiz.dart';
import 'package:quiz_master/domain/models/quiz_soundtrack.dart';
import 'package:quiz_master/domain/music/music_pattern_soundtrack.dart';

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
  String? zzSoundtrackPatternsJson;
  String? zzzBackgroundSoundtrackFileId;
  String? zzzBackgroundSoundtrackFileName;
  int? zzzzBackgroundMusicVolumePercent;

  static String? _encodePatterns(Quiz quiz) {
    final patterns = <String, Object?>{
      if (quiz.questionSoundtrack?.pattern != null)
        'question': quiz.questionSoundtrack!.pattern!.toJson(),
      if (quiz.startSoundtrack?.pattern != null)
        'start': quiz.startSoundtrack!.pattern!.toJson(),
      if (quiz.winnerSoundtrack?.pattern != null)
        'winner': quiz.winnerSoundtrack!.pattern!.toJson(),
      if (quiz.drawSoundtrack?.pattern != null)
        'draw': quiz.drawSoundtrack!.pattern!.toJson(),
    };
    return patterns.isEmpty ? null : jsonEncode(patterns);
  }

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
      ..zzSoundtrackPatternsJson = _encodePatterns(q)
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

    final soundtrackPatterns = zzSoundtrackPatternsJson == null
        ? const <String, dynamic>{}
        : jsonDecode(zzSoundtrackPatternsJson!) as Map<String, dynamic>;

    QuizSoundtrack? soundtrack({
      required String slot,
      required String? fileId,
      required String? fileName,
    }) {
      final patternJson = soundtrackPatterns[slot];
      if (fileId == null && patternJson == null) return null;
      return QuizSoundtrack(
        fileName: fileName ?? fileId ?? 'Custom pattern',
        fileId: fileId,
        pattern: soundtrackPatterns[slot] == null
            ? null
            : MusicPatternSoundtrack.fromJson(soundtrackPatterns[slot]),
      );
    }

    return Quiz(
      id: id,
      title: title,
      topics: topics.map((dto) => dto.domain).toSet(),
      description: description,
      questionSoundtrack: soundtrack(
        fileId: trackQuestionSoundtrackFileId,
        fileName: trackQuestionSoundtrackFileName,
        slot: 'question',
      ),
      startSoundtrack: soundtrack(
        fileId: trackStartSoundtrackFileId,
        fileName: trackStartSoundtrackFileName,
        slot: 'start',
      ),
      drawSoundtrack: soundtrack(
        fileId: zDrawSoundtrackFileId,
        fileName: zDrawSoundtrackFileName,
        slot: 'draw',
      ),
      winnerSoundtrack: soundtrack(
        fileId: zWinnerSoundtrackFileId,
        fileName: zWinnerSoundtrackFileName,
        slot: 'winner',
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
