import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quiz_master/domain/models/settings.dart';
import 'package:quiz_master/domain/respositories/settings_repository.dart';
import 'package:quiz_master/presentations/apps/app_localization_config.dart';
import 'package:quiz_master/presentations/controllers/settings_controller.dart';
import 'package:quiz_master/presentations/screens/main/settings_screen.dart';
import 'package:result_dart/result_dart.dart';

void main() {
  testWidgets('switches the settings screen to Russian immediately', (
    tester,
  ) async {
    final controller = SettingsController(
      repository: _InMemorySettingsRepository(),
      initialSettings: const Settings.system(),
    );

    await tester.pumpWidget(_SettingsTestApp(controller: controller));
    expect(find.text('QuizMaster - Settings'), findsOneWidget);

    await tester.tap(find.text('Russian'));
    await tester.pumpAndSettle();

    expect(controller.settings.languageCode, 'ru');
    expect(find.text('QuizMaster - Настройки'), findsOneWidget);

    final systemLanguageTile = find.byWidgetPredicate(
      (widget) => widget is RadioListTile<String?> && widget.value == null,
    );
    await tester.tap(systemLanguageTile);
    await tester.pumpAndSettle();

    expect(controller.settings.languageCode, isNull);
    expect(find.text('QuizMaster - Settings'), findsOneWidget);

    controller.dispose();
  });
}

class _SettingsTestApp extends StatelessWidget {
  const _SettingsTestApp({required this.controller});

  final SettingsController controller;

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: controller,
    builder: (context, _) => MaterialApp(
      locale: controller.settings.locale,
      localeResolutionCallback: resolveAppLocale,
      supportedLocales: appSupportedLocales,
      localizationsDelegates: appLocalizationDelegates,
      home: SettingsScreen(controller: controller),
    ),
  );
}

class _InMemorySettingsRepository implements SettingsRepository {
  @override
  Future<Result<Settings>> read() async => const Success(Settings.system());

  @override
  Future<Result<Settings>> save(Settings settings) async => Success(settings);
}
