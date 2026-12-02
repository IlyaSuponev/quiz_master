import 'dart:async';
import 'package:flutter/material.dart';
import 'package:quiz_master/data/repositories/isar_game_session_repository.dart';
import 'package:quiz_master/domain/models/game_session.dart';
import 'package:quiz_master/domain/models/question.dart';
import 'package:quiz_master/domain/models/topic.dart';
import 'package:quiz_master/l10n/generated/app_localizations.dart';
import 'package:quiz_master/presentations/components/question_media_view.dart';
import 'package:quiz_master/presentations/components/winner_announcement.dart';

class PresentationScreen extends StatefulWidget {
  final IsarGameSessionRepository repo;

  const PresentationScreen({super.key, required this.repo});

  @override
  State<PresentationScreen> createState() => _PresentationScreenState();
}

class _PresentationScreenState extends State<PresentationScreen> {
  Timer? _heartbeatTimer;
  GameSession? _session;
  bool _isLoading = true;

  int? _lastActiveTopicId;
  bool? _lastIsActiveQuestionEasy;
  String? _lastStatus;

  @override
  void initState() {
    super.initState();
    _startMultiProcessSync();
  }

  void _startMultiProcessSync() {
    _heartbeatTimer = Timer.periodic(const Duration(milliseconds: 350), (timer) async {
      final result = await widget.repo.read(1);
      
      result.fold(
        (newSession) {
          final int newTotalScore = newSession.teams.fold(0, (sum, team) => sum + team.score);
          final int oldTotalScore = _session?.teams.fold<int>(0, (sum, team) => sum + team.score) ?? 0;
          final newIsActiveQuestionEasy = newSession.activeQuestionType == ActiveQuestionType.easy;
          final bool hasChanged = newSession.activeTopic?.id != _lastActiveTopicId ||
              newIsActiveQuestionEasy != _lastIsActiveQuestionEasy ||
              newSession.status.name != _lastStatus ||
              newTotalScore != oldTotalScore || 
              _isLoading;

          if (hasChanged && mounted) {
            setState(() {
              _session = newSession;
              _isLoading = false;
              
              _lastActiveTopicId = newSession.activeTopic?.id;
              _lastIsActiveQuestionEasy = newIsActiveQuestionEasy;
              _lastStatus = newSession.status.name;
            });
          }
        },
        (error) {
          if (_session != null && mounted) {
            setState(() {
              _session = null;
              _isLoading = false;
              _lastActiveTopicId = null;
              _lastIsActiveQuestionEasy = null;
              _lastStatus = null;
            });
          }
        },
      );
    });
  }

  @override
  void dispose() {
    _heartbeatTimer?.cancel(); 
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    final session = _session;
    if (session == null) {
      return Scaffold(
        body: Center(
          child: Text(
            AppLocalizations.of(context)!.loadingGame,
            style: const TextStyle(fontSize: 26, fontStyle: FontStyle.italic),
          ),
        ),
      );
    }
    if (session.status == GameStatus.finish) {
      return Scaffold(
        body: WinnerAnnouncement(winners: session.winners),
      );
    }

    final activeTopic = session.activeTopic;
    return Scaffold(
      body: activeTopic == null 
        ? _buildTopicsGrid(context, session)
        :  _buildQuestionView(
          context,
          session.activeQuestionType == ActiveQuestionType.easy 
            ? activeTopic.easyQuestion 
            : activeTopic.hardQuestion, 
          session
        )
    );
  }

