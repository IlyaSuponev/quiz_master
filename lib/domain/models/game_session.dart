import 'package:quiz_master/domain/models/model.dart';
import 'package:quiz_master/domain/models/quiz.dart';
import 'package:quiz_master/domain/models/topic.dart';

enum GameStatus {
  inGame,
  finish
}

enum ApprovedQuestionOfTopic {
  none,
  easy,
  hard,
  all
}

enum ActiveQuestionType {
  easy,
  hard
}

class Team {
  final String name;
  final int score;

  const Team({required this.name, required this.score});

  Team copy({String? name, int? score}) => Team(
    name: name ?? this.name, 
    score: score ?? this.score
  );
}

class GameSession extends Model {
  final Quiz quiz;
  final Topic? activeTopic;
  final ActiveQuestionType activeQuestionType;
  final ApprovedQuestionOfTopic approvedQuestionsOfActiveTopic;
  final int scorePointsForEasy;
  final int scorePointsForHard;
  final List<Team> teams;
  final Set<Topic> approvedTopics;
  final GameStatus status;

  const GameSession({
    required this.quiz,
    required this.activeTopic,
    required this.activeQuestionType,
    required this.approvedQuestionsOfActiveTopic,
    required this.scorePointsForEasy,
    required this.scorePointsForHard,
    required this.teams,
    required this.approvedTopics,
    required this.status
  }): super(id: 1);

  GameSession.start({
    required this.quiz,
    required this.scorePointsForEasy,
    required this.scorePointsForHard,
    required List<String> teamNames,
  }): activeTopic = null, 
      status = GameStatus.inGame, 
      activeQuestionType = ActiveQuestionType.easy,
      approvedQuestionsOfActiveTopic = ApprovedQuestionOfTopic.none,
      approvedTopics = {},
      teams = teamNames.map((name) => Team(name: name, score: 0)).toList();

  GameSession copy({
    Quiz? quiz,
    final Topic? Function()? activeTopicGenerator,
    ActiveQuestionType? activeQuestionType,
    ApprovedQuestionOfTopic? approvedQuestionsOfActiveTopic,
    int? scorePointsForEasy,
    int? scorePointsForHard,
    List<Team>? teams,
    Set<Topic>? approvedTopics,
    GameStatus? status
  }) => GameSession(
    quiz: quiz ?? this.quiz, 
    activeTopic: activeTopicGenerator == null ? activeTopic : activeTopicGenerator(),
    scorePointsForEasy: scorePointsForEasy ?? this.scorePointsForEasy, 
    scorePointsForHard: scorePointsForHard ?? this.scorePointsForHard, 
    teams: teams ?? this.teams,
    activeQuestionType: activeQuestionType ?? this.activeQuestionType,
    approvedQuestionsOfActiveTopic: approvedQuestionsOfActiveTopic ?? this.approvedQuestionsOfActiveTopic,
    approvedTopics: approvedTopics ?? this.approvedTopics,
    status: status ?? this.status
  );
}