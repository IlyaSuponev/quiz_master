import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:isar_community/isar.dart';
import 'package:quiz_master/data/dtos/game_session_dto.dart';
import 'package:quiz_master/domain/models/game_session.dart';
import 'package:quiz_master/domain/models/quiz.dart';

void main() {
  test('persists undo history in the game session DTO', () {
    final session = GameSession(
      quiz: Quiz.empty(title: 'Quiz'),
      activeTopic: null,
      scorePointsForEasy: 5,
      scorePointsForHard: 10,
      teams: const [Team(name: 'Team A', score: 5)],
      topicsMetadata: const {},
      status: GameStatus.inGame,
      undoHistory: const [
        GameSessionUndoSnapshot(
          activeTopicId: null,
          teams: [Team(name: 'Team A', score: 0)],
          topicsMetadataById: {},
          status: GameStatus.inGame,
        ),
      ],
      redoHistory: const [
        GameSessionUndoSnapshot(
          activeTopicId: null,
          teams: [Team(name: 'Team A', score: 5)],
          topicsMetadataById: {},
          status: GameStatus.inGame,
        ),
      ],
    );

    final dto = GameSessionDto.fromDomain(session);

    expect(
      GameSessionDtoSchema.properties['undoHistoryJson']?.type,
      IsarType.string,
    );
    expect(
      GameSessionDtoSchema.properties['redoHistoryJson']?.type,
      IsarType.string,
    );
    final history = jsonDecode(dto.undoHistoryJson!) as List<dynamic>;
    final restoredSnapshot = GameSessionUndoSnapshot.fromJson(
      history.single as Map<String, dynamic>,
    );
    expect(restoredSnapshot.teams.single.score, 0);
    expect(restoredSnapshot.status, GameStatus.inGame);

    final redoHistory = jsonDecode(dto.redoHistoryJson!) as List<dynamic>;
    final restoredRedoSnapshot = GameSessionUndoSnapshot.fromJson(
      redoHistory.single as Map<String, dynamic>,
    );
    expect(restoredRedoSnapshot.teams.single.score, 5);
    expect(restoredRedoSnapshot.status, GameStatus.inGame);
  });

  test('persists question timer duration and shared countdown state', () {
    final session = GameSession(
      quiz: Quiz.empty(title: 'Timer'),
      activeTopic: null,
      scorePointsForEasy: 1,
      scorePointsForHard: 2,
      teams: const [],
      topicsMetadata: const {},
      status: GameStatus.inGame,
      questionTimerDurationSeconds: 90,
      questionTimerRemainingMilliseconds: 42500,
      questionTimerDeadlineEpochMilliseconds: 123456789,
    );

    final dto = GameSessionDto.fromDomain(session);

    expect(dto.zQuestionTimerDurationSeconds, 90);
    expect(dto.zzQuestionTimerRemainingMilliseconds, 42500);
    expect(dto.zzzQuestionTimerDeadlineEpochMilliseconds, 123456789);
    expect(
      GameSessionDtoSchema.properties['zQuestionTimerDurationSeconds']?.id,
      8,
    );
    expect(
      GameSessionDtoSchema
          .properties['zzQuestionTimerRemainingMilliseconds']
          ?.id,
      9,
    );
    expect(
      GameSessionDtoSchema
          .properties['zzzQuestionTimerDeadlineEpochMilliseconds']
          ?.id,
      10,
    );
  });
}
