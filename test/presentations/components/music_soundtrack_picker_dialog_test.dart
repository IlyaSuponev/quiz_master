import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quiz_master/data/repositories/isar_music_sample_repository.dart';
import 'package:quiz_master/domain/models/music_sample.dart';
import 'package:quiz_master/domain/models/quiz_soundtrack.dart';
import 'package:quiz_master/domain/music/music_pattern_soundtrack.dart';
import 'package:quiz_master/l10n/generated/app_localizations.dart';
import 'package:quiz_master/presentations/components/music_soundtrack_picker_dialog.dart';

void main() {
  testWidgets('selects saved samples and reusable patterns', (tester) async {
    final catalog = _FakeMusicSampleCatalog();
    QuizSoundtrack? selected;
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
                builder: (_) => MusicSoundtrackPickerDialog(catalog: catalog),
              ).then((value) => selected = value),
              child: const Text('Open picker'),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Open picker'));
    await tester.pumpAndSettle();
    expect(find.text('Kick'), findsOneWidget);
    expect(find.text('Saved beat'), findsOneWidget);

    await tester.tap(find.text('Kick'));
    await tester.pumpAndSettle();
    expect(selected?.fileId, 'kick-id');

    await tester.tap(find.text('Open picker'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Saved beat'));
    await tester.pumpAndSettle();
    expect(selected?.fileName, 'Saved beat');
    expect(selected?.pattern?.source, contains('K8'));
    expect(tester.takeException(), isNull);
  });

  testWidgets('can exclude patterns when selecting background music', (
    tester,
  ) async {
    final catalog = _FakeMusicSampleCatalog();
    QuizSoundtrack? selected;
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
                builder: (_) => MusicSoundtrackPickerDialog(
                  catalog: catalog,
                  allowPatterns: false,
                ),
              ).then((value) => selected = value),
              child: const Text('Open background picker'),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Open background picker'));
    await tester.pumpAndSettle();
    expect(find.text('Kick'), findsOneWidget);
    expect(find.text('Saved beat'), findsNothing);
    await tester.tap(find.text('Kick'));
    await tester.pumpAndSettle();
    expect(selected?.fileId, 'kick-id');
    expect(selected?.pattern, isNull);
    expect(tester.takeException(), isNull);
  });
}

class _FakeMusicSampleCatalog implements MusicSampleCatalog {
  @override
  Future<List<MusicSample>> readAll() async => [
    const MusicSample(
      id: 1,
      name: 'Kick',
      fileName: 'kick.wav',
      fileId: 'kick-id',
      builtInKey: 'kick',
    ),
    MusicSample(
      id: 2,
      name: 'Saved beat',
      fileName: 'pattern',
      fileId: null,
      pattern: MusicPatternSoundtrack(
        source: '''tempo 120
bars 1
K = kick
---
K8 . . . . . . . . . . . . . . .''',
        samples: {
          'kick': MusicPatternSample(fileName: 'kick.wav', fileId: 'kick-id'),
        },
      ),
    ),
  ];

  @override
  Future<MusicSample> savePattern({
    required String name,
    required MusicPatternSoundtrack pattern,
  }) => throw UnimplementedError();
}
