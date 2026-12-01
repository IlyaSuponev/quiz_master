import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quiz_master/data/transfer/quiz_transfer_service.dart';
import 'package:quiz_master/domain/models/question.dart';
import 'package:quiz_master/l10n/generated/app_localizations.dart';
import 'package:quiz_master/presentations/screens/main/lists/import_preview_dialog.dart';

void main() {
  testWidgets('shows quiz contents and returns only checked quizzes', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1200, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final firstQuiz = QuizImportPreview(
      packageIndex: 0,
      quizIndex: 0,
      title: 'Keep this quiz',
      description: 'Description one',
      topics: const [],
      conflicts: const [],
    );
    final secondQuiz = QuizImportPreview(
      packageIndex: 0,
      quizIndex: 1,
      title: 'Skip this quiz',
      description: 'Description two',
      topics: const [
        QuizImportTopicPreview(
          title: 'Topic preview',
          description: 'Topic details',
          easyQuestion: QuizImportQuestionPreview(
            text: 'Image question',
            answer: 'Image answer',
            mediaType: QuestionMediaType.image,
            mediaFileName: 'diagram.png',
          ),
          hardQuestion: QuizImportQuestionPreview(
            text: 'Video question',
            answer: 'Video answer',
            mediaType: QuestionMediaType.video,
            mediaFileName: 'clip.mp4',
          ),
        ),
      ],
      conflicts: const [
        QuizImportConflict(
          kind: 'quiz',
          incomingName: 'Skip this quiz',
          existingName: 'Existing quiz',
        ),
      ],
    );
    final package = QuizPackagePreview(
      packageIndex: 0,
      fileName: 'selected.quizmaster',
      quizzes: [firstQuiz, secondQuiz],
    );

    Map<int, Set<int>>? selection;
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('en'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Builder(
          builder: (context) => Scaffold(
            body: Center(
              child: TextButton(
                onPressed: () async {
                  selection = await showDialog<Map<int, Set<int>>>(
                    context: context,
                    builder: (_) => ImportPreviewDialog(packages: [package]),
                  );
                },
                child: const Text('Open preview'),
              ),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Open preview'));
    await tester.pumpAndSettle();
    expect(find.text('Matches to review: 1'), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'Video question');
    await tester.pumpAndSettle();
    expect(find.text('Keep this quiz'), findsNothing);
    expect(find.text('Skip this quiz'), findsOneWidget);
    await tester.tap(find.byTooltip('Clear search'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Skip this quiz'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Topic preview'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Topic preview'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Image question'), findsOneWidget);
    expect(find.textContaining('Video question'), findsOneWidget);

    final secondQuizTile = find.ancestor(
      of: find.text('Skip this quiz'),
      matching: find.byType(ExpansionTile),
    );
    await tester.tap(
      find
          .descendant(of: secondQuizTile, matching: find.byType(Checkbox))
          .first,
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Import selected'));
    await tester.pumpAndSettle();

    expect(selection, {
      0: {0},
    });
  });
}
