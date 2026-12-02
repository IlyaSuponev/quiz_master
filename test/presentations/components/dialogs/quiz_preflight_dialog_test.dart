import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quiz_master/data/services/quiz_preflight_checker.dart';
import 'package:quiz_master/l10n/generated/app_localizations.dart';
import 'package:quiz_master/presentations/components/dialogs/quiz_preflight_dialog.dart';

void main() {
  testWidgets('shows quiz warnings and returns the continue decision', (
    tester,
  ) async {
    bool? decision;
    const report = QuizPreflightReport([
      QuizPreflightIssue(type: QuizPreflightIssueType.noTopics),
      QuizPreflightIssue(
        type: QuizPreflightIssueType.emptyQuestion,
        topicTitle: 'History',
        difficulty: QuizQuestionDifficulty.easy,
      ),
    ]);
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('en'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Builder(
          builder: (context) => Scaffold(
            body: TextButton(
              onPressed: () => showDialog<bool>(
                context: context,
                builder: (_) => const QuizPreflightDialog(report: report),
              ).then((value) => decision = value),
              child: const Text('Open preflight'),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Open preflight'));
    await tester.pumpAndSettle();
    expect(find.text('Review quiz before starting'), findsOneWidget);
    expect(find.text('This quiz has no topics.'), findsOneWidget);
    expect(
      find.text('The Easy question in “History” is empty.'),
      findsOneWidget,
    );

    await tester.tap(find.text('Continue anyway'));
    await tester.pumpAndSettle();
    expect(decision, isTrue);
    expect(tester.takeException(), isNull);
  });
}
