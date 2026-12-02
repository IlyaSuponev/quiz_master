import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quiz_master/l10n/generated/app_localizations.dart';
import 'package:quiz_master/presentations/components/presenter_shortcuts_editor.dart';
import 'package:quiz_master/presentations/services/presenter_shortcuts.dart';

void main() {
  testWidgets('records an individual presenter shortcut', (tester) async {
    String? updatedJson;
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('en'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: PresenterShortcutsEditor(
            configurationJson: PresenterShortcutConfiguration.defaults()
                .toJson(),
            enabled: true,
            onChanged: (json) => updatedJson = json,
          ),
        ),
      ),
    );

    await tester.tap(
      find.byKey(const ValueKey('presenterShortcut-activateQuestion')),
    );
    await tester.pumpAndSettle();
    await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
    await tester.sendKeyDownEvent(LogicalKeyboardKey.keyQ);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.keyQ);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
    await tester.pumpAndSettle();

    final updated = PresenterShortcutConfiguration.fromJson(updatedJson);
    final shortcut =
        updated.bindings[PresenterShortcutAction.activateQuestion]!;
    expect(shortcut.logicalKey, LogicalKeyboardKey.keyQ);
    expect(shortcut.control, isTrue);
    expect(updated.conflictingActions, isEmpty);
    expect(tester.takeException(), isNull);
  });
}
