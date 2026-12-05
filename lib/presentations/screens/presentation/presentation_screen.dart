import 'dart:async';

import 'package:flutter/material.dart';
import 'package:quiz_master/data/repositories/isar_game_session_repository.dart';
import 'package:quiz_master/domain/models/game_session.dart';
import 'package:quiz_master/domain/models/question.dart';
import 'package:quiz_master/domain/models/topic.dart';
import 'package:quiz_master/l10n/generated/app_localizations.dart';
import 'package:quiz_master/presentations/apps/presentation_theme.dart';
import 'package:quiz_master/presentations/components/question_media_view.dart';
import 'package:quiz_master/presentations/components/question_countdown_display.dart';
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
  int? _lastTimerDeadlineEpochMilliseconds;
  int? _lastTimerRemainingMilliseconds;
  int? _lastTimerDurationSeconds;

  @override
  void initState() {
    super.initState();
    _startMultiProcessSync();
  }

  void _startMultiProcessSync() {
    _heartbeatTimer = Timer.periodic(const Duration(milliseconds: 350), (
      timer,
    ) async {
      final result = await widget.repo.read(1);

      result.fold(
        (newSession) {
          final int newTotalScore = newSession.teams.fold(
            0,
            (sum, team) => sum + team.score,
          );
          final int oldTotalScore =
              _session?.teams.fold<int>(0, (sum, team) => sum + team.score) ??
              0;
          final newIsActiveQuestionEasy =
              newSession.activeQuestionType == ActiveQuestionType.easy;
          final bool hasChanged =
              newSession.activeTopic?.id != _lastActiveTopicId ||
              newIsActiveQuestionEasy != _lastIsActiveQuestionEasy ||
              newSession.status.name != _lastStatus ||
              newTotalScore != oldTotalScore ||
              newSession.questionTimerDeadlineEpochMilliseconds !=
                  _lastTimerDeadlineEpochMilliseconds ||
              newSession.questionTimerRemainingMilliseconds !=
                  _lastTimerRemainingMilliseconds ||
              newSession.questionTimerDurationSeconds !=
                  _lastTimerDurationSeconds ||
              _isLoading;

          if (hasChanged && mounted) {
            setState(() {
              _session = newSession;
              _isLoading = false;

              _lastActiveTopicId = newSession.activeTopic?.id;
              _lastIsActiveQuestionEasy = newIsActiveQuestionEasy;
              _lastStatus = newSession.status.name;
              _lastTimerDeadlineEpochMilliseconds =
                  newSession.questionTimerDeadlineEpochMilliseconds;
              _lastTimerRemainingMilliseconds =
                  newSession.questionTimerRemainingMilliseconds;
              _lastTimerDurationSeconds =
                  newSession.questionTimerDurationSeconds;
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
              _lastTimerDeadlineEpochMilliseconds = null;
              _lastTimerRemainingMilliseconds = null;
              _lastTimerDurationSeconds = null;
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
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    final session = _session;
    if (session == null) {
      return Scaffold(
        body: Center(
          child: Text(
            AppLocalizations.of(context)!.loadingGame,
            style: TextStyle(
              fontSize: 26 * PresentationTheme.of(context).questionScale,
              fontStyle: FontStyle.italic,
              color: PresentationTheme.of(context).textColor,
              fontFamily: PresentationTheme.of(context).fontFamily,
            ),
          ),
        ),
      );
    }
    if (session.status == GameStatus.finish) {
      return Scaffold(body: WinnerAnnouncement(winners: session.winners));
    }

    final activeTopic = session.activeTopic;
    return Scaffold(
      body: Stack(
        children: [
          Positioned.fill(
            child: activeTopic == null
                ? _buildTopicsGrid(context, session)
                : _buildQuestionView(
                    context,
                    session.activeQuestionType == ActiveQuestionType.easy
                        ? activeTopic.easyQuestion
                        : activeTopic.hardQuestion,
                    session,
                  ),
          ),
          if (activeTopic != null)
            Positioned(
              top: 20,
              right: 20,
              child: _questionTimerOverlay(context, session),
            ),
        ],
      ),
    );
  }

  Widget _questionTimerOverlay(BuildContext context, GameSession session) {
    final l10n = AppLocalizations.of(context)!;
    final theme = PresentationTheme.of(context);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: theme.cardColor.withValues(alpha: 0.94),
        borderRadius: BorderRadius.circular(theme.cardCornerRadius),
        border: Border.all(color: theme.cardBorderColor, width: 1.5),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
        child: IntrinsicHeight(
          child: Row(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: Text(
                  l10n.questionTimerLabel,
                  style: TextStyle(
                    color: theme.secondaryTextColor,
                    fontFamily: theme.fontFamily,
                    height: 1,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Center(
                child: QuestionCountdownDisplay(
                  remainingMilliseconds:
                      session.questionTimerRemainingMilliseconds,
                  deadlineEpochMilliseconds:
                      session.questionTimerDeadlineEpochMilliseconds,
                  isRunning: session.isQuestionTimerRunning,
                  style: TextStyle(
                    color: theme.accentColor,
                    fontSize: 36 * theme.scoreScale,
                    fontWeight: FontWeight.bold,
                    fontFamily: theme.fontFamily,
                    fontFeatures: const [FontFeature.tabularFigures()],
                    height: 1,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTopicsGrid(BuildContext context, GameSession session) {
    final presentationTheme = PresentationTheme.of(context);
    final topics = session.quiz.topics.toList();
    final teams = session.teams;

    return Padding(
      padding: EdgeInsets.fromLTRB(
        40 * presentationTheme.layoutSpacing,
        40 * presentationTheme.layoutSpacing,
        40 * presentationTheme.layoutSpacing,
        24 * presentationTheme.layoutSpacing,
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            session.quiz.title,
            style: TextStyle(
              fontSize: 42 * presentationTheme.titleScale,
              fontWeight: FontWeight.bold,
              color: presentationTheme.accentColor,
              fontFamily: presentationTheme.fontFamily,
            ),
            textAlign: TextAlign.center,
          ),
          SizedBox(height: 8 * presentationTheme.layoutSpacing),
          Text(
            session.quiz.description,
            style: TextStyle(
              fontSize: 18 * presentationTheme.topicTitleScale,
              color: presentationTheme.secondaryTextColor,
              fontFamily: presentationTheme.fontFamily,
            ),
            textAlign: TextAlign.center,
          ),
          SizedBox(height: 32 * presentationTheme.layoutSpacing),
          _topicsGrid(topics, session.topicsMetadata),
          SizedBox(height: 24 * presentationTheme.layoutSpacing),
          Divider(color: presentationTheme.cardBorderColor, height: 1),
          SizedBox(height: 20 * presentationTheme.layoutSpacing),
          ..._teamsScores(context, teams),
        ],
      ),
    );
  }

  Widget _topicsGrid(List<Topic> topics, Map<Topic, TopicMetadata> metadatas) =>
      Expanded(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final presentationTheme = PresentationTheme.of(context);
            final cardWidth = constraints.maxWidth < 320
                ? constraints.maxWidth
                : 320.0;
            return SingleChildScrollView(
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: constraints.maxHeight),
                child: Center(
                  child: Wrap(
                    alignment: WrapAlignment.center,
                    spacing: 24 * presentationTheme.layoutSpacing,
                    runSpacing: 24 * presentationTheme.layoutSpacing,
                    children: topics.map((topic) {
                      final meta = metadatas[topic] ?? TopicMetadata.init();
                      return SizedBox(
                        width: cardWidth,
                        child: ConstrainedBox(
                          constraints: BoxConstraints(
                            minHeight: 130 * presentationTheme.layoutSpacing,
                          ),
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

  Widget _topicCard(BuildContext context, Topic topic, TopicMetadata meta) {
    final l10n = AppLocalizations.of(context)!;
    final presentationTheme = PresentationTheme.of(context);
    final isEasyApproved =
        meta.easyQuestionMetadata == QuestionMetadata.approved;
    final isHardApproved =
        meta.hardQuestionMetadata == QuestionMetadata.approved;
    return Container(
      decoration: BoxDecoration(
        color: presentationTheme.cardColor,
        border: Border.all(color: presentationTheme.cardBorderColor, width: 2),
        borderRadius: BorderRadius.circular(presentationTheme.cardCornerRadius),
        boxShadow: [
          BoxShadow(
            color: presentationTheme.shadowColor.withValues(alpha: 0.25),
            blurRadius: presentationTheme.cardElevation * 2,
            offset: Offset(0, presentationTheme.cardElevation / 2),
          ),
        ],
      ),
      padding: EdgeInsets.all(presentationTheme.cardPadding),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            topic.title,
            style: TextStyle(
              fontSize: 20 * presentationTheme.topicTitleScale,
              fontWeight: FontWeight.bold,
              color: presentationTheme.cardTextColor,
              fontFamily: presentationTheme.fontFamily,
            ),
            textAlign: TextAlign.center,
          ),
          SizedBox(height: 10 * presentationTheme.layoutSpacing),
          Divider(color: presentationTheme.cardBorderColor, height: 1),
          SizedBox(height: 10 * presentationTheme.layoutSpacing),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _difficultyChip(
                label: l10n.easy,
                isEasy: true,
                isApproved: isEasyApproved,
                presentationTheme: presentationTheme,
              ),
              SizedBox(width: 10 * presentationTheme.layoutSpacing),
              _difficultyChip(
                label: l10n.hard,
                isEasy: false,
                isApproved: isHardApproved,
                presentationTheme: presentationTheme,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _difficultyChip({
    required String label,
    required bool isEasy,
    required bool isApproved,
    required PresentationTheme presentationTheme,
  }) {
    final backgroundColor = isApproved
        ? presentationTheme.completedStatusColor
        : isEasy
        ? presentationTheme.easyStatusColor
        : presentationTheme.hardStatusColor;
    final foregroundColor = isApproved
        ? presentationTheme.completedStatusTextColor
        : isEasy
        ? presentationTheme.easyStatusTextColor
        : presentationTheme.hardStatusTextColor;
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: 12 * presentationTheme.layoutSpacing,
        vertical: 6 * presentationTheme.layoutSpacing,
      ),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(presentationTheme.cardCornerRadius),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 16 * presentationTheme.scoreScale,
          fontWeight: FontWeight.bold,
          color: foregroundColor,
          fontFamily: presentationTheme.fontFamily,
        ),
      ),
    );
  }

  List<Widget> _teamsScores(BuildContext context, List<Team> teams) {
    if (teams.isEmpty) return [];
    final presentationTheme = PresentationTheme.of(context);
    return [
      Text(
        AppLocalizations.of(context)!.scoresOfTeams,
        style: TextStyle(
          fontSize: 13 * presentationTheme.scoreScale,
          fontWeight: FontWeight.bold,
          letterSpacing: 1.5,
          color: presentationTheme.secondaryTextColor,
          fontFamily: presentationTheme.fontFamily,
        ),
      ),
      SizedBox(height: 12 * presentationTheme.layoutSpacing),
      SizedBox(
        height: 100,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: teams.map((team) {
            return Container(
              constraints: const BoxConstraints(minWidth: 200, maxWidth: 280),
              margin: EdgeInsets.symmetric(
                horizontal: 12 * presentationTheme.layoutSpacing,
              ),
              decoration: BoxDecoration(
                color: presentationTheme.cardColor,
                borderRadius: BorderRadius.circular(
                  presentationTheme.cardCornerRadius,
                ),
                border: Border.all(
                  color: presentationTheme.cardBorderColor,
                  width: 1.5,
                ),
                boxShadow: [
                  BoxShadow(
                    color: presentationTheme.shadowColor.withValues(
                      alpha: 0.18,
                    ),
                    blurRadius: presentationTheme.cardElevation * 2,
                    offset: Offset(0, presentationTheme.cardElevation / 2),
                  ),
                ],
              ),
              padding: EdgeInsets.symmetric(
                horizontal: presentationTheme.cardPadding,
                vertical: 12 * presentationTheme.layoutSpacing,
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    team.name,
                    style: TextStyle(
                      fontSize: 20 * presentationTheme.scoreScale,
                      fontWeight: FontWeight.w800,
                      color: presentationTheme.cardTextColor,
                      fontFamily: presentationTheme.fontFamily,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  SizedBox(height: 4 * presentationTheme.layoutSpacing),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        team.score.toString(),
                        style: TextStyle(
                          fontSize: 28 * presentationTheme.scoreScale,
                          fontWeight: FontWeight.bold,
                          color: presentationTheme.accentColor,
                          fontFamily: presentationTheme.fontFamily,
                        ),
                      ),
                      SizedBox(width: 6 * presentationTheme.layoutSpacing),
                      Text(
                        '🏆',
                        style: TextStyle(
                          fontSize: 22 * presentationTheme.scoreScale,
                        ),
                      ),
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

  Widget _buildQuestionView(
    BuildContext context,
    Question question,
    GameSession session,
  ) {
    final l10n = AppLocalizations.of(context)!;
    final isActiveQuestionEasy =
        session.activeQuestionType == ActiveQuestionType.easy;
    final presentationTheme = PresentationTheme.of(context);
    final statusColor = isActiveQuestionEasy
        ? presentationTheme.easyStatusColor
        : presentationTheme.hardStatusColor;
    final statusOnContainerColor = isActiveQuestionEasy
        ? presentationTheme.easyStatusTextColor
        : presentationTheme.hardStatusTextColor;
    return Padding(
      padding: EdgeInsets.all(60 * presentationTheme.layoutSpacing),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Container(
            padding: EdgeInsets.symmetric(
              horizontal: presentationTheme.cardPadding,
              vertical: 8 * presentationTheme.layoutSpacing,
            ),
            decoration: BoxDecoration(
              color: statusColor,
              borderRadius: BorderRadius.circular(
                presentationTheme.cardCornerRadius,
              ),
              border: Border.all(color: statusColor, width: 1.5),
            ),
            child: Text(
              l10n.activeQuestionTitle(
                session.activeTopic!.title,
                isActiveQuestionEasy ? l10n.easy : l10n.hard,
              ),
              style: TextStyle(
                fontSize: 20 * presentationTheme.topicTitleScale,
                fontWeight: FontWeight.bold,
                color: statusOnContainerColor,
                fontFamily: presentationTheme.fontFamily,
              ),
            ),
          ),
          const Spacer(),
          Text(
            question.text,
            style: TextStyle(
              fontSize: 46 * presentationTheme.questionScale,
              fontWeight: FontWeight.w600,
              height: 1.4,
              color: presentationTheme.textColor,
              fontFamily: presentationTheme.fontFamily,
            ),
            textAlign: TextAlign.center,
          ),
          if (question.media != null) ...[
            SizedBox(height: 20 * presentationTheme.layoutSpacing),
            Flexible(
              flex: 3,
              child: QuestionMediaView(media: question.media!, maxHeight: 400),
            ),
          ],
          const Spacer(),
        ],
      ),
    );
  }
}
