import 'package:flutter/material.dart';
import 'package:quiz_master/domain/models/game_session.dart';
import 'package:quiz_master/l10n/generated/app_localizations.dart';
import 'package:quiz_master/presentations/apps/presentation_theme.dart';

class WinnerAnnouncement extends StatelessWidget {
  const WinnerAnnouncement({
    super.key,
    required this.winners,
    this.compact = false,
  });

  final List<Team> winners;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final presentationTheme = PresentationTheme.of(context);
    if (winners.isEmpty) {
      return Center(
        child: Text(
          l10n.noWinnerAvailable,
          style: TextStyle(
            color: presentationTheme.textColor,
            fontFamily: presentationTheme.fontFamily,
          ),
        ),
      );
    }

    final isTie = winners.length > 1;
    final titleStyle = Theme.of(context).textTheme.displaySmall?.copyWith(
      color: presentationTheme.accentColor,
      fontWeight: FontWeight.bold,
      fontSize: (compact ? 26 : 56) * presentationTheme.titleScale,
      fontFamily: presentationTheme.fontFamily,
    );
    final teamStyle = Theme.of(context).textTheme.headlineMedium?.copyWith(
      fontWeight: FontWeight.w700,
      fontSize: (compact ? 24 : 42) * presentationTheme.scoreScale,
      color: presentationTheme.textColor,
      fontFamily: presentationTheme.fontFamily,
    );

    return Center(
      child: Padding(
        padding: EdgeInsets.all(24 * presentationTheme.layoutSpacing),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              isTie ? Icons.emoji_events_outlined : Icons.emoji_events,
              color: presentationTheme.accentColor,
              size: (compact ? 44 : 88) * presentationTheme.titleScale,
            ),
            SizedBox(height: 12 * presentationTheme.layoutSpacing),
            Text(
              isTie ? l10n.tie : l10n.winner,
              style: titleStyle,
              textAlign: TextAlign.center,
            ),
            SizedBox(height: 16 * presentationTheme.layoutSpacing),
            ...winners.map(
              (team) => Padding(
                padding: EdgeInsets.symmetric(
                  vertical: 4 * presentationTheme.layoutSpacing,
                ),
                child: Text(
                  team.name,
                  style: teamStyle,
                  textAlign: TextAlign.center,
                ),
              ),
            ),
            SizedBox(height: 8 * presentationTheme.layoutSpacing),
            Text(
              l10n.points(winners.first.score),
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                color: presentationTheme.accentColor,
                fontWeight: FontWeight.bold,
                fontSize: (compact ? 18 : 30) * presentationTheme.scoreScale,
                fontFamily: presentationTheme.fontFamily,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
