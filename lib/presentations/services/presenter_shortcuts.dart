import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

enum PresenterShortcutAction {
  activateQuestion,
  closeQuestion,
  toggleTimer,
  resetTimer,
  playStartSound,
  stopSound,
}

class PresenterShortcut {
  const PresenterShortcut({
    required this.logicalKeyId,
    this.control = false,
    this.alt = false,
    this.shift = false,
    this.meta = false,
  });

  final int logicalKeyId;
  final bool control;
  final bool alt;
  final bool shift;
  final bool meta;

  LogicalKeyboardKey get logicalKey =>
      LogicalKeyboardKey.findKeyByKeyId(logicalKeyId) ??
      LogicalKeyboardKey.unidentified;

  SingleActivator get activator => SingleActivator(
    logicalKey,
    control: control,
    alt: alt,
    shift: shift,
    meta: meta,
  );

  String get signature => '$logicalKeyId:$control:$alt:$shift:$meta';

  String label({String spaceLabel = 'Space'}) => [
    if (control) 'Ctrl',
    if (alt) 'Alt',
    if (shift) 'Shift',
    if (meta) 'Meta',
    logicalKey == LogicalKeyboardKey.space ? spaceLabel : logicalKey.keyLabel,
  ].join(' + ');

  Map<String, Object> toJson() => {
    'key': logicalKeyId,
    'control': control,
    'alt': alt,
    'shift': shift,
    'meta': meta,
  };

  factory PresenterShortcut.fromJson(Object? json) {
    if (json is! Map<String, dynamic> || json['key'] is! int) {
      throw const FormatException('Shortcut data is invalid.');
    }
    return PresenterShortcut(
      logicalKeyId: json['key'] as int,
      control: json['control'] == true,
      alt: json['alt'] == true,
      shift: json['shift'] == true,
      meta: json['meta'] == true,
    );
  }

  @override
  bool operator ==(Object other) =>
      other is PresenterShortcut && signature == other.signature;

  @override
  int get hashCode => signature.hashCode;
}

class PresenterShortcutConfiguration {
  PresenterShortcutConfiguration(
    Map<PresenterShortcutAction, PresenterShortcut> bindings,
  ) : bindings = Map.unmodifiable(bindings);

  final Map<PresenterShortcutAction, PresenterShortcut> bindings;

  static PresenterShortcutConfiguration defaults() =>
      PresenterShortcutConfiguration({
        PresenterShortcutAction.activateQuestion: PresenterShortcut(
          logicalKeyId: LogicalKeyboardKey.enter.keyId,
        ),
        PresenterShortcutAction.closeQuestion: PresenterShortcut(
          logicalKeyId: LogicalKeyboardKey.escape.keyId,
        ),
        PresenterShortcutAction.toggleTimer: PresenterShortcut(
          logicalKeyId: LogicalKeyboardKey.space.keyId,
        ),
        PresenterShortcutAction.resetTimer: PresenterShortcut(
          logicalKeyId: LogicalKeyboardKey.keyR.keyId,
        ),
        PresenterShortcutAction.playStartSound: PresenterShortcut(
          logicalKeyId: LogicalKeyboardKey.keyS.keyId,
        ),
        PresenterShortcutAction.stopSound: PresenterShortcut(
          logicalKeyId: LogicalKeyboardKey.keyX.keyId,
        ),
      });

  factory PresenterShortcutConfiguration.fromJson(String? source) {
    if (source == null || source.isEmpty) return defaults();
    try {
      final decoded = jsonDecode(source);
      if (decoded is! Map<String, dynamic>) return defaults();
      final bindings = Map<PresenterShortcutAction, PresenterShortcut>.from(
        defaults().bindings,
      );
      for (final action in PresenterShortcutAction.values) {
        final value = decoded[action.name];
        if (value != null) {
          bindings[action] = PresenterShortcut.fromJson(value);
        }
      }
      return PresenterShortcutConfiguration(bindings);
    } on Object {
      return defaults();
    }
  }

  String toJson() => jsonEncode({
    for (final entry in bindings.entries) entry.key.name: entry.value.toJson(),
  });

  PresenterShortcutConfiguration copyWith({
    required PresenterShortcutAction action,
    required PresenterShortcut shortcut,
  }) => PresenterShortcutConfiguration({...bindings, action: shortcut});

  Set<PresenterShortcutAction> get conflictingActions {
    final conflicts = <PresenterShortcutAction>{};
    final owners = <String, PresenterShortcutAction>{};
    for (final entry in bindings.entries) {
      final signature = entry.value.signature;
      final previous = owners[signature];
      if (previous != null) {
        conflicts
          ..add(previous)
          ..add(entry.key);
      } else {
        owners[signature] = entry.key;
      }
      if (_reservedShortcuts.contains(signature)) conflicts.add(entry.key);
    }
    return Set.unmodifiable(conflicts);
  }

  static final _reservedShortcuts = {
    PresenterShortcut(
      logicalKeyId: LogicalKeyboardKey.keyZ.keyId,
      control: true,
    ).signature,
    PresenterShortcut(
      logicalKeyId: LogicalKeyboardKey.keyY.keyId,
      control: true,
    ).signature,
    PresenterShortcut(
      logicalKeyId: LogicalKeyboardKey.keyZ.keyId,
      control: true,
      shift: true,
    ).signature,
  };
}
