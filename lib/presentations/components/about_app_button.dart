import 'package:flutter/material.dart';
import 'package:quiz_master/l10n/generated/app_localizations.dart';

class AboutAppButton extends StatelessWidget {
  const AboutAppButton({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return IconButton(
      key: const ValueKey('aboutAppButton'),
      tooltip: l10n.about,
      icon: const Icon(Icons.info_outline),
      onPressed: () => showAboutDialog(
        context: context,
        applicationName: l10n.appTitle,
        applicationIcon: const Icon(Icons.quiz),
        applicationLegalese: l10n.appCopyright,
        children: [Text(l10n.aboutDeveloper)],
      ),
    );
  }
}
