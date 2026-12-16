import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quiz_master/presentations/apps/app_localization_config.dart';
import 'package:quiz_master/presentations/components/about_app_button.dart';

void main() {
  testWidgets('shows app name and developer and opens dependency licenses', (
    tester,
  ) async {
    await tester.pumpWidget(const _AboutButtonTestApp(locale: Locale('en')));

    await tester.tap(find.byKey(const ValueKey('aboutAppButton')));
    await tester.pumpAndSettle();

    expect(find.text('QuizMaster'), findsOneWidget);
    expect(find.text('Version: 3.0.0'), findsOneWidget);
    expect(find.text('Developer: Ilya Suponev'), findsOneWidget);
    expect(find.text('Copyright © 2026 Ilya Suponev'), findsOneWidget);
    expect(find.text('View licenses'), findsOneWidget);
    expect(find.byType(Image), findsOneWidget);

    await tester.tap(find.text('View licenses'));
    await tester.pumpAndSettle();

    expect(find.byType(LicensePage), findsOneWidget);
  });

  testWidgets('localizes the about action and developer label', (tester) async {
    await tester.pumpWidget(const _AboutButtonTestApp(locale: Locale('ru')));

    expect(find.byTooltip('О программе'), findsOneWidget);
    await tester.tap(find.byTooltip('О программе'));
    await tester.pumpAndSettle();

    expect(find.text('Версия: 3.0.0'), findsOneWidget);
    expect(find.text('Разработчик: Илья Супонев'), findsOneWidget);
    expect(find.text('© 2026 Илья Супонев'), findsOneWidget);
    expect(find.text('Посмотреть лицензии'), findsOneWidget);
  });
}

class _AboutButtonTestApp extends StatelessWidget {
  const _AboutButtonTestApp({required this.locale});

  final Locale locale;

  @override
  Widget build(BuildContext context) => MaterialApp(
    locale: locale,
    supportedLocales: appSupportedLocales,
    localizationsDelegates: appLocalizationDelegates,
    home: Scaffold(
      appBar: AppBar(actions: const [AboutAppButton()]),
      body: const SizedBox.shrink(),
    ),
  );
}
