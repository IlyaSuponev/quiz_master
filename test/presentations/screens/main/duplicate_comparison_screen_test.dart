import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quiz_master/domain/models/question.dart';
import 'package:quiz_master/domain/models/quiz.dart';
import 'package:quiz_master/domain/models/topic.dart';
import 'package:quiz_master/l10n/generated/app_localizations.dart';
import 'package:quiz_master/presentations/screens/main/duplicate_comparison_screen.dart';

void main() {
  Future<void> pumpComparison(WidgetTester tester, Widget screen) async {
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('en'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: screen,
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('refreshes question comparison and clears match status', (
    tester,
  ) async {
    final first = Question(id: 1, text: 'Same question', answer: 'A');
    final second = Question(id: 2, text: 'Same question', answer: 'B');

    await pumpComparison(
      tester,
      DuplicateComparisonScreen.questions(
        first: first,
        second: second,
        noAttachment: 'No attachment',
        onEditFirst: () async => first.copy(text: 'Edited question'),
        onEditSecond: () async => null,
      ),
    );

    expect(
      find.text(
        'These items still match by title/text. The possible-copy warning remains.',
      ),
      findsOneWidget,
    );
    await tester.scrollUntilVisible(
      find.text('Edit first'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.text('Edit first'));
    await tester.pumpAndSettle();

    expect(find.text('Edited question'), findsWidgets);
    expect(
      find.text(
        'The title/text no longer matches. The possible-copy warning is resolved.',
      ),
      findsOneWidget,
    );
  });

  testWidgets('retains warning when edited topic still matches', (
    tester,
  ) async {
    final first = _topic(1, 'Same topic');
    final second = _topic(2, 'Same topic');

    await pumpComparison(
      tester,
      DuplicateComparisonScreen.topics(
        first: first,
        second: second,
        noAttachment: 'No attachment',
        onEditFirst: () async => first.copy(description: 'Changed description'),
        onEditSecond: () async => null,
      ),
    );

    await tester.scrollUntilVisible(
      find.text('Edit first'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.text('Edit first'));
    await tester.pumpAndSettle();

    expect(find.text('Changed description'), findsOneWidget);
    await tester.drag(find.byType(ListView), const Offset(0, 1000));
    await tester.pumpAndSettle();
    expect(
      find.text(
        'These items still match by title/text. The possible-copy warning remains.',
      ),
      findsOneWidget,
    );
  });

  testWidgets('refreshes quiz comparison after a saved edit', (tester) async {
    final first = Quiz.empty(id: 1, title: 'Same quiz');
    final second = Quiz.empty(id: 2, title: 'Same quiz');

    await pumpComparison(
      tester,
      DuplicateComparisonScreen.quizzes(
        first: first,
        second: second,
        noTopics: 'No topics',
        noAttachment: 'No attachment',
        onEditFirst: () async => first.copy(description: 'Updated description'),
        onEditSecond: () async => null,
      ),
    );

    await tester.scrollUntilVisible(
      find.text('Edit first'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.text('Edit first'));
    await tester.pumpAndSettle();

    expect(find.text('Updated description'), findsOneWidget);
    expect(
      find.text(
        'These items still match by title/text. The possible-copy warning remains.',
      ),
      findsOneWidget,
    );
  });

  testWidgets('leaves the warning visible when edit is cancelled', (
    tester,
  ) async {
    final first = Quiz.empty(id: 1, title: 'Same quiz');
    final second = Quiz.empty(id: 2, title: 'Same quiz');

    await pumpComparison(
      tester,
      DuplicateComparisonScreen.quizzes(
        first: first,
        second: second,
        noTopics: 'No topics',
        noAttachment: 'No attachment',
        onEditFirst: () async => null,
        onEditSecond: () async => null,
      ),
    );

    await tester.scrollUntilVisible(
      find.text('Edit first'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.text('Edit first'));
    await tester.pumpAndSettle();

    expect(
      find.text(
        'These items still match by title/text. The possible-copy warning remains.',
      ),
      findsOneWidget,
    );
  });
}

Topic _topic(int id, String title) => Topic(
  id: id,
  title: title,
  description: 'Original description',
  easyQuestion: Question(text: 'Easy', answer: 'A'),
  hardQuestion: Question(text: 'Hard', answer: 'B'),
);
