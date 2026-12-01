import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quiz_master/presentations/apps/app_theme.dart';

void main() {
  test('builds light and dark Material 3 themes from the selected seed', () {
    const seedColor = Color(0xFF006A60);
    final lightTheme = buildAppTheme(
      seedColor: seedColor,
      brightness: Brightness.light,
    );
    final darkTheme = buildAppTheme(
      seedColor: seedColor,
      brightness: Brightness.dark,
    );
    final alternateTheme = buildAppTheme(
      seedColor: const Color(0xFFBA1A1A),
      brightness: Brightness.light,
    );

    expect(lightTheme.useMaterial3, isTrue);
    expect(lightTheme.colorScheme.brightness, Brightness.light);
    expect(darkTheme.colorScheme.brightness, Brightness.dark);
    expect(
      lightTheme.colorScheme.primary,
      isNot(alternateTheme.colorScheme.primary),
    );
  });
}
