import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quiz_master/domain/models/game_session.dart';
import 'package:quiz_master/domain/models/quiz.dart';
import 'package:quiz_master/l10n/generated/app_localizations.dart';
import 'package:quiz_master/presentations/components/dialogs/game_setup_dialog.dart';

void main() {
  testWidgets('opens with team names in the selected language', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('ru'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: Builder(
            builder: (context) => ElevatedButton(
              onPressed: () => showDialog<void>(
                context: context,
                builder: (_) =>
                    GameSetupDialog(quiz: Quiz.empty(title: 'Тест')),
              ),
              child: const Text('Open setup'),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Open setup'));
    await tester.pumpAndSettle();

    expect(find.text('Настройка игры: Тест'), findsOneWidget);
    final inputValues = tester
        .widgetList<EditableText>(find.byType(EditableText))
        .map((editableText) => editableText.controller.text);
    expect(inputValues, contains('Команда 1'));
    expect(inputValues, contains('Команда 2'));
  });

  testWidgets('sets question timer duration when starting the game', (
    tester,
  ) async {
    GameSession? preparedSession;
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('en'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Builder(
          builder: (context) => Scaffold(
            body: ElevatedButton(
              onPressed: () => showDialog<GameSession>(
                context: context,
                builder: (_) =>
                    GameSetupDialog(quiz: Quiz.empty(title: 'Timer')),
              ).then((session) => preparedSession = session),
              child: const Text('Open setup'),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Open setup'));
    await tester.pumpAndSettle();
    await tester.tap(
      find.byKey(const ValueKey('questionTimerDurationDropdown')),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('60 seconds').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Start').last);
    await tester.pumpAndSettle();

    expect(preparedSession?.questionTimerDurationSeconds, 60);
    expect(preparedSession?.questionTimerRemainingMilliseconds, 60000);
    expect(preparedSession?.questionTimerDeadlineEpochMilliseconds, isNull);
  });
}
