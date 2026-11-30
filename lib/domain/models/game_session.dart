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
  
  bool get isFullApproved =>
      easyQuestionMetadata == QuestionMetadata.approved &&
      hardQuestionMetadata == QuestionMetadata.approved;

  ActiveQuestionType get activeQuestionType {
    if (easyQuestionMetadata == QuestionMetadata.active) {
      return ActiveQuestionType.easy;
    }
    if (hardQuestionMetadata == QuestionMetadata.active) {
      return ActiveQuestionType.hard;
    }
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

  TopicMetadata activate(ActiveQuestionType type) {
    if (type == ActiveQuestionType.none) {
      return this;
    }
    if (type == ActiveQuestionType.easy) {
      final hardState = hardQuestionMetadata == QuestionMetadata.active ? QuestionMetadata.approved : hardQuestionMetadata;
      return copy(
        easyQuestionMetadata: QuestionMetadata.active,
        hardQuestionMetadata: hardState
      );
    }
    // type == ActiveQuestionType.hard
    final easyState = easyQuestionMetadata == QuestionMetadata.active ? QuestionMetadata.approved : easyQuestionMetadata;
    return copy(
      easyQuestionMetadata: easyState,
      hardQuestionMetadata: QuestionMetadata.active
    );
  }

  TopicMetadata approve(ActiveQuestionType type) {
    if (type == ActiveQuestionType.none) {
      return this;
    }
    if (type == ActiveQuestionType.easy) {
      return copy(easyQuestionMetadata: QuestionMetadata.approved);
    }
    return copy(hardQuestionMetadata: QuestionMetadata.approved);
  }

  TopicMetadata approveActive() {
    if (easyQuestionMetadata == QuestionMetadata.active) {
      return approve(ActiveQuestionType.easy);
    }
    if (hardQuestionMetadata == QuestionMetadata.active) {
      return approve(ActiveQuestionType.hard);
    }
    return this;
  }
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
    Topic? Function()? activeTopicGenerator,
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

  bool get haveCompletedAllQuestions =>
      quiz.topics.isNotEmpty &&
      quiz.topics.every((topic) => topicsMetadata[topic]?.isFullApproved ?? false);

  bool get canAnnounceWinner =>
      status == GameStatus.inGame && haveCompletedAllQuestions && teams.isNotEmpty;

  List<Team> get winners {
    if (teams.isEmpty) return const [];
    final highestScore = teams
        .map((team) => team.score)
        .reduce((highest, score) => score > highest ? score : highest);
    return teams.where((team) => team.score == highestScore).toList();
  }
}
