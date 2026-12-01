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
}
