import 'package:quiz_master/domain/models/model.dart';
import 'package:quiz_master/domain/models/quiz.dart';
import 'package:quiz_master/domain/models/topic.dart';

enum GameStatus {
  inGame,
  finish
}

enum QuestionMetadata {
  inGame,
  active,
  approved
}

enum ActiveQuestionType {
  easy,
  hard,
  none
}

class TopicMetadata {
  final QuestionMetadata easyQuestionMetadata;
  final QuestionMetadata hardQuestionMetadata;
  
  ActiveQuestionType get activeQuestionType {
    if (easyQuestionMetadata == QuestionMetadata.active) return ActiveQuestionType.easy;
    if (hardQuestionMetadata == QuestionMetadata.active) return ActiveQuestionType.hard;
    return ActiveQuestionType.none;
  }

  TopicMetadata({
    required this.easyQuestionMetadata,
    required this.hardQuestionMetadata
  });

  TopicMetadata.init(): this(
    easyQuestionMetadata: QuestionMetadata.inGame,
    hardQuestionMetadata: QuestionMetadata.inGame
  );

  TopicMetadata copy({
    QuestionMetadata? easyQuestionMetadata,
    QuestionMetadata? hardQuestionMetadata
  }) => TopicMetadata(
    easyQuestionMetadata: easyQuestionMetadata ?? this.easyQuestionMetadata,
    hardQuestionMetadata: hardQuestionMetadata ?? this.hardQuestionMetadata
  );

  TopicMetadata switchEasyQuestionMetadata(QuestionMetadata metadata) => copy(
    easyQuestionMetadata: metadata
  );
  TopicMetadata switchHardQuestionMetadata(QuestionMetadata metadata) => copy(
    hardQuestionMetadata: metadata
  );
  TopicMetadata switchQuestionMetadataByType(
    bool isEasy, 
    QuestionMetadata metadata
  ) => isEasy ? switchEasyQuestionMetadata(metadata) : switchHardQuestionMetadata(metadata);
}

class Team {
  final String name;
  final int score;

  const Team({
    required this.name, 
    required this.score
  });

  Team copy({String? name, int? score}) => Team(
    name: name ?? this.name, 
    score: score ?? this.score
  );
}

class GameSession extends Model {
  final Quiz quiz;
  final Topic? activeTopic;
  final int scorePointsForEasy;
  final int scorePointsForHard;
  final List<Team> teams;
  final Map<Topic, TopicMetadata> topicsMetadata;
  final GameStatus status;

  const GameSession({
    required this.quiz,
    required this.activeTopic,
    required this.scorePointsForEasy,
    required this.scorePointsForHard,
    required this.teams,
    required this.topicsMetadata,
    required this.status
  }): super(id: 1);

  GameSession.start({
    required this.quiz,
    required this.scorePointsForEasy,
    required this.scorePointsForHard,
    required List<String> teamNames,
  }): activeTopic = null, 
      status = GameStatus.inGame,
      topicsMetadata = {},
      teams = teamNames.map((name) => Team(name: name, score: 0)).toList();

  GameSession copy({
    Quiz? quiz,
    final Topic? Function()? activeTopicGenerator,
    int? scorePointsForEasy,
    int? scorePointsForHard,
    List<Team>? teams,
    Map<Topic, TopicMetadata>? topicsMetadata,
    GameStatus? status
  }) => GameSession(
    quiz: quiz ?? this.quiz, 
    activeTopic: activeTopicGenerator == null ? activeTopic : activeTopicGenerator(),
    scorePointsForEasy: scorePointsForEasy ?? this.scorePointsForEasy, 
    scorePointsForHard: scorePointsForHard ?? this.scorePointsForHard, 
    teams: teams ?? this.teams,
    topicsMetadata: topicsMetadata ?? this.topicsMetadata,
    status: status ?? this.status
  );

  GameSession switchTopicMetadata({
    required Topic topic,
    required TopicMetadata meta
  }) {
    final newMap = Map<Topic, TopicMetadata>.from(topicsMetadata);
    newMap[topic] = meta;
    return copy(
      topicsMetadata: newMap
    );
  }

  ActiveQuestionType get activeQuestionType {
    final t = activeTopic;
    if (t != null) {
      final meta = topicsMetadata[t];
      if (meta != null) return meta.activeQuestionType;
    }
    return ActiveQuestionType.none;
  }
}
