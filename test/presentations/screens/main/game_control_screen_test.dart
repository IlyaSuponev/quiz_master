import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quiz_master/data/database/isar_database.dart';
import 'package:quiz_master/data/repositories/isar_game_session_repository.dart';
import 'package:quiz_master/domain/models/game_session.dart';
import 'package:quiz_master/domain/models/question.dart';
import 'package:quiz_master/domain/models/quiz.dart';
import 'package:quiz_master/domain/models/quiz_soundtrack.dart';
import 'package:quiz_master/domain/models/settings.dart';
import 'package:quiz_master/domain/models/topic.dart';
import 'package:quiz_master/presentations/apps/app_localization_config.dart';
import 'package:quiz_master/presentations/screens/main/game_control_screen.dart';
import 'package:quiz_master/presentations/services/presenter_shortcuts.dart';
import 'package:result_dart/result_dart.dart';

void main() {
  testWidgets('background music can be paused and resumed from the toolbar', (
    tester,
  ) async {
    final repository = _InMemoryGameSessionRepository(
      GameSession(
        quiz: Quiz(
          title: 'Quiz',
          topics: const {},
          backgroundSoundtrack: const QuizSoundtrack(
            fileName: 'music.mp3',
            fileId: 'invalid-file-id',
          ),
        ),
        activeTopic: null,
        scorePointsForEasy: 1,
        scorePointsForHard: 2,
        teams: const [],
        topicsMetadata: const {},
        status: GameStatus.inGame,
      ),
    );
    addTearDown(repository.dispose);

    await tester.pumpWidget(
      MaterialApp(
        supportedLocales: appSupportedLocales,
        localizationsDelegates: appLocalizationDelegates,
        home: GameControlScreen(repo: repository),
      ),
    );
    await tester.pumpAndSettle();

    final pauseButton = find.byKey(
      const ValueKey('toggleBackgroundMusicButton'),
    );
    expect(
      tester.widget<IconButton>(pauseButton).tooltip,
      'Pause background music',
    );

    await tester.tap(pauseButton);
    await tester.pumpAndSettle();
    expect(
      tester.widget<IconButton>(pauseButton).tooltip,
      'Resume background music',
    );

    await tester.tap(pauseButton);
    await tester.pumpAndSettle();
    expect(
      tester.widget<IconButton>(pauseButton).tooltip,
      'Pause background music',
    );
  });

  testWidgets('website presentation mode has a link-specific action label', (
    tester,
  ) async {
    final repository = _InMemoryGameSessionRepository(
      GameSession(
        quiz: Quiz(title: 'Quiz', topics: const {}),
        activeTopic: null,
        scorePointsForEasy: 1,
        scorePointsForHard: 2,
        teams: const [],
        topicsMetadata: const {},
        status: GameStatus.inGame,
      ),
    );
    addTearDown(repository.dispose);

    await tester.pumpWidget(
      MaterialApp(
        supportedLocales: appSupportedLocales,
        localizationsDelegates: appLocalizationDelegates,
        home: GameControlScreen(
          repo: repository,
          presentationMode: PresentationMode.website,
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Start website'), findsOneWidget);
  });

  testWidgets('uses readable colors for active questions in dark theme', (
    tester,
  ) async {
    const questionText = 'Active question';
    final topic = Topic(
      id: 1,
      title: 'Topic',
      easyQuestion: const Question(text: questionText, answer: 'Answer'),
      hardQuestion: const Question(
        text: 'Hard question',
        answer: 'Hard answer',
      ),
    );
    final repository = _InMemoryGameSessionRepository(
      GameSession(
        quiz: Quiz(title: 'Quiz', topics: {topic}),
        activeTopic: topic,
        scorePointsForEasy: 5,
        scorePointsForHard: 10,
        teams: const [Team(name: 'Team A', score: 0)],
        topicsMetadata: {
          topic: TopicMetadata(
            easyQuestionMetadata: QuestionMetadata.active,
            hardQuestionMetadata: QuestionMetadata.inGame,
          ),
        },
        status: GameStatus.inGame,
      ),
    );
    addTearDown(repository.dispose);
    final darkTheme = ThemeData.dark(useMaterial3: true);

    await tester.pumpWidget(
      MaterialApp(
        theme: darkTheme,
        darkTheme: darkTheme,
        themeMode: ThemeMode.dark,
        supportedLocales: appSupportedLocales,
        localizationsDelegates: appLocalizationDelegates,
        home: GameControlScreen(repo: repository),
      ),
    );
    await tester.pumpAndSettle();

    final activeQuestionFinder = find.text(questionText);
    final questionCardFinder = find.ancestor(
      of: activeQuestionFinder,
      matching: find.byType(Card),
    );
    expect(
      tester.widget<Card>(questionCardFinder).color,
      darkTheme.colorScheme.surfaceContainerHigh,
    );
    expect(
      tester.widget<Text>(activeQuestionFinder).style?.color,
      darkTheme.colorScheme.onSurface,
    );
    expect(
      tester.widget<Text>(find.text('Team A')).style?.color,
      darkTheme.colorScheme.onSurface,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'timer stays stopped until the host starts it for an active question',
    (tester) async {
      final topic = Topic(
        id: 1,
        title: 'Topic',
        easyQuestion: const Question(text: 'Question', answer: 'Answer'),
        hardQuestion: const Question(text: 'Hard question', answer: 'Answer'),
      );
      final repository = _InMemoryGameSessionRepository(
        GameSession.start(
          quiz: Quiz(title: 'Quiz', topics: {topic}),
          scorePointsForEasy: 1,
          scorePointsForHard: 2,
          teamNames: const ['Team'],
          questionTimerDurationSeconds: 30,
        ).copy(
          activeTopicGenerator: () => topic,
          topicsMetadata: {
            topic: TopicMetadata(
              easyQuestionMetadata: QuestionMetadata.active,
              hardQuestionMetadata: QuestionMetadata.inGame,
            ),
          },
        ),
      );
      addTearDown(repository.dispose);

      await tester.pumpWidget(
        MaterialApp(
          supportedLocales: appSupportedLocales,
          localizationsDelegates: appLocalizationDelegates,
          home: GameControlScreen(repo: repository),
        ),
      );
      await tester.pumpAndSettle();

      expect(repository.session.questionTimerDeadlineEpochMilliseconds, isNull);
      expect(find.byTooltip('Start timer'), findsOneWidget);
      await tester.tap(find.byTooltip('Start timer'));
      await tester.pump();
      expect(
        repository.session.questionTimerDeadlineEpochMilliseconds,
        isNotNull,
      );

      await tester.tap(find.byTooltip('Pause timer'));
      await tester.pump();
      expect(repository.session.questionTimerDeadlineEpochMilliseconds, isNull);
      expect(
        repository.session.questionTimerRemainingMilliseconds,
        greaterThan(0),
      );
      expect(
        repository.session.questionTimerRemainingMilliseconds,
        lessThanOrEqualTo(30000),
      );

      await tester.tap(find.byTooltip('Reset timer'));
      await tester.pump();
      expect(repository.session.questionTimerRemainingMilliseconds, 30000);
    },
  );

  testWidgets(
    'configured shortcuts toggle and reset the active question timer',
    (tester) async {
      final topic = Topic(
        id: 1,
        title: 'Topic',
        easyQuestion: const Question(text: 'Question', answer: 'Answer'),
        hardQuestion: const Question(text: 'Hard question', answer: 'Answer'),
      );
      final repository = _InMemoryGameSessionRepository(
        GameSession.start(
          quiz: Quiz(title: 'Quiz', topics: {topic}),
          scorePointsForEasy: 1,
          scorePointsForHard: 2,
          teamNames: const ['Team'],
          questionTimerDurationSeconds: 30,
        ).copy(
          activeTopicGenerator: () => topic,
          topicsMetadata: {
            topic: TopicMetadata(
              easyQuestionMetadata: QuestionMetadata.active,
              hardQuestionMetadata: QuestionMetadata.inGame,
            ),
          },
        ),
      );
      addTearDown(repository.dispose);
      final defaults = PresenterShortcutConfiguration.defaults();
      final shortcuts = defaults
          .copyWith(
            action: PresenterShortcutAction.toggleTimer,
            shortcut: PresenterShortcut(
              logicalKeyId: LogicalKeyboardKey.keyT.keyId,
            ),
          )
          .copyWith(
            action: PresenterShortcutAction.resetTimer,
            shortcut: PresenterShortcut(
              logicalKeyId: LogicalKeyboardKey.keyQ.keyId,
            ),
          );

      await tester.pumpWidget(
        MaterialApp(
          supportedLocales: appSupportedLocales,
          localizationsDelegates: appLocalizationDelegates,
          home: GameControlScreen(
            repo: repository,
            presenterShortcutsJson: shortcuts.toJson(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.sendKeyEvent(LogicalKeyboardKey.keyT);
      await tester.pumpAndSettle();
      expect(
        repository.session.questionTimerDeadlineEpochMilliseconds,
        isNotNull,
      );

      await tester.sendKeyEvent(LogicalKeyboardKey.keyT);
      await tester.pumpAndSettle();
      expect(repository.session.questionTimerDeadlineEpochMilliseconds, isNull);

      await tester.sendKeyEvent(LogicalKeyboardKey.keyQ);
      await tester.pumpAndSettle();
      expect(repository.session.questionTimerRemainingMilliseconds, 30000);
    },
  );

  testWidgets(
    'question activation shortcut follows focused question and timer is gated',
    (tester) async {
      final topic = Topic(
        id: 1,
        title: 'Topic',
        easyQuestion: const Question(text: 'Question', answer: 'Answer'),
        hardQuestion: const Question(text: 'Hard question', answer: 'Answer'),
      );
      final repository = _InMemoryGameSessionRepository(
        GameSession.start(
          quiz: Quiz(title: 'Quiz', topics: {topic}),
          scorePointsForEasy: 1,
          scorePointsForHard: 2,
          teamNames: const ['Team'],
          questionTimerDurationSeconds: 30,
        ),
      );
      addTearDown(repository.dispose);

      await tester.pumpWidget(
        MaterialApp(
          supportedLocales: appSupportedLocales,
          localizationsDelegates: appLocalizationDelegates,
          home: GameControlScreen(repo: repository),
        ),
      );
      await tester.pumpAndSettle();

      await tester.sendKeyEvent(LogicalKeyboardKey.space);
      await tester.pumpAndSettle();
      expect(repository.session.questionTimerDeadlineEpochMilliseconds, isNull);

      final questionLabel = find.text('Easy question');
      Focus.of(tester.element(questionLabel)).requestFocus();
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pumpAndSettle();
      expect(repository.session.activeTopic, topic);
    },
  );

  testWidgets('Escape shortcut closes an active question', (tester) async {
    final topic = Topic(
      id: 1,
      title: 'Topic',
      easyQuestion: const Question(text: 'Question', answer: 'Answer'),
      hardQuestion: const Question(text: 'Hard question', answer: 'Answer'),
    );
    final repository = _InMemoryGameSessionRepository(
      GameSession.start(
        quiz: Quiz(title: 'Quiz', topics: {topic}),
        scorePointsForEasy: 1,
        scorePointsForHard: 2,
        teamNames: const ['Team'],
      ).copy(
        activeTopicGenerator: () => topic,
        topicsMetadata: {
          topic: TopicMetadata(
            easyQuestionMetadata: QuestionMetadata.active,
            hardQuestionMetadata: QuestionMetadata.inGame,
          ),
        },
      ),
    );
    addTearDown(repository.dispose);

    await tester.pumpWidget(
      MaterialApp(
        supportedLocales: appSupportedLocales,
        localizationsDelegates: appLocalizationDelegates,
        home: GameControlScreen(repo: repository),
      ),
    );
    await tester.pumpAndSettle();

    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();
    expect(repository.session.activeTopic, isNull);
    expect(repository.session.questionTimerDeadlineEpochMilliseconds, isNull);
  });

  testWidgets('Ctrl+Z undoes and Ctrl+Y or Ctrl+Shift+Z redoes', (
    tester,
  ) async {
    final beforeChange = const GameSessionUndoSnapshot(
      activeTopicId: null,
      teams: [Team(name: 'Team A', score: 0)],
      topicsMetadataById: {},
      status: GameStatus.inGame,
    );
    final repository = _InMemoryGameSessionRepository(
      GameSession(
        quiz: Quiz.empty(title: 'Quiz'),
        activeTopic: null,
        scorePointsForEasy: 5,
        scorePointsForHard: 10,
        teams: const [Team(name: 'Team A', score: 1)],
        topicsMetadata: const {},
        status: GameStatus.inGame,
        undoHistory: [beforeChange],
      ),
    );
    addTearDown(repository.dispose);

    await tester.pumpWidget(
      MaterialApp(
        supportedLocales: appSupportedLocales,
        localizationsDelegates: appLocalizationDelegates,
        home: GameControlScreen(repo: repository),
      ),
    );
    await tester.pumpAndSettle();

    await _pressShortcut(tester, LogicalKeyboardKey.keyZ);
    await tester.pumpAndSettle();
    expect(repository.session.teams.single.score, 0);
    expect(repository.session.canRedo, isTrue);

    await _pressShortcut(tester, LogicalKeyboardKey.keyY);
    await tester.pumpAndSettle();
    expect(repository.session.teams.single.score, 1);
    expect(repository.session.canRedo, isFalse);

    await _pressShortcut(tester, LogicalKeyboardKey.keyZ);
    await tester.pumpAndSettle();
    await _pressShortcut(tester, LogicalKeyboardKey.keyZ, shift: true);
    await tester.pumpAndSettle();
    expect(repository.session.teams.single.score, 1);
  });
}

Future<void> _pressShortcut(
  WidgetTester tester,
  LogicalKeyboardKey key, {
  bool shift = false,
}) async {
  await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
  if (shift) await tester.sendKeyDownEvent(LogicalKeyboardKey.shiftLeft);
  await tester.sendKeyDownEvent(key);
  await tester.sendKeyUpEvent(key);
  if (shift) await tester.sendKeyUpEvent(LogicalKeyboardKey.shiftLeft);
  await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
}

class _InMemoryGameSessionRepository extends IsarGameSessionRepository {
  _InMemoryGameSessionRepository(this.session)
    : super(db: IsarDatabase.instance);

  GameSession session;
  final _updates = StreamController<GameSession>.broadcast();

  @override
  Stream<Result<List<GameSession>>> watch() async* {
    yield Success([session]);
    yield* _updates.stream.map((updated) => Success([updated]));
  }

  @override
  Future<Result<GameSession>> update(GameSession model) async {
    session = model;
    _updates.add(model);
    return Success(model);
  }

  Future<void> dispose() => _updates.close();
}
