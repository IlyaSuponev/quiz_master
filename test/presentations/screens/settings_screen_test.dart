import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_colorpicker/flutter_colorpicker.dart';
import 'package:quiz_master/domain/models/settings.dart';
import 'package:quiz_master/domain/respositories/settings_repository.dart';
import 'package:quiz_master/presentations/apps/app_localization_config.dart';
import 'package:quiz_master/presentations/controllers/settings_controller.dart';
import 'package:quiz_master/presentations/screens/main/settings_screen.dart';
import 'package:result_dart/result_dart.dart';

void main() {
  testWidgets('projector auto-start defaults off and can be enabled', (
    tester,
  ) async {
    final repository = _InMemorySettingsRepository();
    final controller = SettingsController(
      repository: repository,
      initialSettings: const Settings.system(),
    );

    await tester.pumpWidget(_SettingsTestApp(controller: controller));
    expect(controller.settings.autoStartProjector, isFalse);
    expect(
      tester
          .widget<SwitchListTile>(
            find.byKey(const ValueKey('autoStartProjectorSwitch')),
          )
          .value,
      isFalse,
    );

    await tester.tap(find.byKey(const ValueKey('autoStartProjectorSwitch')));
    await tester.pumpAndSettle();

    expect(controller.settings.autoStartProjector, isTrue);
    expect(repository.savedSettings?.autoStartProjector, isTrue);
    controller.dispose();
  });

  testWidgets('duration limits can be set to values or unlimited', (
    tester,
  ) async {
    final controller = SettingsController(
      repository: _InMemorySettingsRepository(),
      initialSettings: const Settings.system(),
    );

    await tester.pumpWidget(_SettingsTestApp(controller: controller));
    expect(find.text('System settings'), findsOneWidget);
    expect(find.text('Game settings'), findsOneWidget);

    await tester.tap(
      find.byKey(const ValueKey('startSoundtrackLimitDropdown')),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Unlimited').last);
    await tester.pumpAndSettle();
    expect(
      controller.settings.startSoundtrackMaxDurationSeconds,
      Settings.unlimitedSoundtrackDurationSeconds,
    );

    final questionLimitFinder = find.byKey(
      const ValueKey('questionSoundtrackLimitDropdown'),
    );
    await tester.ensureVisible(questionLimitFinder);
    await tester.pumpAndSettle();
    await tester.tap(questionLimitFinder);
    await tester.pumpAndSettle();
    await tester.tap(find.text('5 sec').last);
    await tester.pumpAndSettle();
    expect(controller.settings.questionSoundtrackMaxDurationSeconds, 5);

    final endLimitFinder = find.byKey(
      const ValueKey('endSoundtrackLimitDropdown'),
    );
    await tester.ensureVisible(endLimitFinder);
    await tester.pumpAndSettle();
    await tester.tap(endLimitFinder);
    await tester.pumpAndSettle();
    await tester.tap(find.text('20 sec').last);
    await tester.pumpAndSettle();
    expect(controller.settings.endSoundtrackMaxDurationSeconds, 20);

    final fadeOutFinder = find.byKey(
      const ValueKey('soundtrackFadeOutDropdown'),
    );
    await tester.ensureVisible(fadeOutFinder);
    await tester.pumpAndSettle();
    await tester.tap(fadeOutFinder);
    await tester.pumpAndSettle();
    await tester.tap(find.text('3 sec').last);
    await tester.pumpAndSettle();
    expect(controller.settings.soundtrackFadeOutDurationSeconds, 3);
    controller.dispose();
  });

  testWidgets('switches the settings screen to Russian immediately', (
    tester,
  ) async {
    final controller = SettingsController(
      repository: _InMemorySettingsRepository(),
      initialSettings: const Settings.system(),
    );

    await tester.pumpWidget(_SettingsTestApp(controller: controller));
    expect(find.text('QuizMaster - Settings'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('themeModeDropdown')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Dark').last);
    await tester.pumpAndSettle();
    expect(controller.settings.themeMode, ThemeMode.dark);

    await tester.tap(find.byKey(const ValueKey('languageDropdown')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Russian').last);
    await tester.pumpAndSettle();

    expect(controller.settings.languageCode, 'ru');
    expect(find.text('QuizMaster - Настройки'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('languageDropdown')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Как в системе').last);
    await tester.pumpAndSettle();

    expect(controller.settings.languageCode, isNull);
    expect(find.text('QuizMaster - Settings'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('themeSeedColorPicker')));
    await tester.pumpAndSettle();
    expect(find.byType(ColorPicker), findsOneWidget);
    await tester.enterText(find.byType(TextField).last, '#006A60');
    await tester.pumpAndSettle();
    await tester.tap(find.text('Save').last);
    await tester.pumpAndSettle();
    expect(controller.settings.themeSeedColorValue, 0xFF006A60);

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
  Settings? savedSettings;

  @override
  Future<Result<Settings>> read() async => const Success(Settings.system());

  @override
  Future<Result<Settings>> save(Settings settings) async {
    savedSettings = settings;
    return Success(settings);
  }
}
