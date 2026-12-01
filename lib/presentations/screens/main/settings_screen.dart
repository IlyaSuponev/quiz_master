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
  static const _systemLanguageValue = 'system';
  static const _seedColorValues = [
    Settings.defaultThemeSeedColorValue,
    0xFF3F51B5,
    0xFF0061A4,
    0xFF006A60,
    0xFF386A20,
    0xFF8C5000,
    0xFFBA1A1A,
    0xFF984061,
  ];

  bool _isSaving = false;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: titleBar(context: context, subtitle: l10n.settings),
      body: AnimatedBuilder(
        animation: widget.controller,
        builder: (context, _) {
          final settings = widget.controller.settings;
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              DropdownButtonFormField<ThemeMode>(
                key: const ValueKey('themeModeDropdown'),
                initialValue: settings.themeMode,
                isExpanded: true,
                decoration: InputDecoration(labelText: l10n.appearance),
                items: [
                  DropdownMenuItem(
                    value: ThemeMode.system,
                    child: Text(l10n.systemDefault),
                  ),
                  DropdownMenuItem(
                    value: ThemeMode.light,
                    child: Text(l10n.lightTheme),
                  ),
                  DropdownMenuItem(
                    value: ThemeMode.dark,
                    child: Text(l10n.darkTheme),
                  ),
                ],
                onChanged: _isSaving ? null : _setThemeMode,
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                key: const ValueKey('languageDropdown'),
                initialValue: settings.languageCode ?? _systemLanguageValue,
                isExpanded: true,
                decoration: InputDecoration(labelText: l10n.language),
                items: [
                  DropdownMenuItem(
                    value: _systemLanguageValue,
                    child: Text(l10n.systemLanguage),
                  ),
                  DropdownMenuItem(
                    value: 'en',
                    child: Text(l10n.englishLanguage),
                  ),
                  DropdownMenuItem(
                    value: 'ru',
                    child: Text(l10n.russianLanguage),
                  ),
                ],
                onChanged: _isSaving
                    ? null
                    : (value) => _setLanguageCode(
                        value == _systemLanguageValue ? null : value,
                      ),
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<int>(
                key: const ValueKey('themeSeedColorDropdown'),
                initialValue: settings.themeSeedColorValue,
                isExpanded: true,
                decoration: InputDecoration(labelText: l10n.themeSeedColor),
                items: _seedColorValues
                    .map(
                      (colorValue) => DropdownMenuItem(
                        value: colorValue,
                        child: Row(
                          children: [
                            CircleAvatar(
                              radius: 10,
                              backgroundColor: Color(colorValue),
                            ),
                            const SizedBox(width: 12),
                            Text(_hexColor(colorValue)),
                          ],
                        ),
                      ),
                    )
                    .toList(),
                onChanged: _isSaving ? null : _setThemeSeedColor,
              ),
              if (_isSaving) ...[
                const SizedBox(height: 12),
                const LinearProgressIndicator(),
              ],
            ],
          );
        },
      ),
    );
  }

  static String _hexColor(int colorValue) =>
      '#${(colorValue & 0x00FFFFFF).toRadixString(16).padLeft(6, '0').toUpperCase()}';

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

  Future<void> _setThemeSeedColor(int? colorValue) async {
    if (colorValue == null || _isSaving) return;
    setState(() => _isSaving = true);
    final result = await widget.controller.setThemeSeedColor(colorValue);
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
