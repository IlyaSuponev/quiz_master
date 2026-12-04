import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:quiz_master/l10n/generated/app_localizations.dart';
import 'package:quiz_master/presentations/services/presenter_shortcuts.dart';

class PresenterShortcutsEditor extends StatelessWidget {
  const PresenterShortcutsEditor({
    super.key,
    required this.configurationJson,
    required this.enabled,
    required this.onChanged,
  });

  final String? configurationJson;
  final bool enabled;
  final ValueChanged<String> onChanged;

  String _actionName(PresenterShortcutAction action, AppLocalizations l10n) =>
      switch (action) {
        PresenterShortcutAction.activateQuestion =>
          l10n.shortcutActivateQuestion,
        PresenterShortcutAction.closeQuestion => l10n.shortcutCloseQuestion,
        PresenterShortcutAction.toggleTimer => l10n.shortcutToggleTimer,
        PresenterShortcutAction.resetTimer => l10n.shortcutResetTimer,
        PresenterShortcutAction.playStartSound => l10n.shortcutPlayStartSound,
        PresenterShortcutAction.stopSound => l10n.shortcutStopSound,
      };

  Future<void> _record(
    BuildContext context,
    PresenterShortcutConfiguration current,
    PresenterShortcutAction action,
  ) async {
    final shortcut = await showDialog<PresenterShortcut>(
      context: context,
      builder: (_) => PresenterShortcutRecorderDialog(
        currentShortcut: current.bindings[action]!,
      ),
    );
    if (shortcut == null || !context.mounted) return;
    final updated = current.copyWith(action: action, shortcut: shortcut);
    if (updated.conflictingActions.isNotEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(AppLocalizations.of(context)!.shortcutConflict)),
      );
      return;
    }
    onChanged(updated.toJson());
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final configuration = PresenterShortcutConfiguration.fromJson(
      configurationJson,
    );
    return Column(
      children: [
        for (final action in PresenterShortcutAction.values)
          ListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(_actionName(action, l10n)),
            trailing: OutlinedButton(
              key: ValueKey('presenterShortcut-${action.name}'),
              onPressed: enabled
                  ? () => _record(context, configuration, action)
                  : null,
              child: Text(
                configuration.bindings[action]!.label(
                  spaceLabel: l10n.shortcutKeySpace,
                ),
              ),
            ),
          ),
        Align(
          alignment: Alignment.centerRight,
          child: TextButton.icon(
            onPressed: enabled
                ? () => onChanged(
                    PresenterShortcutConfiguration.defaults().toJson(),
                  )
                : null,
            icon: const Icon(Icons.restart_alt),
            label: Text(l10n.resetPresenterShortcuts),
          ),
        ),
      ],
    );
  }
}

class PresenterShortcutRecorderDialog extends StatefulWidget {
  const PresenterShortcutRecorderDialog({
    super.key,
    required this.currentShortcut,
  });

  final PresenterShortcut currentShortcut;

  @override
  State<PresenterShortcutRecorderDialog> createState() =>
      _PresenterShortcutRecorderDialogState();
}

class _PresenterShortcutRecorderDialogState
    extends State<PresenterShortcutRecorderDialog> {
  late final FocusNode _focusNode;

  @override
  void initState() {
    super.initState();
    _focusNode = FocusNode();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _focusNode.requestFocus();
    });
  }

  KeyEventResult _handleKeyEvent(FocusNode node, KeyEvent event) {
    if (event is! KeyDownEvent || _isModifier(event.logicalKey)) {
      return KeyEventResult.ignored;
    }
    Navigator.of(context).pop(
      PresenterShortcut(
        logicalKeyId: event.logicalKey.keyId,
        control: HardwareKeyboard.instance.isControlPressed,
        alt: HardwareKeyboard.instance.isAltPressed,
        shift: HardwareKeyboard.instance.isShiftPressed,
        meta: HardwareKeyboard.instance.isMetaPressed,
      ),
    );
    return KeyEventResult.handled;
  }

  bool _isModifier(LogicalKeyboardKey key) => {
    LogicalKeyboardKey.shiftLeft,
    LogicalKeyboardKey.shiftRight,
    LogicalKeyboardKey.controlLeft,
    LogicalKeyboardKey.controlRight,
    LogicalKeyboardKey.altLeft,
    LogicalKeyboardKey.altRight,
    LogicalKeyboardKey.metaLeft,
    LogicalKeyboardKey.metaRight,
  }.contains(key);

  @override
  void dispose() {
    _focusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return AlertDialog(
      title: Text(l10n.recordPresenterShortcut),
      content: Focus(
        focusNode: _focusNode,
        onKeyEvent: _handleKeyEvent,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.keyboard, size: 40),
            const SizedBox(height: 12),
            Text(l10n.pressShortcutNow),
            const SizedBox(height: 8),
            Text(
              widget.currentShortcut.label(spaceLabel: l10n.shortcutKeySpace),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.cancel),
        ),
      ],
    );
  }
}
