import 'package:flutter/material.dart';
import 'package:quiz_master/presentations/components/title_bar.dart';
import 'package:quiz_master/presentations/controllers/settings_controller.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key, required this.controller});

  final SettingsController controller;

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _isSaving = false;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: titleBar(context: context, subtitle: 'Settings'),
    body: ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text('Appearance', style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: 8),
        AnimatedBuilder(
          animation: widget.controller,
          builder: (context, _) => RadioGroup<ThemeMode>(
            groupValue: widget.controller.settings.themeMode,
            onChanged: (mode) {
              if (!_isSaving) _setThemeMode(mode);
            },
            child: const Column(
              children: [
                RadioListTile<ThemeMode>(
                  value: ThemeMode.system,
                  title: Text('System default'),
                  subtitle: Text('Follow your device appearance'),
                ),
                RadioListTile<ThemeMode>(
                  value: ThemeMode.light,
                  title: Text('Light'),
                ),
                RadioListTile<ThemeMode>(
                  value: ThemeMode.dark,
                  title: Text('Dark'),
                ),
              ],
            ),
          ),
        ),
        if (_isSaving) const LinearProgressIndicator(),
      ],
    ),
  );

  Future<void> _setThemeMode(ThemeMode? mode) async {
    if (mode == null || _isSaving) return;
    setState(() => _isSaving = true);
    final result = await widget.controller.setThemeMode(mode);
    if (!mounted) return;
    setState(() => _isSaving = false);
    result.fold(
      (_) {},
      (error) => ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Could not save settings: $error'),
          backgroundColor: Theme.of(context).colorScheme.error,
        ),
      ),
    );
  }
}
