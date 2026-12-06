import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:quiz_master/l10n/generated/app_localizations.dart';
import 'package:quiz_master/presentations/apps/app_localization_config.dart';
import 'package:quiz_master/presentations/apps/app_theme.dart';
import 'package:quiz_master/presentations/apps/projector_parent_guard.dart';
import 'package:quiz_master/presentations/services/local_presentation_server.dart';

class WebsitePresentationApp extends StatelessWidget {
  const WebsitePresentationApp({
    super.key,
    required this.themeMode,
    required this.locale,
    required this.parentConnection,
    this.server,
    this.startupError,
  });

  final ThemeMode themeMode;
  final Locale? locale;
  final Socket? parentConnection;
  final LocalPresentationServer? server;
  final String? startupError;

  @override
  Widget build(BuildContext context) => MaterialApp(
    debugShowCheckedModeBanner: false,
    theme: buildAppTheme(
      seedColor: const Color(0xFF6750A4),
      brightness: Brightness.light,
    ),
    darkTheme: buildAppTheme(
      seedColor: const Color(0xFF6750A4),
      brightness: Brightness.dark,
    ),
    themeMode: themeMode,
    locale: locale,
    localeResolutionCallback: resolveAppLocale,
    supportedLocales: appSupportedLocales,
    localizationsDelegates: appLocalizationDelegates,
    home: ProjectorParentGuard(
      parentConnection: parentConnection,
      child: WebsitePresentationScreen(
        server: server,
        startupError: startupError,
      ),
    ),
  );
}

typedef LocalNetworkAddressProvider = Future<List<String>> Function();

class WebsitePresentationScreen extends StatefulWidget {
  const WebsitePresentationScreen({
    super.key,
    this.server,
    this.startupError,
    this.addressProvider,
  });

  final LocalPresentationServer? server;
  final String? startupError;
  final LocalNetworkAddressProvider? addressProvider;

  @override
  State<WebsitePresentationScreen> createState() =>
      _WebsitePresentationScreenState();
}

class _WebsitePresentationScreenState extends State<WebsitePresentationScreen> {
  List<String> _urls = const [];
  bool _isLoadingAddresses = true;

  @override
  void initState() {
    super.initState();
    unawaited(_loadAddresses());
  }

  Future<void> _loadAddresses() async {
    try {
      final addresses =
          await (widget.addressProvider ??
              LocalPresentationServer.localIpv4Addresses)();
      if (!mounted) return;
      setState(() {
        _urls = widget.server?.urlsForAddresses(addresses) ?? const [];
        _isLoadingAddresses = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() => _isLoadingAddresses = false);
    }
  }

  @override
  void dispose() {
    unawaited(widget.server?.close());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.websitePresentationTitle)),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 760),
          child: ListView(
            padding: const EdgeInsets.all(24),
            shrinkWrap: true,
            children: [
              Icon(
                widget.server == null ? Icons.error_outline : Icons.public,
                size: 56,
                color: widget.server == null
                    ? theme.colorScheme.error
                    : theme.colorScheme.primary,
              ),
              const SizedBox(height: 16),
              Text(
                widget.server == null
                    ? l10n.websiteServerFailed
                    : l10n.websiteLinkReady,
                textAlign: TextAlign.center,
                style: theme.textTheme.headlineSmall,
              ),
              if (widget.startupError != null) ...[
                const SizedBox(height: 12),
                SelectableText(
                  widget.startupError!,
                  textAlign: TextAlign.center,
                ),
              ],
              const SizedBox(height: 16),
              Text(
                l10n.websitePresentationInstructions,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              Text(
                l10n.websiteQrInstruction,
                textAlign: TextAlign.center,
                style: theme.textTheme.bodySmall,
              ),
              const SizedBox(height: 24),
              if (_isLoadingAddresses)
                const Center(child: CircularProgressIndicator())
              else if (_urls.isEmpty)
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Text(
                      l10n.websiteNoAddress,
                      textAlign: TextAlign.center,
                    ),
                  ),
                )
              else
                for (final url in _urls)
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                SelectableText(
                                  url,
                                  style: theme.textTheme.titleMedium?.copyWith(
                                    fontFamily: 'monospace',
                                  ),
                                ),
                                const SizedBox(height: 12),
                                FilledButton.tonalIcon(
                                  onPressed: () => _copyUrl(url),
                                  icon: const Icon(Icons.copy),
                                  label: Text(l10n.websiteCopyLink),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 16),
                          DecoratedBox(
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Padding(
                              padding: const EdgeInsets.all(8),
                              child: QrImageView(
                                data: url,
                                size: 144,
                                backgroundColor: Colors.white,
                                semanticsLabel: l10n.websiteQrCodeLabel,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
              const SizedBox(height: 12),
              Text(
                l10n.websiteSameNetworkHint,
                textAlign: TextAlign.center,
                style: theme.textTheme.bodySmall,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _copyUrl(String url) async {
    await Clipboard.setData(ClipboardData(text: url));
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(AppLocalizations.of(context)!.websiteLinkCopied)),
    );
  }
}
