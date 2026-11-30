import 'package:flutter/material.dart';
import 'package:quiz_master/l10n/generated/app_localizations.dart';

Locale resolveAppLocale(Locale? locale, Iterable<Locale> supportedLocales) {
  if (locale == null) return const Locale('en');

  return supportedLocales.firstWhere(
    (supportedLocale) =>
        supportedLocale.languageCode.toLowerCase() ==
        locale.languageCode.toLowerCase(),
    orElse: () => const Locale('en'),
  );
}

List<Locale> get appSupportedLocales => AppLocalizations.supportedLocales;

List<LocalizationsDelegate<dynamic>> get appLocalizationDelegates =>
    AppLocalizations.localizationsDelegates;
