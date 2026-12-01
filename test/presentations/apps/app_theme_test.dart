import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quiz_master/domain/models/quiz.dart';
import 'package:quiz_master/presentations/apps/app_theme.dart';
import 'package:quiz_master/presentations/components/cards/quiz_card.dart';
import 'package:quiz_master/presentations/components/title_bar.dart';

void main() {
  test('builds light and dark Material 3 themes from the selected seed', () {
    const seedColor = Color(0xFF006A60);
    final lightTheme = buildAppTheme(
      seedColor: seedColor,
      brightness: Brightness.light,
    );
    final darkTheme = buildAppTheme(
      seedColor: seedColor,
      brightness: Brightness.dark,
    );
    final alternateTheme = buildAppTheme(
      seedColor: const Color(0xFFBA1A1A),
      brightness: Brightness.light,
    );

    expect(lightTheme.useMaterial3, isTrue);
    expect(lightTheme.colorScheme.brightness, Brightness.light);
    expect(darkTheme.colorScheme.brightness, Brightness.dark);
    expect(
      lightTheme.colorScheme.primary,
      isNot(alternateTheme.colorScheme.primary),
    );
    expect(
      lightTheme.appBarTheme.backgroundColor,
      lightTheme.colorScheme.primaryContainer,
    );
    expect(
      darkTheme.appBarTheme.foregroundColor,
      darkTheme.colorScheme.onPrimaryContainer,
    );
  });

  testWidgets('title bar and quiz play action use seed colors', (tester) async {
    final theme = buildAppTheme(
      seedColor: const Color(0xFFBA1A1A),
      brightness: Brightness.light,
    );
    await tester.pumpWidget(
      MaterialApp(
        theme: theme,
        home: Builder(
          builder: (context) => Scaffold(
            appBar: titleBar(context: context),
            body: QuizCard.play(
              model: Quiz.empty(title: 'Quiz'),
              onPlay: (_) {},
            ),
          ),
        ),
      ),
    );

    expect(
      tester.widget<AppBar>(find.byType(AppBar)).backgroundColor,
      theme.colorScheme.primaryContainer,
    );
    expect(
      tester.widget<Icon>(find.byIcon(Icons.play_arrow)).color,
      theme.colorScheme.primary,
    );
  });
}
