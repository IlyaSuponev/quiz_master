import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quiz_master/domain/models/presentation_style.dart';
import 'package:quiz_master/domain/models/settings.dart';
import 'package:quiz_master/domain/respositories/settings_repository.dart';
import 'package:quiz_master/presentations/controllers/settings_controller.dart';
import 'package:result_dart/result_dart.dart';

void main() {
  group('SettingsController', () {
    test('persists the selected theme and notifies listeners', () async {
      final repository = _InMemorySettingsRepository();
      final controller = SettingsController(
        repository: repository,
        initialSettings: const Settings.system(),
      );
      var notifications = 0;
      controller.addListener(() => notifications++);

      final result = await controller.setThemeMode(ThemeMode.dark);

      expect(result.isSuccess(), isTrue);
      expect(repository.savedSettings?.themeMode, ThemeMode.dark);
      expect(controller.settings.themeMode, ThemeMode.dark);
      expect(notifications, 1);

      controller.dispose();
    });
    test(
      'persists the selected theme seed color and preserves other settings',
      () async {
        final repository = _InMemorySettingsRepository();
        final controller = SettingsController(
          repository: repository,
          initialSettings: const Settings(
            themeMode: ThemeMode.dark,
            languageCode: 'ru',
          ),
        );
        var notifications = 0;
        controller.addListener(() => notifications++);

        final result = await controller.setThemeSeedColor(0xFF006A60);

        expect(result.isSuccess(), isTrue);
        expect(repository.savedSettings?.themeSeedColorValue, 0xFF006A60);
        expect(repository.savedSettings?.themeMode, ThemeMode.dark);
        expect(repository.savedSettings?.languageCode, 'ru');
        expect(notifications, 1);

        controller.dispose();
      },
    );

    test(
      'persists projector auto-start and preserves other settings',
      () async {
        final repository = _InMemorySettingsRepository();
        final controller = SettingsController(
          repository: repository,
          initialSettings: const Settings(
            themeMode: ThemeMode.dark,
            languageCode: 'ru',
            themeSeedColorValue: 0xFF006A60,
          ),
        );
        var notifications = 0;
        controller.addListener(() => notifications++);

        final result = await controller.setAutoStartProjector(true);

        expect(result.isSuccess(), isTrue);
        expect(repository.savedSettings?.autoStartProjector, isTrue);
        expect(repository.savedSettings?.themeMode, ThemeMode.dark);
        expect(repository.savedSettings?.languageCode, 'ru');
        expect(repository.savedSettings?.themeSeedColorValue, 0xFF006A60);
        expect(notifications, 1);
        controller.dispose();
      },
    );

    test('persists both soundtrack duration limits', () async {
      final repository = _InMemorySettingsRepository();
      final controller = SettingsController(
        repository: repository,
        initialSettings: const Settings.system(),
      );

      await controller.setStartSoundtrackMaxDurationSeconds(0);
      await controller.setSoundtrackFadeOutDurationSeconds(3);
      await controller.setQuestionSoundtrackMaxDurationSeconds(5);
      await controller.setEndSoundtrackMaxDurationSeconds(20);

      expect(
        controller.settings.startSoundtrackMaxDurationSeconds,
        Settings.unlimitedSoundtrackDurationSeconds,
      );
      expect(controller.settings.questionSoundtrackMaxDurationSeconds, 5);
      expect(controller.settings.endSoundtrackMaxDurationSeconds, 20);
      expect(controller.settings.soundtrackFadeOutDurationSeconds, 3);
      expect(repository.savedSettings, controller.settings);
      controller.dispose();
    });

    test(
      'persists presentation style and preserves it in later settings updates',
      () async {
        final repository = _InMemorySettingsRepository();
        final controller = SettingsController(
          repository: repository,
          initialSettings: const Settings.system(),
        );
        const style = PresentationStyle(
          seedColorValue: 0xFF235789,
          questionScale: 1.3,
          cardCornerRadius: 22,
        );

        await controller.setPresentationStyle(style);
        await controller.setQuestionSoundtrackMaxDurationSeconds(7);

        expect(controller.settings.presentationStyle, style);
        expect(repository.savedSettings?.presentationStyle, style);
        controller.dispose();
      },
    );

    test(
      'persists presentation mode and preserves it in later updates',
      () async {
        final repository = _InMemorySettingsRepository();
        final controller = SettingsController(
          repository: repository,
          initialSettings: const Settings.system(),
        );

        await controller.setPresentationMode(PresentationMode.website);
        await controller.setThemeMode(ThemeMode.dark);

        expect(controller.settings.presentationMode, PresentationMode.website);
        expect(
          repository.savedSettings?.presentationMode,
          PresentationMode.website,
        );
        expect(controller.settings.themeMode, ThemeMode.dark);
        controller.dispose();
      },
    );

    test(
      'persists presenter shortcuts and preserves them in later updates',
      () async {
        final repository = _InMemorySettingsRepository();
        final controller = SettingsController(
          repository: repository,
          initialSettings: const Settings.system(),
        );
        const shortcuts = '{"activateQuestion":{"key":13}}';

        await controller.setPresenterShortcutsJson(shortcuts);
        await controller.setThemeMode(ThemeMode.dark);

        expect(controller.settings.presenterShortcutsJson, shortcuts);
        expect(repository.savedSettings?.presenterShortcutsJson, shortcuts);
        expect(controller.settings.themeMode, ThemeMode.dark);
        controller.dispose();
      },
    );

    test('persists the selected language without changing the theme', () async {
      final repository = _InMemorySettingsRepository();
      final controller = SettingsController(
        repository: repository,
        initialSettings: const Settings.system(),
      );
      var notifications = 0;
      controller.addListener(() => notifications++);

      final result = await controller.setLanguageCode('ru');

      expect(result.isSuccess(), isTrue);
      expect(repository.savedSettings?.languageCode, 'ru');
      expect(controller.settings.locale, const Locale('ru'));
      expect(controller.settings.themeMode, ThemeMode.system);
      expect(notifications, 1);

      controller.dispose();
    });
  });
}

class _InMemorySettingsRepository implements SettingsRepository {
  Settings? savedSettings;

  @override
  Future<Result<Settings>> read() async =>
      Success(savedSettings ?? const Settings.system());

  @override
  Future<Result<Settings>> save(Settings settings) async {
    savedSettings = settings;
    return Success(settings);
  }
}
