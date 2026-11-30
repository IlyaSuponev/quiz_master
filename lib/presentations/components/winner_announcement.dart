import 'package:flutter/material.dart';
import 'package:quiz_master/domain/models/game_session.dart';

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
    if (winners.isEmpty) {
      return const Center(child: Text('No winner available'));
    }

    final isTie = winners.length > 1;
    final titleStyle = Theme.of(context).textTheme.displaySmall?.copyWith(
      color: Colors.amber,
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
              color: Colors.amber,
              size: compact ? 44 : 88,
            ),
            const SizedBox(height: 12),
            Text(
              isTie ? "It's a tie!" : 'Winner',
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
              '${winners.first.score} points',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                color: Colors.teal,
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
