import 'package:flutter/material.dart';
import 'package:flutter_colorpicker/flutter_colorpicker.dart';
import 'package:quiz_master/domain/models/presentation_style.dart';
import 'package:quiz_master/domain/models/settings.dart';
import 'package:quiz_master/l10n/generated/app_localizations.dart';
import 'package:quiz_master/presentations/components/presentation_style_editor.dart';
import 'package:quiz_master/presentations/components/presenter_shortcuts_editor.dart';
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
              _settingsBlock(
                title: l10n.systemSettings,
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
                  InputDecorator(
                    decoration: InputDecoration(
                      labelText: l10n.themeSeedColor,
                      border: const OutlineInputBorder(),
                    ),
                    child: InkWell(
                      key: const ValueKey('themeSeedColorPicker'),
                      onTap: _isSaving ? null : _chooseThemeSeedColor,
                      borderRadius: BorderRadius.circular(4),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 4),
                        child: Row(
                          children: [
                            CircleAvatar(
                              radius: 12,
                              backgroundColor: settings.themeSeedColor,
                            ),
                            const SizedBox(width: 12),
                            Text(_hexColor(settings.themeSeedColorValue)),
                            const Spacer(),
                            const Icon(Icons.colorize),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              _settingsBlock(
                title: l10n.gameSettings,
                children: [
                  DropdownButtonFormField<PresentationMode>(
                    key: const ValueKey('presentationModeDropdown'),
                    initialValue: settings.presentationMode,
                    isExpanded: true,
                    decoration: InputDecoration(
                      labelText: l10n.presentationModeLabel,
                    ),
                    items: [
                      DropdownMenuItem(
                        value: PresentationMode.separateWindow,
                        child: Text(l10n.presentationModeSeparateWindow),
                      ),
                      DropdownMenuItem(
                        value: PresentationMode.website,
                        child: Text(l10n.presentationModeWebsite),
                      ),
                    ],
                    onChanged: _isSaving ? null : _setPresentationMode,
                  ),
                  const SizedBox(height: 16),
                  SwitchListTile(
                    key: const ValueKey('autoStartProjectorSwitch'),
                    contentPadding: EdgeInsets.zero,
                    title: Text(l10n.autoStartProjector),
                    subtitle: Text(l10n.autoStartProjectorDescription),
                    value: settings.autoStartProjector,
                    onChanged: _isSaving ? null : _setAutoStartProjector,
                  ),
                  const SizedBox(height: 8),
                  _soundtrackLimitDropdown(
                    key: const ValueKey('startSoundtrackLimitDropdown'),
                    label: l10n.startSoundtrackMaxDuration,
                    value: settings.startSoundtrackMaxDurationSeconds,
                    options: const [0, 5, 10, 15, 20, 30, 45, 60, 90, 120],
                    onChanged: _isSaving ? null : _setStartSoundtrackLimit,
                  ),
                  const SizedBox(height: 16),
                  _soundtrackLimitDropdown(
                    key: const ValueKey('questionSoundtrackLimitDropdown'),
                    label: l10n.questionSoundtrackMaxDuration,
                    value: settings.questionSoundtrackMaxDurationSeconds,
                    options: const [0, 1, 2, 3, 5, 10, 15, 30],
                    onChanged: _isSaving ? null : _setQuestionSoundtrackLimit,
                  ),
                  const SizedBox(height: 16),
                  _soundtrackLimitDropdown(
                    key: const ValueKey('endSoundtrackLimitDropdown'),
                    label: l10n.endSoundtrackMaxDuration,
                    value: settings.endSoundtrackMaxDurationSeconds,
                    options: const [0, 5, 10, 15, 20, 30, 45, 60, 90, 120],
                    onChanged: _isSaving ? null : _setEndSoundtrackLimit,
                  ),
                  const SizedBox(height: 16),
                  _soundtrackLimitDropdown(
                    key: const ValueKey('soundtrackFadeOutDropdown'),
                    label: l10n.soundtrackFadeOutDuration,
                    value: settings.soundtrackFadeOutDurationSeconds,
                    options: const [0, 1, 2, 3, 5, 10],
                    zeroValueLabel: l10n.noFade,
                    onChanged: _isSaving ? null : _setSoundtrackFadeOutDuration,
                  ),
                ],
              ),
              const SizedBox(height: 16),
              _settingsBlock(
                title: l10n.presenterShortcutsTitle,
                children: [
                  Text(l10n.presenterShortcutsDescription),
                  const SizedBox(height: 8),
                  PresenterShortcutsEditor(
                    configurationJson: settings.presenterShortcutsJson,
                    enabled: !_isSaving,
                    onChanged: _setPresenterShortcutsJson,
                  ),
                ],
              ),
              const SizedBox(height: 16),
              PresentationStyleEditor(
                presentationStyle: settings.presentationStyle,
                enabled: !_isSaving,
                onChanged: _setPresentationStyle,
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

  Widget _settingsBlock({
    required String title,
    required List<Widget> children,
  }) => Card(
    child: Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 16),
          ...children,
        ],
      ),
    ),
  );

  Widget _soundtrackLimitDropdown({
    required Key key,
    required String label,
    required int value,
    required List<int> options,
    required ValueChanged<int?>? onChanged,
    String? zeroValueLabel,
  }) {
    final l10n = AppLocalizations.of(context)!;
    return DropdownButtonFormField<int>(
      key: key,
      initialValue: value,
      isExpanded: true,
      decoration: InputDecoration(labelText: label),
      items: [
        for (final seconds in options)
          DropdownMenuItem(
            value: seconds,
            child: Text(
              seconds == Settings.unlimitedSoundtrackDurationSeconds
                  ? zeroValueLabel ?? l10n.noDurationLimit
                  : l10n.soundtrackDurationSeconds(seconds),
            ),
          ),
      ],
      onChanged: onChanged,
    );
  }

  Future<void> _setPresenterShortcutsJson(String json) async {
    if (_isSaving) return;
    setState(() => _isSaving = true);
    final result = await widget.controller.setPresenterShortcutsJson(json);
    if (!mounted) return;
    setState(() => _isSaving = false);
    _showSaveError(result);
  }

  Future<void> _setPresentationMode(PresentationMode? mode) async {
    if (mode == null || _isSaving) return;
    setState(() => _isSaving = true);
    final result = await widget.controller.setPresentationMode(mode);
    if (!mounted) return;
    setState(() => _isSaving = false);
    _showSaveError(result);
  }

  Future<void> _setPresentationStyle(PresentationStyle style) async {
    if (_isSaving) return;
    setState(() => _isSaving = true);
    final result = await widget.controller.setPresentationStyle(style);
    if (!mounted) return;
    setState(() => _isSaving = false);
    _showSaveError(result);
  }

  Future<void> _setStartSoundtrackLimit(int? seconds) async {
    if (seconds == null || _isSaving) return;
    setState(() => _isSaving = true);
    final result = await widget.controller.setStartSoundtrackMaxDurationSeconds(
      seconds,
    );
    if (!mounted) return;
    setState(() => _isSaving = false);
    _showSaveError(result);
  }

  Future<void> _setQuestionSoundtrackLimit(int? seconds) async {
    if (seconds == null || _isSaving) return;
    setState(() => _isSaving = true);
    final result = await widget.controller
        .setQuestionSoundtrackMaxDurationSeconds(seconds);
    if (!mounted) return;
    setState(() => _isSaving = false);
    _showSaveError(result);
  }

  Future<void> _setSoundtrackFadeOutDuration(int? seconds) async {
    if (seconds == null || _isSaving) return;
    setState(() => _isSaving = true);
    final result = await widget.controller.setSoundtrackFadeOutDurationSeconds(
      seconds,
    );
    if (!mounted) return;
    setState(() => _isSaving = false);
    _showSaveError(result);
  }

  Future<void> _setEndSoundtrackLimit(int? seconds) async {
    if (seconds == null || _isSaving) return;
    setState(() => _isSaving = true);
    final result = await widget.controller.setEndSoundtrackMaxDurationSeconds(
      seconds,
    );
    if (!mounted) return;
    setState(() => _isSaving = false);
    _showSaveError(result);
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

  Future<void> _setAutoStartProjector(bool enabled) async {
    if (_isSaving) return;
    setState(() => _isSaving = true);
    final result = await widget.controller.setAutoStartProjector(enabled);
    if (!mounted) return;
    setState(() => _isSaving = false);
    _showSaveError(result);
  }

  Future<void> _chooseThemeSeedColor() async {
    final selectedColor = await showDialog<Color>(
      context: context,
      builder: (context) => _ThemeSeedColorDialog(
        initialColor: widget.controller.settings.themeSeedColor,
      ),
    );
    if (selectedColor == null || !mounted) return;
    await _setThemeSeedColor(selectedColor.toARGB32());
  }

  Future<void> _setThemeSeedColor(int colorValue) async {
    if (_isSaving) return;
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

class _ThemeSeedColorDialog extends StatefulWidget {
  const _ThemeSeedColorDialog({required this.initialColor});

  final Color initialColor;

  @override
  State<_ThemeSeedColorDialog> createState() => _ThemeSeedColorDialogState();
}

class _ThemeSeedColorDialogState extends State<_ThemeSeedColorDialog> {
  late Color _selectedColor = widget.initialColor;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return AlertDialog(
      scrollable: true,
      title: Text(l10n.chooseThemeSeedColor),
      content: ColorPicker(
        key: const ValueKey('colorPicker'),
        pickerColor: _selectedColor,
        onColorChanged: (color) => setState(() => _selectedColor = color),
        colorPickerWidth: 320,
        pickerAreaHeightPercent: 0.55,
        paletteType: PaletteType.hsvWithHue,
        enableAlpha: false,
        displayThumbColor: true,
        hexInputBar: true,
        labelTypes: const [
          ColorLabelType.rgb,
          ColorLabelType.hsv,
          ColorLabelType.hsl,
        ],
        pickerAreaBorderRadius: BorderRadius.circular(8),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.cancel),
        ),
        FilledButton(
          onPressed: () => Navigator.of(context).pop(_selectedColor),
          child: Text(l10n.save),
        ),
      ],
    );
  }
}