  Widget _buildTopicsGrid(BuildContext context, GameSession session) {
    final colorScheme = Theme.of(context).colorScheme;
    final topics = session.quiz.topics.toList();
    final teams = session.teams;

    return Padding(
      padding: const EdgeInsets.only(top: 40.0, left: 40.0, right: 40.0, bottom: 24.0),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            session.quiz.title,
            style: TextStyle(
              fontSize: 42,
              fontWeight: FontWeight.bold,
              color: colorScheme.primary,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 8),
          Text(
            session.quiz.description, 
            style: TextStyle(fontSize: 18, color: colorScheme.onSurfaceVariant),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 32),
          _topicsGrid(topics, session.topicsMetadata),
          const SizedBox(height: 24),
          Divider(color: colorScheme.outlineVariant, height: 1),
          const SizedBox(height: 20),
          ..._teamsScores(context, teams)
        ]
      ),
    );
  }

  Widget _topicsGrid(List<Topic> topics, Map<Topic, TopicMetadata> metadatas) =>
      Expanded(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final cardWidth = constraints.maxWidth < 320
                ? constraints.maxWidth
                : 320.0;
            return SingleChildScrollView(
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: constraints.maxHeight),
                child: Center(
                  child: Wrap(
                    alignment: WrapAlignment.center,
                    spacing: 24,
                    runSpacing: 24,
                    children: topics.map((topic) {
                      final meta = metadatas[topic] ?? TopicMetadata.init();
                      return SizedBox(
                        width: cardWidth,
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(minHeight: 130),
                          child: _topicCard(context, topic, meta),
                        ),
                      );
                    }).toList(),
                  ),
                ),
              ),
            );
          },
        ),
      );

  Widget _topicCard(
    BuildContext context,
    Topic topic,
    TopicMetadata meta,
  ) {
    final l10n = AppLocalizations.of(context)!;
    final colorScheme = Theme.of(context).colorScheme;
    final isEasyApproved = meta.easyQuestionMetadata == QuestionMetadata.approved;
    final isHardApproved = meta.hardQuestionMetadata == QuestionMetadata.approved;
    return Container(
      decoration: BoxDecoration(
        color: colorScheme.primaryContainer,
        border: Border.all(color: colorScheme.outline, width: 2),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: colorScheme.primary.withValues(alpha: 0.25),
            blurRadius: 8,
          ),
        ],
      ),
      padding: const EdgeInsets.all(20),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            topic.title,
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: colorScheme.onPrimaryContainer,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 10),
          Divider(color: colorScheme.outlineVariant, height: 1),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _difficultyChip(
                label: l10n.easy,
                isEasy: true,
                isApproved: isEasyApproved,
                colorScheme: colorScheme,
              ),
              const SizedBox(width: 10),
              _difficultyChip(
                label: l10n.hard,
                isEasy: false,
                isApproved: isHardApproved,
                colorScheme: colorScheme,
              )
            ],
          )
        ],
      ),
    );
  }

  Widget _difficultyChip({
    required String label,
    required bool isEasy,
    required bool isApproved,
    required ColorScheme colorScheme,
  }) {
    final backgroundColor = isApproved
        ? colorScheme.surfaceContainerHighest
        : isEasy
        ? colorScheme.primary
        : colorScheme.errorContainer;
    final foregroundColor = isApproved
        ? colorScheme.onSurfaceVariant
        : isEasy
        ? colorScheme.onPrimary
        : colorScheme.onErrorContainer;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.bold,
          color: foregroundColor,
        ),
      ),
    );
  }

  List<Widget> _teamsScores(BuildContext context, List<Team> teams) {
    if (teams.isEmpty) return [];
    final colorScheme = Theme.of(context).colorScheme;
    return [
      Text(
        AppLocalizations.of(context)!.scoresOfTeams,
        style: TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.bold,
          letterSpacing: 1.5,
          color: colorScheme.onSurface,
        ),
      ),
      const SizedBox(height: 12),
      SizedBox(
        height: 100,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: teams.map((team) {
            return Container(
              constraints: const BoxConstraints(minWidth: 200, maxWidth: 280),
              margin: const EdgeInsets.symmetric(horizontal: 12.0),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: colorScheme.outlineVariant, width: 1.5),
              ),
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    team.name,
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                      color: colorScheme.onSurface,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        team.score.toString(),
                        style: TextStyle(
                          fontSize: 28,
                          fontWeight: FontWeight.bold,
                          color: colorScheme.primary,
                        ),
                      ),
                      const SizedBox(width: 6),
                      const Text("🏆", style: TextStyle(fontSize: 22)),
                    ],
                  ),
                ],
              ),
            );
          }).toList(),
        ),
      ),
    ];
  }

  Widget _buildQuestionView(BuildContext context, Question question, GameSession session) {
    final l10n = AppLocalizations.of(context)!;
    final isActiveQuestionEasy = session.activeQuestionType == ActiveQuestionType.easy;
    final colorScheme = Theme.of(context).colorScheme;
    final statusColor = isActiveQuestionEasy
        ? colorScheme.primary
        : colorScheme.error;
    final statusContainerColor = isActiveQuestionEasy
        ? colorScheme.primaryContainer
        : colorScheme.errorContainer;
    final statusOnContainerColor = isActiveQuestionEasy
        ? colorScheme.onPrimaryContainer
        : colorScheme.onErrorContainer;
    return Padding(
      padding: const EdgeInsets.all(60.0),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
            decoration: BoxDecoration(
              color: statusContainerColor,
              borderRadius: BorderRadius.circular(30),
              border: Border.all(color: statusColor, width: 1.5),
            ),
            child: Text(
              l10n.activeQuestionTitle(
                session.activeTopic!.title,
                isActiveQuestionEasy ? l10n.easy : l10n.hard,
              ),
              style: TextStyle(
                fontSize: 20, 
                fontWeight: FontWeight.bold, 
                color: statusOnContainerColor,
              ),
            ),
          ),
          const Spacer(),
          Text(
            question.text,
            style: const TextStyle(fontSize: 46, fontWeight: FontWeight.w600, height: 1.4),
            textAlign: TextAlign.center,
          ),
          if (question.media != null) ...[
            const SizedBox(height: 20),
            Flexible(
              flex: 3,
              child: QuestionMediaView(
                media: question.media!,
                maxHeight: 400,
              ),
            ),
          ],
          const Spacer(),
        ],
      ),
    );
  }
}
