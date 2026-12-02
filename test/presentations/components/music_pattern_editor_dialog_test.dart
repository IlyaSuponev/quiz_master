import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quiz_master/l10n/generated/app_localizations.dart';
import 'package:quiz_master/presentations/components/music_pattern_editor_dialog.dart';

void main() {
  testWidgets('shows parse errors and requires a sample for each declaration', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('en'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Builder(
          builder: (context) => Scaffold(
            body: TextButton(
              onPressed: () => showDialog<void>(
                context: context,
                builder: (_) => const MusicPatternEditorDialog(),
              ),
              child: const Text('Open editor'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Open editor'));
    await tester.pumpAndSettle();
    expect(find.text('Music pattern'), findsOneWidget);
    expect(find.text('kick'), findsOneWidget);

    await tester.enterText(find.byType(TextField).last, 'tempo 900');
    await tester.pumpAndSettle();
    expect(find.text('Pattern syntax is invalid'), findsOneWidget);

    await tester.enterText(find.byType(TextField).last, '''tempo 120
bars 1
K = kick
---
K8 . . . . . . . . . . . . . . .''');
    await tester.pumpAndSettle();
    expect(find.text('Pattern syntax is invalid'), findsNothing);
    expect(find.text('No sample selected'), findsOneWidget);

    await tester.tap(find.text('Save pattern'));
    await tester.pumpAndSettle();
    expect(find.text('Choose an audio sample for: kick'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
