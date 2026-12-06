import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quiz_master/data/database/isar_database.dart';
import 'package:quiz_master/data/repositories/isar_game_session_repository.dart';
import 'package:quiz_master/domain/models/game_session.dart';
import 'package:quiz_master/domain/models/presentation_style.dart';
import 'package:quiz_master/domain/models/question.dart';
import 'package:quiz_master/domain/models/quiz.dart';
import 'package:quiz_master/domain/models/topic.dart';
import 'package:quiz_master/presentations/apps/app_localization_config.dart';
import 'package:quiz_master/presentations/apps/app_theme.dart';
import 'package:quiz_master/presentations/apps/presentation_theme.dart';
import 'package:quiz_master/presentations/screens/presentation/presentation_screen.dart';
import 'package:result_dart/result_dart.dart';

void main() {
  testWidgets('native timer label is vertically centered in Russian', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1280, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final topic = Topic(
      id: 1,
      title: 'Тема',
      easyQuestion: const Question(text: 'Вопрос', answer: 'Ответ'),
      hardQuestion: const Question(text: 'Сложный вопрос', answer: 'Ответ'),
    );
    final repository = _InMemoryGameSessionRepository(
      GameSession(
        quiz: Quiz(title: 'Викторина', topics: {topic}),
        activeTopic: topic,
        scorePointsForEasy: 5,
        scorePointsForHard: 10,
        teams: const [],
        topicsMetadata: {
          topic: TopicMetadata(
            easyQuestionMetadata: QuestionMetadata.active,
            hardQuestionMetadata: QuestionMetadata.inGame,
          ),
        },
        status: GameStatus.inGame,
        questionTimerRemainingMilliseconds: 30000,
      ),
    );

    final theme = buildPresentationAppTheme(
      presentationStyle: const PresentationStyle(),
      brightness: Brightness.dark,
    );
    await tester.pumpWidget(
      MaterialApp(
        theme: theme,
        locale: const Locale('ru'),
        supportedLocales: appSupportedLocales,
        localizationsDelegates: appLocalizationDelegates,
        home: PresentationScreen(repo: repository),
      ),
    );
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pump();

    final labelRect = tester.getRect(find.text('Таймер вопроса'));
    final valueRect = tester.getRect(find.text('00:30'));
    expect((labelRect.center.dy - valueRect.center.dy).abs(), lessThan(1));
    expect(tester.takeException(), isNull);

    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('long topic titles expand cards without overflowing', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1280, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    const longTitle =
        'A very long topic title that wraps onto several lines without pushing '
        'the difficulty labels outside of its card';
    final topic = Topic(
      id: 1,
      title: longTitle,
      easyQuestion: const Question(text: 'Easy', answer: 'Answer'),
      hardQuestion: const Question(text: 'Hard', answer: 'Answer'),
    );
    final repository = _InMemoryGameSessionRepository(
      GameSession(
        quiz: Quiz(title: 'Quiz', topics: {topic}),
        activeTopic: null,
        scorePointsForEasy: 5,
        scorePointsForHard: 10,
        teams: const [],
        topicsMetadata: const {},
        status: GameStatus.inGame,
      ),
    );

    const presentationStyle = PresentationStyle(
      cardColorValue: 0xFF234567,
      cardTextColorValue: 0xFFFFFFFF,
      easyStatusColorValue: 0xFF0055AA,
      fontFamily: PresentationFontFamily.serif,
      topicTitleScale: 1.2,
    );
    final darkTheme = buildPresentationAppTheme(
      presentationStyle: presentationStyle,
      brightness: Brightness.dark,
    );
    final presentationTheme = darkTheme.extension<PresentationTheme>()!;
    await tester.pumpWidget(
      MaterialApp(
        theme: darkTheme,
        darkTheme: darkTheme,
        themeMode: ThemeMode.dark,
        locale: const Locale('en'),
        supportedLocales: appSupportedLocales,
        localizationsDelegates: appLocalizationDelegates,
        home: PresentationScreen(repo: repository),
      ),
    );
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pump();

    expect(find.text(longTitle), findsOneWidget);
    expect(
      tester.widget<Text>(find.text('Easy')).style?.color,
      presentationTheme.easyStatusTextColor,
    );
    expect(
      tester.widget<Text>(find.text(longTitle)).style?.color,
      presentationTheme.cardTextColor,
    );
    expect(
      tester.widget<Text>(find.text(longTitle)).style?.fontFamily,
      'serif',
    );
    expect(tester.takeException(), isNull);

    await tester.pumpWidget(const SizedBox.shrink());
  });
}

class _InMemoryGameSessionRepository extends IsarGameSessionRepository {
  _InMemoryGameSessionRepository(this.session)
    : super(db: IsarDatabase.instance);

  final GameSession session;

  @override
  Future<Result<GameSession>> read(int id) async => Success(session);
}
