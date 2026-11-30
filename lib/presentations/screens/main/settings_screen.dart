import 'package:flutter/material.dart';
import 'package:quiz_master/domain/models/settings.dart';
import 'package:quiz_master/l10n/generated/app_localizations.dart';
import 'package:quiz_master/presentations/components/title_bar.dart';
import 'package:quiz_master/presentations/controllers/settings_controller.dart';
import 'package:result_dart/result_dart.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key, required this.controller});

  final SettingsController controller;

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _isSaving = false;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: titleBar(context: context, subtitle: l10n.settings),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(l10n.appearance, style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 8),
          AnimatedBuilder(
            animation: widget.controller,
            builder: (context, _) => RadioGroup<ThemeMode>(
              groupValue: widget.controller.settings.themeMode,
              onChanged: (mode) {
                if (!_isSaving) _setThemeMode(mode);
              },
              child: Column(
                children: [
                  RadioListTile<ThemeMode>(
                    value: ThemeMode.system,
                    title: Text(l10n.systemDefault),
                    subtitle: Text(l10n.followDeviceAppearance),
                  ),
                  RadioListTile<ThemeMode>(
                    value: ThemeMode.light,
                    title: Text(l10n.lightTheme),
                  ),
                  RadioListTile<ThemeMode>(
                    value: ThemeMode.dark,
                    title: Text(l10n.darkTheme),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),
          Text(l10n.language, style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 8),
          AnimatedBuilder(
            animation: widget.controller,
            builder: (context, _) => RadioGroup<String?>(
              groupValue: widget.controller.settings.languageCode,
              onChanged: (languageCode) {
                if (!_isSaving) _setLanguageCode(languageCode);
              },
              child: Column(
                children: [
                  RadioListTile<String?>(
                    value: null,
                    title: Text(l10n.systemLanguage),
                  ),
                  RadioListTile<String?>(
                    value: 'en',
                    title: Text(l10n.englishLanguage),
                  ),
                  RadioListTile<String?>(
                    value: 'ru',
                    title: Text(l10n.russianLanguage),
                  ),
                ],
              ),
            ),
          ),
          if (_isSaving) const LinearProgressIndicator(),
        ],
      ),
    );
  }

  Future<void> _setThemeMode(ThemeMode? mode) async {
    if (mode == null || _isSaving) return;
    setState(() => _isSaving = true);
    final result = await widget.controller.setThemeMode(mode);
    if (!mounted) return;
    setState(() => _isSaving = false);
    _showSaveError(result);
  }

  Future<void> _setLanguageCode(String? languageCode) async {
    if (_isSaving) return;
    setState(() => _isSaving = true);
    final result = await widget.controller.setLanguageCode(languageCode);
    if (!mounted) return;
    setState(() => _isSaving = false);
    _showSaveError(result);
  }

  void _showSaveError(Result<Settings> result) {
    result.fold((_) {}, (error) {
      final l10n = AppLocalizations.of(context)!;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(l10n.couldNotSaveSettings(error.toString())),
          backgroundColor: Theme.of(context).colorScheme.error,
        ),
      );
    });
  }
}
