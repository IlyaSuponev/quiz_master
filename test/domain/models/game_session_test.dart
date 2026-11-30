import 'package:flutter_test/flutter_test.dart';
import 'package:quiz_master/domain/models/game_session.dart';
import 'package:quiz_master/domain/models/question.dart';
import 'package:quiz_master/domain/models/quiz.dart';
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
      List<Team> teams = const [
        Team(name: 'Team A', score: 5),
        Team(name: 'Team B', score: 10),
      ],
    }) => GameSession(
      quiz: Quiz(title: 'Quiz', topics: {topicA, topicB}),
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
  });
}
