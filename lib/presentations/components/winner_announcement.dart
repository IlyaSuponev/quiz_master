import 'package:flutter/material.dart';
import 'package:quiz_master/domain/models/game_session.dart';
import 'package:quiz_master/l10n/generated/app_localizations.dart';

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
    final colorScheme = Theme.of(context).colorScheme;
    if (winners.isEmpty) {
      return Center(child: Text(l10n.noWinnerAvailable));
    }

    final isTie = winners.length > 1;
    final titleStyle = Theme.of(context).textTheme.displaySmall?.copyWith(
      color: colorScheme.primary,
      fontWeight: FontWeight.bold,
      fontSize: compact ? 26 : 56,
    );
    final teamStyle = Theme.of(context).textTheme.headlineMedium
        ?.copyWith(fontWeight: FontWeight.w700, fontSize: compact ? 24 : 42);

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              isTie ? Icons.emoji_events_outlined : Icons.emoji_events,
              color: colorScheme.primary,
              size: compact ? 44 : 88,
            ),
            const SizedBox(height: 12),
            Text(
              isTie ? l10n.tie : l10n.winner,
              style: titleStyle,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            ...winners.map(
              (team) => Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Text(
                  team.name,
                  style: teamStyle,
                  textAlign: TextAlign.center,
                ),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              l10n.points(winners.first.score),
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                color: colorScheme.secondary,
                fontWeight: FontWeight.bold,
                fontSize: compact ? 18 : 30,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
