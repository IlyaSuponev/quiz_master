import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quiz_master/domain/models/game_session.dart';
import 'package:quiz_master/l10n/generated/app_localizations.dart';
import 'package:quiz_master/presentations/components/winner_announcement.dart';

void main() {
  testWidgets('displays the winning team and score', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: Locale('en'),
        home: Scaffold(
          body: WinnerAnnouncement(
            winners: [Team(name: 'Team Blue', score: 12)],
          ),
        ),
      ),
    );

    expect(find.text('Winner'), findsOneWidget);
    expect(find.text('Team Blue'), findsOneWidget);
    expect(find.text('12 points'), findsOneWidget);
  });

  testWidgets('displays numeric Russian points for all plural forms', (
    tester,
  ) async {
    for (final score in [1, 2, 5]) {
      await tester.pumpWidget(
        MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          locale: const Locale('ru'),
          home: Scaffold(
            body: WinnerAnnouncement(
              winners: [Team(name: 'Команда', score: score)],
            ),
          ),
        ),
      );

      final expected = switch (score) {
        1 => '1 очко',
        2 => '2 очка',
        _ => '5 очков',
      };
      expect(find.text(expected), findsOneWidget);
      expect(find.textContaining('#'), findsNothing);
    }
  });

  testWidgets('displays every team tied for first place', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: Locale('en'),
        home: Scaffold(
          body: WinnerAnnouncement(
            winners: [
              Team(name: 'Team Blue', score: 12),
              Team(name: 'Team Red', score: 12),
            ],
          ),
        ),
      ),
    );

    expect(find.text("It's a tie!"), findsOneWidget);
    expect(find.text('Team Blue'), findsOneWidget);
    expect(find.text('Team Red'), findsOneWidget);
    expect(find.text('12 points'), findsOneWidget);
  });
}
