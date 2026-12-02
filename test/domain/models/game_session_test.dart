import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:quiz_master/domain/models/game_session.dart';
import 'package:quiz_master/domain/models/question.dart';
import 'package:quiz_master/domain/models/quiz.dart';
import 'package:quiz_master/domain/models/quiz_soundtrack.dart';
import 'package:quiz_master/domain/models/topic.dart';

void main() {
  group('GameSession completion and winner', () {
    final topicA = Topic(
      id: 1,
      title: 'Topic A',
      easyQuestion: const Question(id: 1, text: 'Easy A', answer: 'A'),
      hardQuestion: const Question(id: 2, text: 'Hard A', answer: 'A'),
    );
    final topicB = Topic(
      id: 2,
      title: 'Topic B',
      easyQuestion: const Question(id: 3, text: 'Easy B', answer: 'B'),
      hardQuestion: const Question(id: 4, text: 'Hard B', answer: 'B'),
    );

    GameSession sessionWith({
      required Map<Topic, TopicMetadata> metadata,
      Quiz? quiz,
      List<Team> teams = const [
        Team(name: 'Team A', score: 5),
        Team(name: 'Team B', score: 10),
      ],
    }) => GameSession(
      quiz: quiz ?? Quiz(title: 'Quiz', topics: {topicA, topicB}),
      activeTopic: null,
      scorePointsForEasy: 1,
      scorePointsForHard: 2,
      teams: teams,
      topicsMetadata: metadata,
      status: GameStatus.inGame,
    );

    final completedTopic = TopicMetadata(
      easyQuestionMetadata: QuestionMetadata.approved,
      hardQuestionMetadata: QuestionMetadata.approved,
    );

    test('requires every question of every topic to be approved', () {
      final session = sessionWith(
        metadata: {
          topicA: completedTopic,
          topicB: TopicMetadata(
            easyQuestionMetadata: QuestionMetadata.approved,
            hardQuestionMetadata: QuestionMetadata.inGame,
          ),
        },
      );

      expect(session.haveCompletedAllQuestions, isFalse);
      expect(session.canAnnounceWinner, isFalse);
    });

    test('allows announcement after all questions are approved', () {
      final session = sessionWith(
        metadata: {topicA: completedTopic, topicB: completedTopic},
      );

      expect(session.haveCompletedAllQuestions, isTrue);
      expect(session.canAnnounceWinner, isTrue);
      expect(session.winners.map((team) => team.name), ['Team B']);
    });

    test('selects the winner or draw soundtrack based on the result', () {
      const winnerSoundtrack = QuizSoundtrack(fileName: 'winner.mp3');
      const drawSoundtrack = QuizSoundtrack(fileName: 'draw.mp3');
      final quiz = Quiz(
        title: 'Quiz',
        topics: {topicA, topicB},
        winnerSoundtrack: winnerSoundtrack,
        drawSoundtrack: drawSoundtrack,
      );

      final winnerSession = sessionWith(
        quiz: quiz,
        metadata: {topicA: completedTopic, topicB: completedTopic},
      );
      final drawSession = sessionWith(
        quiz: quiz,
        metadata: {topicA: completedTopic, topicB: completedTopic},
        teams: const [
          Team(name: 'Team A', score: 10),
          Team(name: 'Team B', score: 10),
        ],
      );

      expect(winnerSession.endGameSoundtrack, winnerSoundtrack);
      expect(drawSession.endGameSoundtrack, drawSoundtrack);
    });

    test('returns all teams tied for the highest score', () {
      final session = sessionWith(
        metadata: {topicA: completedTopic, topicB: completedTopic},
        teams: const [
          Team(name: 'Team A', score: 10),
          Team(name: 'Team B', score: 10),
          Team(name: 'Team C', score: 5),
        ],
      );

      expect(session.winners.map((team) => team.name), ['Team A', 'Team B']);
    });

    test('undo restores score and the question completed with that score', () {
      final initial = sessionWith(metadata: {topicA: TopicMetadata.init()});
      final activeMetadata = TopicMetadata(
        easyQuestionMetadata: QuestionMetadata.active,
        hardQuestionMetadata: QuestionMetadata.inGame,
      );
      final activeSession = initial
          .withUndoSnapshot()
          .copy(activeTopicGenerator: () => topicA)
          .switchTopicMetadata(topic: topicA, meta: activeMetadata);
      final scoredSession = activeSession.withUndoSnapshot().copy(
        activeTopicGenerator: () => null,
        teams: [
          activeSession.teams.first.copy(score: 6),
          activeSession.teams.last,
        ],
        topicsMetadata: {topicA: activeMetadata.approveActive()},
      );

      final restored = scoredSession.undoLastAction();

      expect(restored.teams.first.score, 5);
      expect(restored.activeTopic?.id, topicA.id);
      expect(
        restored.topicsMetadata[topicA]?.easyQuestionMetadata,
        QuestionMetadata.active,
      );
      expect(restored.canUndo, isTrue);

      final restoredBeforeActivation = restored.undoLastAction();
      expect(restoredBeforeActivation.activeTopic, isNull);
      expect(restoredBeforeActivation.teams.first.score, 5);
      expect(
        restoredBeforeActivation.topicsMetadata[topicA]?.easyQuestionMetadata,
        QuestionMetadata.inGame,
      );
      expect(restoredBeforeActivation.canUndo, isFalse);
      expect(restoredBeforeActivation.canRedo, isTrue);

      final redoneActivation = restoredBeforeActivation.redoLastAction();
      expect(redoneActivation.activeTopic?.id, topicA.id);
      expect(redoneActivation.teams.first.score, 5);

      final redoneScore = redoneActivation.redoLastAction();
      expect(redoneScore.activeTopic, isNull);
      expect(redoneScore.teams.first.score, 6);
      expect(
        redoneScore.topicsMetadata[topicA]?.easyQuestionMetadata,
        QuestionMetadata.approved,
      );
      expect(redoneScore.canRedo, isFalse);
      expect(redoneScore.canUndo, isTrue);
    });

    test('a new action after undo clears the redo history', () {
      final initial = sessionWith(metadata: const {});
      final changed = initial.withUndoSnapshot().copy(
        teams: [initial.teams.first.copy(score: 15)],
      );
      final undone = changed.undoLastAction();
      expect(undone.canRedo, isTrue);

      final nextAction = undone.withUndoSnapshot().copy(
        teams: [undone.teams.first.copy(score: 20)],
      );

      expect(nextAction.canRedo, isFalse);
      expect(nextAction.canUndo, isTrue);
    });

    test('undo restores the game status after announcing winners', () {
      final session = sessionWith(
        metadata: {topicA: completedTopic, topicB: completedTopic},
      );
      final finished = session.withUndoSnapshot().copy(
        status: GameStatus.finish,
      );

      final restored = finished.undoLastAction();

      expect(restored.status, GameStatus.inGame);
      expect(restored.canAnnounceWinner, isTrue);
    });

    test('undo snapshots survive JSON serialization', () {
      final session = sessionWith(
        metadata: {
          topicA: TopicMetadata(
            easyQuestionMetadata: QuestionMetadata.active,
            hardQuestionMetadata: QuestionMetadata.approved,
          ),
        },
      ).copy(activeTopicGenerator: () => topicA);
      final snapshot = GameSessionUndoSnapshot.capture(session);
      final decoded =
          jsonDecode(jsonEncode(snapshot.toJson())) as Map<String, dynamic>;

      final restored = GameSessionUndoSnapshot.fromJson(decoded);

      expect(restored.activeTopicId, topicA.id);
      expect(restored.teams.map((team) => team.score), [5, 10]);
      expect(
        restored.topicsMetadataById[topicA.id]?.easyQuestionMetadata,
        QuestionMetadata.active,
      );
      expect(
        restored.topicsMetadataById[topicA.id]?.hardQuestionMetadata,
        QuestionMetadata.approved,
      );
      expect(restored.status, GameStatus.inGame);
    });

    test('question timer starts manually, pauses, resumes, and resets', () {
      final timerSession =
          GameSession.start(
            quiz: Quiz(title: 'Timer', topics: {topicA}),
            scorePointsForEasy: 1,
            scorePointsForHard: 2,
            teamNames: const ['Team'],
            questionTimerDurationSeconds: 60,
          ).copy(
            activeTopicGenerator: () => topicA,
            topicsMetadata: {
              topicA: TopicMetadata(
                easyQuestionMetadata: QuestionMetadata.active,
                hardQuestionMetadata: QuestionMetadata.inGame,
              ),
            },
          );
      final origin = DateTime.fromMillisecondsSinceEpoch(1000);
      expect(timerSession.questionTimerRemainingMilliseconds, 60000);
      expect(timerSession.isQuestionTimerRunning, isFalse);

      final running = timerSession.startQuestionTimer(now: origin);
      expect(running.questionTimerDeadlineEpochMilliseconds, 61000);
      expect(running.questionTimerRemainingAt(origin), 60000);
      expect(running.isQuestionTimerRunning, isTrue);

      final paused = running.pauseQuestionTimer(
        now: DateTime.fromMillisecondsSinceEpoch(10000),
      );
      expect(paused.questionTimerDeadlineEpochMilliseconds, isNull);
      expect(paused.questionTimerRemainingMilliseconds, 51000);
      expect(paused.isQuestionTimerRunning, isFalse);

      final resumed = paused.startQuestionTimer(
        now: DateTime.fromMillisecondsSinceEpoch(20000),
      );
      expect(resumed.questionTimerDeadlineEpochMilliseconds, 71000);
      expect(
        resumed.questionTimerRemainingAt(
          DateTime.fromMillisecondsSinceEpoch(71000),
        ),
        0,
      );

      final reset = resumed.resetQuestionTimer();
      expect(reset.questionTimerDeadlineEpochMilliseconds, isNull);
      expect(reset.questionTimerRemainingMilliseconds, 60000);
      expect(reset.isQuestionTimerRunning, isFalse);
    });

    test('keeps only the most recent 20 undo snapshots', () {
      var session = sessionWith(metadata: const {});
      for (
        var score = 1;
        score <= GameSession.maxUndoHistoryLength + 3;
        score++
      ) {
        session = session.withUndoSnapshot().copy(
          teams: [Team(name: 'Team A', score: score)],
        );
      }

      expect(session.undoHistory, hasLength(GameSession.maxUndoHistoryLength));
      for (var i = 0; i < GameSession.maxUndoHistoryLength; i++) {
        session = session.undoLastAction();
      }

      expect(session.canUndo, isFalse);
      expect(session.teams.single.score, 3);
    });
  });
}
