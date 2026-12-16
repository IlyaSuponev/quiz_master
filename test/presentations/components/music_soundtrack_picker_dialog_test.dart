import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quiz_master/data/repositories/isar_music_sample_repository.dart';
import 'package:quiz_master/domain/models/music_sample.dart';
import 'package:quiz_master/domain/models/quiz_soundtrack.dart';
import 'package:quiz_master/l10n/generated/app_localizations.dart';
import 'package:quiz_master/presentations/components/music_soundtrack_picker_dialog.dart';

void main() {
  testWidgets('selects uploaded audio from the library only', (tester) async {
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
    expect(find.text('Uploaded sound'), findsOneWidget);
    expect(find.text('Legacy pattern'), findsNothing);
    expect(find.text('Kick'), findsNothing);
    expect(find.text('Choose audio file…'), findsNothing);

    await tester.tap(find.text('Uploaded sound'));
    await tester.pumpAndSettle();
    expect(selected?.fileId, 'uploaded-id');
    expect(tester.takeException(), isNull);
  });

  testWidgets('background music also uses uploaded library audio', (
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
                builder: (_) => MusicSoundtrackPickerDialog(catalog: catalog),
              ).then((value) => selected = value),
              child: const Text('Open background picker'),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Open background picker'));
    await tester.pumpAndSettle();
    expect(find.text('Uploaded sound'), findsOneWidget);
    expect(find.text('Legacy pattern'), findsNothing);
    await tester.tap(find.text('Uploaded sound'));
    await tester.pumpAndSettle();
    expect(selected?.fileId, 'uploaded-id');
    expect(tester.takeException(), isNull);
  });
}

class _FakeMusicSampleCatalog implements MusicSampleCatalog {
  @override
  Future<List<MusicSample>> readAll() async => [
    const MusicSample(
      id: 1,
      name: 'Uploaded sound',
      fileName: 'uploaded.mp3',
      fileId: 'uploaded-id',
    ),
    MusicSample(
      id: 2,
      name: 'Legacy pattern',
      fileName: 'pattern',
      fileId: null,
    ),
  ];
}
