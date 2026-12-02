import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quiz_master/data/repositories/isar_music_sample_repository.dart';
import 'package:quiz_master/domain/models/music_sample.dart';
import 'package:quiz_master/domain/models/quiz_soundtrack.dart';
import 'package:quiz_master/domain/music/music_pattern_soundtrack.dart';
import 'package:quiz_master/l10n/generated/app_localizations.dart';
import 'package:quiz_master/presentations/components/music_pattern_editor_dialog.dart';

void main() {
  testWidgets('selects a ready sample and rejects invalid notation', (
    tester,
  ) async {
    QuizSoundtrack? savedPattern;
    final catalog = _FakeMusicSampleCatalog();
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('en'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Builder(
          builder: (context) => Scaffold(
            body: TextButton(
              onPressed: () => showDialog<QuizSoundtrack>(
                context: context,
                builder: (_) =>
                    MusicPatternEditorDialog(sampleCatalog: catalog),
              ).then((pattern) => savedPattern = pattern),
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

    await tester.ensureVisible(find.text('Choose sample'));
    await tester.tap(find.text('Choose sample'));
    await tester.pumpAndSettle();
    expect(find.text('Kick'), findsOneWidget);
    await tester.tap(find.text('Kick'));
    await tester.pumpAndSettle();
    expect(find.text('kick.wav'), findsOneWidget);

    await tester.tap(find.text('Save pattern for reuse'));
    await tester.pumpAndSettle();
    expect(savedPattern?.pattern?.samples['kick']?.fileId, 'builtin-kick.wav');
    expect(catalog.savedPattern?.source, savedPattern?.pattern?.source);
    expect(catalog.savedName, 'Custom pattern');
    expect(tester.takeException(), isNull);
  });
}

class _FakeMusicSampleCatalog implements MusicSampleCatalog {
  MusicPatternSoundtrack? savedPattern;
  String? savedName;

  @override
  Future<MusicSample> savePattern({
    required String name,
    required MusicPatternSoundtrack pattern,
  }) async {
    savedName = name;
    savedPattern = pattern;
    return MusicSample(
      id: 2,
      name: name,
      fileName: 'pattern',
      fileId: null,
      pattern: pattern,
    );
  }

  @override
  Future<List<MusicSample>> readAll() async => const [
    MusicSample(
      id: 1,
      name: 'Kick',
      fileName: 'kick.wav',
      fileId: 'builtin-kick.wav',
      builtInKey: 'kick',
    ),
  ];
}
