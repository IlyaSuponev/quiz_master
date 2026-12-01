import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quiz_master/data/database/isar_database.dart';
import 'package:quiz_master/data/repositories/isar_game_session_repository.dart';
import 'package:quiz_master/domain/models/game_session.dart';
import 'package:quiz_master/domain/models/question.dart';
import 'package:quiz_master/domain/models/quiz.dart';
import 'package:quiz_master/domain/models/topic.dart';
import 'package:quiz_master/presentations/apps/app_localization_config.dart';
import 'package:quiz_master/presentations/screens/presentation/presentation_screen.dart';
import 'package:result_dart/result_dart.dart';

void main() {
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

    final darkTheme = ThemeData.dark(useMaterial3: true);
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
      darkTheme.colorScheme.onPrimary,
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
