import 'dart:convert';

import 'package:isar_community/isar.dart';
import 'package:quiz_master/data/dtos/quiz_dto.dart';
import 'package:quiz_master/data/dtos/team_dto.dart';
import 'package:quiz_master/data/dtos/topic_metadata_dto.dart';
import 'package:quiz_master/domain/models/game_session.dart';
import 'package:quiz_master/domain/models/topic.dart';

part 'game_session_dto.g.dart';

@embedded
class TopicMetadataKeyValueDto {
  TopicMetadataKeyValueDto();
  late int topicId;
  late TopicMetadataDto topicMetadataDto;

  factory TopicMetadataKeyValueDto.fromDomain(
    Id topicId,
    TopicMetadata metadata,
  ) {
    final dto = TopicMetadataKeyValueDto();
    dto
      ..topicId = topicId
      ..topicMetadataDto = TopicMetadataDto.fromDomain(metadata);
    return dto;
  }
}

@collection
class GameSessionDto {
  GameSessionDto();

  Id id = 1;
  final quiz = IsarLink<QuizDto>();
  late int activeTopicId;
  late int scorePointsForEasy;
  late int scorePointsForHard;
  late List<TeamDto> teams;
  late List<TopicMetadataKeyValueDto> topicsMetadata;
  late String status;
  String? undoHistoryJson;
  String? redoHistoryJson;
  int? zQuestionTimerDurationSeconds;
  int? zzQuestionTimerRemainingMilliseconds;
  int? zzzQuestionTimerDeadlineEpochMilliseconds;

  factory GameSessionDto.fromDomain(GameSession session) {
    final dto = GameSessionDto();
    dto
      ..scorePointsForEasy = session.scorePointsForEasy
      ..scorePointsForHard = session.scorePointsForHard
      ..teams = session.teams.map((t) => TeamDto.fromDomain(t)).toList()
      ..topicsMetadata = session.topicsMetadata.entries
          .map(
            (entry) =>
                TopicMetadataKeyValueDto.fromDomain(entry.key.id, entry.value),
          )
          .toList()
      ..activeTopicId = session.activeTopic?.id ?? 0
      ..status = session.status.name
      ..undoHistoryJson = _encodeHistory(session.undoHistory)
      ..redoHistoryJson = _encodeHistory(session.redoHistory)
      ..zQuestionTimerDurationSeconds = session.questionTimerDurationSeconds
      ..zzQuestionTimerRemainingMilliseconds =
          session.questionTimerRemainingMilliseconds
      ..zzzQuestionTimerDeadlineEpochMilliseconds =
          session.questionTimerDeadlineEpochMilliseconds;

    dto.quiz.value = QuizDto.fromDomain(session.quiz);
    return dto;
  }

  @ignore
  GameSession get domain {
    final quiz = this.quiz.value;
    if (quiz == null) {
      throw StateError("Game not started because not have choosen quiz");
    }
    Topic? activeTopic;
    if (activeTopicId != 0 && quiz.topics.isNotEmpty) {
      final matchedTopicDto = quiz.topics
          .where((t) => t.id == activeTopicId)
          .firstOrNull;
      activeTopic = matchedTopicDto?.domain;
    }
    final Map<Topic, TopicMetadata> meta = {};
    for (final kv in topicsMetadata) {
      final id = kv.topicId;
      final metaDto = kv.topicMetadataDto;
      final matchedTopicDto = quiz.topics.where((t) => t.id == id).firstOrNull;
      if (matchedTopicDto == null) continue;
      meta[matchedTopicDto.domain] = metaDto.domain;
    }
    final timerDuration =
        zQuestionTimerDurationSeconds ??
        GameSession.defaultQuestionTimerDurationSeconds;
    return GameSession(
      quiz: quiz.domain,
      activeTopic: activeTopic,
      scorePointsForEasy: scorePointsForEasy,
      scorePointsForHard: scorePointsForHard,
      teams: teams.map((t) => t.domain).toList(),
      topicsMetadata: meta,
      status: GameStatus.values.byName(status),
      undoHistory: _decodeHistory(undoHistoryJson),
      redoHistory: _decodeHistory(redoHistoryJson),
      questionTimerDurationSeconds: timerDuration,
      questionTimerRemainingMilliseconds:
          zzQuestionTimerRemainingMilliseconds ?? timerDuration * 1000,
      questionTimerDeadlineEpochMilliseconds:
          zzzQuestionTimerDeadlineEpochMilliseconds,
    );
  }
}

String? _encodeHistory(List<GameSessionUndoSnapshot> history) => history.isEmpty
    ? null
    : jsonEncode(history.map((snapshot) => snapshot.toJson()).toList());

List<GameSessionUndoSnapshot> _decodeHistory(String? json) => json == null
    ? const []
    : (jsonDecode(json) as List<dynamic>)
          .map(
            (snapshot) => GameSessionUndoSnapshot.fromJson(
              snapshot as Map<String, dynamic>,
            ),
          )
          .toList();
