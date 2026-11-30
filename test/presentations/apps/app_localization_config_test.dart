import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quiz_master/presentations/apps/app_localization_config.dart';

void main() {
  const supportedLocales = [Locale('en'), Locale('ru')];

  test('uses English when the system locale is not supported', () {
    expect(
      resolveAppLocale(const Locale('fr'), supportedLocales),
      const Locale('en'),
    );
  });

  test('follows Russian system locale', () {
    expect(
      resolveAppLocale(const Locale('ru', 'RU'), supportedLocales),
      const Locale('ru'),
    );
  });

  test('defaults to English when no system locale is available', () {
    expect(resolveAppLocale(null, supportedLocales), const Locale('en'));
  });
}
