import 'package:quiz_master/domain/models/model.dart';
import 'package:quiz_master/domain/models/quiz.dart';
import 'package:quiz_master/domain/models/topic.dart';

enum GameStatus {
  inGame,
  finish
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
  final bool isActiveQuestionEasy; 
  final int scorePointsForEasy;
  final int scorePointsForHard;
  final List<Team> teams;
  final GameStatus status;

  const GameSession({
    required this.quiz,
    required this.activeTopic,
    required this.isActiveQuestionEasy,
    required this.scorePointsForEasy,
    required this.scorePointsForHard,
    required this.teams,
    required this.status
  }): super(id: 1);

  GameSession.start({
    required this.quiz,
    required this.scorePointsForEasy,
    required this.scorePointsForHard,
    required List<String> teamNames,
  }): isActiveQuestionEasy = false, 
      activeTopic = null, 
      status = GameStatus.inGame, 
      teams = teamNames.map((name) => Team(name: name, score: 0)).toList();

  GameSession copy({
    Quiz? quiz,
    final Topic? Function()? activeTopicGenerator,
    bool? isActiveQuestionEasy,
    int? scorePointsForEasy,
    int? scorePointsForHard,
    List<Team>? teams,
    GameStatus? status
  }) => GameSession(
    quiz: quiz ?? this.quiz, 
    activeTopic: activeTopicGenerator == null ? activeTopic : activeTopicGenerator(),
    isActiveQuestionEasy: isActiveQuestionEasy ?? this.isActiveQuestionEasy, 
    scorePointsForEasy: scorePointsForEasy ?? this.scorePointsForEasy, 
    scorePointsForHard: scorePointsForHard ?? this.scorePointsForHard, 
    teams: teams ?? this.teams,
    status: status ?? this.status
  );
}