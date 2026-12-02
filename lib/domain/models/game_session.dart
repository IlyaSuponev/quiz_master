import 'package:collection/collection.dart';
import 'package:quiz_master/domain/models/model.dart';
import 'package:quiz_master/domain/models/quiz.dart';
import 'package:quiz_master/domain/models/quiz_soundtrack.dart';
import 'package:quiz_master/domain/models/topic.dart';

enum GameStatus { inGame, finish }

enum QuestionMetadata { inGame, active, approved }

enum ActiveQuestionType { easy, hard, none }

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
    required this.hardQuestionMetadata,
  });

  TopicMetadata.init()
    : this(
        easyQuestionMetadata: QuestionMetadata.inGame,
        hardQuestionMetadata: QuestionMetadata.inGame,
      );

  TopicMetadata copy({
    QuestionMetadata? easyQuestionMetadata,
    QuestionMetadata? hardQuestionMetadata,
  }) => TopicMetadata(
    easyQuestionMetadata: easyQuestionMetadata ?? this.easyQuestionMetadata,
    hardQuestionMetadata: hardQuestionMetadata ?? this.hardQuestionMetadata,
  );

  TopicMetadata activate(ActiveQuestionType type) {
    if (type == ActiveQuestionType.none) {
      return this;
    }
    if (type == ActiveQuestionType.easy) {
      final hardState = hardQuestionMetadata == QuestionMetadata.active
          ? QuestionMetadata.approved
          : hardQuestionMetadata;
      return copy(
        easyQuestionMetadata: QuestionMetadata.active,
        hardQuestionMetadata: hardState,
      );
    }
    // type == ActiveQuestionType.hard
    final easyState = easyQuestionMetadata == QuestionMetadata.active
        ? QuestionMetadata.approved
        : easyQuestionMetadata;
    return copy(
      easyQuestionMetadata: easyState,
      hardQuestionMetadata: QuestionMetadata.active,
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

  const Team({required this.name, required this.score});

  Team copy({String? name, int? score}) =>
      Team(name: name ?? this.name, score: score ?? this.score);
}

class GameSessionUndoSnapshot {
  final int? activeTopicId;
  final List<Team> teams;
  final Map<int, TopicMetadata> topicsMetadataById;
  final GameStatus status;

  const GameSessionUndoSnapshot({
    required this.activeTopicId,
    required this.teams,
    required this.topicsMetadataById,
    required this.status,
  });

  factory GameSessionUndoSnapshot.capture(GameSession session) =>
      GameSessionUndoSnapshot(
        activeTopicId: session.activeTopic?.id,
        teams: List.unmodifiable(session.teams),
        topicsMetadataById: Map.unmodifiable({
          for (final entry in session.topicsMetadata.entries)
            entry.key.id: entry.value,
        }),
        status: session.status,
      );

  factory GameSessionUndoSnapshot.fromJson(Map<String, dynamic> json) {
    final topicsMetadataJson =
        json['topicsMetadata'] as Map<String, dynamic>? ?? const {};
    return GameSessionUndoSnapshot(
      activeTopicId: json['activeTopicId'] as int?,
      teams: List.unmodifiable(
        (json['teams'] as List<dynamic>? ?? const []).map((team) {
          final data = team as Map<String, dynamic>;
          return Team(
            name: data['name'] as String,
            score: data['score'] as int,
          );
        }),
      ),
      topicsMetadataById: Map.unmodifiable({
        for (final entry in topicsMetadataJson.entries)
          int.parse(entry.key): TopicMetadata(
            easyQuestionMetadata: QuestionMetadata.values.byName(
              (entry.value as Map<String, dynamic>)['easy'] as String,
            ),
            hardQuestionMetadata: QuestionMetadata.values.byName(
              (entry.value as Map<String, dynamic>)['hard'] as String,
            ),
          ),
      }),
      status: GameStatus.values.byName(json['status'] as String),
    );
  }

  Map<String, dynamic> toJson() => {
    'activeTopicId': activeTopicId,
    'teams': teams
        .map((team) => {'name': team.name, 'score': team.score})
        .toList(),
    'topicsMetadata': {
      for (final entry in topicsMetadataById.entries)
        entry.key.toString(): {
          'easy': entry.value.easyQuestionMetadata.name,
          'hard': entry.value.hardQuestionMetadata.name,
        },
    },
    'status': status.name,
  };
}

class GameSession extends Model {
  static const maxUndoHistoryLength = 20;
  static const defaultQuestionTimerDurationSeconds = 30;

  final Quiz quiz;
  final Topic? activeTopic;
  final int scorePointsForEasy;
  final int scorePointsForHard;
  final List<Team> teams;
  final Map<Topic, TopicMetadata> topicsMetadata;
  final GameStatus status;
  final List<GameSessionUndoSnapshot> undoHistory;
  final List<GameSessionUndoSnapshot> redoHistory;
  final int questionTimerDurationSeconds;
  final int questionTimerRemainingMilliseconds;
  final int? questionTimerDeadlineEpochMilliseconds;

  bool get isQuestionTimerRunning =>
      activeTopic != null && questionTimerDeadlineEpochMilliseconds != null;

  int questionTimerRemainingAt([DateTime? now]) {
    final deadline = questionTimerDeadlineEpochMilliseconds;
    if (deadline == null) {
      return questionTimerRemainingMilliseconds.clamp(0, 1 << 31).toInt();
    }
    return (deadline - (now ?? DateTime.now()).millisecondsSinceEpoch)
        .clamp(0, 1 << 31)
        .toInt();
  }

  const GameSession({
    required this.quiz,
    required this.activeTopic,
    required this.scorePointsForEasy,
    required this.scorePointsForHard,
    required this.teams,
    required this.topicsMetadata,
    required this.status,
    this.undoHistory = const [],
    this.redoHistory = const [],
    this.questionTimerDurationSeconds = defaultQuestionTimerDurationSeconds,
    this.questionTimerRemainingMilliseconds =
        defaultQuestionTimerDurationSeconds * 1000,
    this.questionTimerDeadlineEpochMilliseconds,
  }) : super(id: 1);

  GameSession.start({
    required this.quiz,
    required this.scorePointsForEasy,
    required this.scorePointsForHard,
    required List<String> teamNames,
    int questionTimerDurationSeconds = defaultQuestionTimerDurationSeconds,
  }) : questionTimerDurationSeconds = questionTimerDurationSeconds,
       questionTimerRemainingMilliseconds = questionTimerDurationSeconds * 1000,
       questionTimerDeadlineEpochMilliseconds = null,
       activeTopic = null,
       status = GameStatus.inGame,
       topicsMetadata = {},
       undoHistory = const [],
       redoHistory = const [],
       teams = teamNames.map((name) => Team(name: name, score: 0)).toList();

  GameSession copy({
    Quiz? quiz,
    Topic? Function()? activeTopicGenerator,
    int? scorePointsForEasy,
    int? scorePointsForHard,
    List<Team>? teams,
    Map<Topic, TopicMetadata>? topicsMetadata,
    GameStatus? status,
    List<GameSessionUndoSnapshot>? undoHistory,
    List<GameSessionUndoSnapshot>? redoHistory,
    int? questionTimerDurationSeconds,
    int? questionTimerRemainingMilliseconds,
    int? questionTimerDeadlineEpochMilliseconds,
    bool clearQuestionTimerDeadline = false,
  }) => GameSession(
    quiz: quiz ?? this.quiz,
    activeTopic: activeTopicGenerator == null
        ? activeTopic
        : activeTopicGenerator(),
    scorePointsForEasy: scorePointsForEasy ?? this.scorePointsForEasy,
    scorePointsForHard: scorePointsForHard ?? this.scorePointsForHard,
    teams: teams ?? this.teams,
    topicsMetadata: topicsMetadata ?? this.topicsMetadata,
    status: status ?? this.status,
    undoHistory: undoHistory ?? this.undoHistory,
    redoHistory: redoHistory ?? this.redoHistory,
    questionTimerDurationSeconds:
        questionTimerDurationSeconds ?? this.questionTimerDurationSeconds,
    questionTimerRemainingMilliseconds:
        questionTimerRemainingMilliseconds ??
        this.questionTimerRemainingMilliseconds,
    questionTimerDeadlineEpochMilliseconds: clearQuestionTimerDeadline
        ? null
        : questionTimerDeadlineEpochMilliseconds ??
              this.questionTimerDeadlineEpochMilliseconds,
  );

  bool get canUndo => undoHistory.isNotEmpty;
  bool get canRedo => redoHistory.isNotEmpty;

  GameSession withUndoSnapshot() {
    final history = [...undoHistory, GameSessionUndoSnapshot.capture(this)];
    if (history.length > maxUndoHistoryLength) {
      history.removeAt(0);
    }
    return copy(undoHistory: List.unmodifiable(history), redoHistory: const []);
  }

  GameSession undoLastAction() {
    if (!canUndo) return this;

    final currentSnapshot = GameSessionUndoSnapshot.capture(this);
    final redo = [...redoHistory, currentSnapshot];
    if (redo.length > maxUndoHistoryLength) redo.removeAt(0);

    return _restoreSnapshot(
      undoHistory.last,
      undoHistory: undoHistory.sublist(0, undoHistory.length - 1),
      redoHistory: redo,
    );
  }

  GameSession redoLastAction() {
    if (!canRedo) return this;

    final undo = [...undoHistory, GameSessionUndoSnapshot.capture(this)];
    if (undo.length > maxUndoHistoryLength) undo.removeAt(0);

    return _restoreSnapshot(
      redoHistory.last,
      undoHistory: undo,
      redoHistory: redoHistory.sublist(0, redoHistory.length - 1),
    );
  }

  GameSession _restoreSnapshot(
    GameSessionUndoSnapshot snapshot, {
    required List<GameSessionUndoSnapshot> undoHistory,
    required List<GameSessionUndoSnapshot> redoHistory,
  }) {
    final restoredTopicsMetadata = <Topic, TopicMetadata>{};
    for (final topic in quiz.topics) {
      final metadata = snapshot.topicsMetadataById[topic.id];
      if (metadata != null) restoredTopicsMetadata[topic] = metadata;
    }
    final restoredActiveTopic = snapshot.activeTopicId == null
        ? null
        : quiz.topics.firstWhereOrNull(
            (topic) => topic.id == snapshot.activeTopicId,
          );

    return copy(
      activeTopicGenerator: () => restoredActiveTopic,
      teams: snapshot.teams,
      topicsMetadata: restoredTopicsMetadata,
      status: snapshot.status,
      undoHistory: List.unmodifiable(undoHistory),
      redoHistory: List.unmodifiable(redoHistory),
    ).resetQuestionTimer();
  }

  GameSession startQuestionTimer({DateTime? now}) {
    if (activeTopic == null || status != GameStatus.inGame) return this;
    final startedAt = now ?? DateTime.now();
    var remaining = questionTimerRemainingAt(startedAt);
    if (remaining == 0) remaining = questionTimerDurationSeconds * 1000;
    return copy(
      questionTimerRemainingMilliseconds: remaining,
      questionTimerDeadlineEpochMilliseconds:
          startedAt.millisecondsSinceEpoch + remaining,
    );
  }

  GameSession pauseQuestionTimer({DateTime? now}) {
    if (questionTimerDeadlineEpochMilliseconds == null) return this;
    return copy(
      questionTimerRemainingMilliseconds: questionTimerRemainingAt(now),
      clearQuestionTimerDeadline: true,
    );
  }

  GameSession resetQuestionTimer() => copy(
    questionTimerRemainingMilliseconds: questionTimerDurationSeconds * 1000,
    clearQuestionTimerDeadline: true,
  );

  GameSession completeQuestionTimer() => copy(
    questionTimerRemainingMilliseconds: 0,
    clearQuestionTimerDeadline: true,
  );

  GameSession switchTopicMetadata({
    required Topic topic,
    required TopicMetadata meta,
  }) {
    final newMap = Map<Topic, TopicMetadata>.from(topicsMetadata);
    newMap[topic] = meta;
    return copy(topicsMetadata: newMap);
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
      quiz.topics.every(
        (topic) => topicsMetadata[topic]?.isFullApproved ?? false,
      );

  bool get canAnnounceWinner =>
      status == GameStatus.inGame &&
      haveCompletedAllQuestions &&
      teams.isNotEmpty;

  List<Team> get winners {
    if (teams.isEmpty) return const [];
    final highestScore = teams
        .map((team) => team.score)
        .reduce((highest, score) => score > highest ? score : highest);
    return teams.where((team) => team.score == highestScore).toList();
  }

  QuizSoundtrack? get endGameSoundtrack =>
      winners.length > 1 ? quiz.drawSoundtrack : quiz.winnerSoundtrack;
}
