import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:quiz_master/domain/models/presentation_style.dart';
import 'package:quiz_master/l10n/generated/app_localizations.dart';
import 'package:quiz_master/presentations/apps/app_localization_config.dart';
import 'package:quiz_master/presentations/apps/website_presentation_app.dart';
import 'package:quiz_master/presentations/services/local_presentation_server.dart';

void main() {
  testWidgets('shows a QR code for every copyable presentation link', (
    tester,
  ) async {
    final server = LocalPresentationServer(
      readSession: () async => null,
      presentationStyle: const PresentationStyle(),
      brightness: Brightness.dark,
      languageCode: 'en',
    );
    await server.start();
    addTearDown(server.close);

    final address = '192.168.1.42';
    final link = server.urlsForAddresses([address]).single;
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('en'),
        supportedLocales: appSupportedLocales,
        localizationsDelegates: appLocalizationDelegates,
        home: WebsitePresentationScreen(
          server: server,
          addressProvider: () async => [address],
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text(link), findsOneWidget);
    expect(find.byType(QrImageView), findsOneWidget);
    expect(
      tester.widget<QrImageView>(find.byType(QrImageView)).semanticsLabel,
      AppLocalizations.of(tester.element(find.byType(QrImageView)))!
          .websiteQrCodeLabel,
    );
  });
}
