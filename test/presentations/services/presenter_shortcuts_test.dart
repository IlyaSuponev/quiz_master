import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quiz_master/presentations/services/presenter_shortcuts.dart';

void main() {
  test('has a complete default shortcut map and round-trips it', () {
    final defaults = PresenterShortcutConfiguration.defaults();

    expect(defaults.bindings, hasLength(PresenterShortcutAction.values.length));
    expect(
      defaults.bindings[PresenterShortcutAction.activateQuestion]!.logicalKey,
      LogicalKeyboardKey.enter,
    );
    expect(
      defaults.bindings[PresenterShortcutAction.closeQuestion]!.logicalKey,
      LogicalKeyboardKey.escape,
    );
    expect(defaults.conflictingActions, isEmpty);
    expect(
      PresenterShortcutConfiguration.fromJson(defaults.toJson()).bindings,
      defaults.bindings,
    );
  });

  test('detects duplicate and reserved undo/redo combinations', () {
    final defaults = PresenterShortcutConfiguration.defaults();
    final duplicate = defaults.copyWith(
      action: PresenterShortcutAction.toggleTimer,
      shortcut: defaults.bindings[PresenterShortcutAction.activateQuestion]!,
    );
    expect(
      duplicate.conflictingActions,
      containsAll([
        PresenterShortcutAction.activateQuestion,
        PresenterShortcutAction.toggleTimer,
      ]),
    );

    final reserved = defaults.copyWith(
      action: PresenterShortcutAction.stopSound,
      shortcut: PresenterShortcut(
        logicalKeyId: LogicalKeyboardKey.keyZ.keyId,
        control: true,
      ),
    );
    expect(
      reserved.conflictingActions,
      contains(PresenterShortcutAction.stopSound),
    );
  });
}
