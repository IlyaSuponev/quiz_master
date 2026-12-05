import 'dart:async';
import 'dart:io';

import 'package:audioplayers/audioplayers.dart';
import 'package:collection/collection.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:quiz_master/data/repositories/isar_game_session_repository.dart';
import 'package:quiz_master/domain/models/game_session.dart';
import 'package:quiz_master/domain/models/quiz.dart';
import 'package:quiz_master/domain/models/settings.dart';
import 'package:quiz_master/domain/models/topic.dart';
import 'package:quiz_master/domain/models/quiz_soundtrack.dart';
import 'package:quiz_master/data/storage/video_file_storage.dart';
import 'package:quiz_master/l10n/generated/app_localizations.dart';
import 'package:quiz_master/presentations/components/cards/topic_card.dart';
import 'package:quiz_master/presentations/components/question_media_view.dart';
import 'package:quiz_master/presentations/components/question_countdown_display.dart';
import 'package:quiz_master/presentations/components/title_bar.dart';
import 'package:quiz_master/presentations/components/winner_announcement.dart';
import 'package:quiz_master/presentations/services/background_music_policy.dart';
import 'package:quiz_master/presentations/services/playback_duration_limiter.dart';
import 'package:quiz_master/presentations/services/music_pattern_playback_service.dart';
import 'package:quiz_master/presentations/services/presenter_shortcuts.dart';

class _UndoGameActionIntent extends Intent {
  const _UndoGameActionIntent();
}

class _RedoGameActionIntent extends Intent {
  const _RedoGameActionIntent();
}

class GameControlScreen extends StatefulWidget {
  final IsarGameSessionRepository repo;
  final bool autoStartProjector;
  final int startSoundtrackMaxDurationSeconds;
  final int questionSoundtrackMaxDurationSeconds;
  final int endSoundtrackMaxDurationSeconds;
  final int soundtrackFadeOutDurationSeconds;
  final String? presenterShortcutsJson;
  final PresentationMode presentationMode;

  const GameControlScreen({
    super.key,
    required this.repo,
    this.autoStartProjector = false,
    this.startSoundtrackMaxDurationSeconds = 15,
    this.questionSoundtrackMaxDurationSeconds = 3,
    this.endSoundtrackMaxDurationSeconds = 15,
    this.soundtrackFadeOutDurationSeconds = 2,
    this.presenterShortcutsJson,
    this.presentationMode = Settings.defaultPresentationMode,
  });

  @override
  State<GameControlScreen> createState() => _GameControlScreenState();
}

class _GameControlScreenState extends State<GameControlScreen> {
  @override
  void initState() {
    super.initState();
    final configuredShortcuts = PresenterShortcutConfiguration.fromJson(
      widget.presenterShortcutsJson,
    );
    _presenterShortcuts = configuredShortcuts.conflictingActions.isEmpty
        ? configuredShortcuts
        : PresenterShortcutConfiguration.defaults();
    FocusManager.instance.addEarlyKeyEventHandler(_handlePresenterShortcut);
    if (widget.autoStartProjector) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) unawaited(_toggleProjector());
      });
    }
  }

  void _changeTeamScore(
    GameSession session,
    Team team,
    int idx,
    int modifier,
  ) async {
    if (session.status == GameStatus.finish) return;
    final newTeam = team.copy(score: team.score + modifier);
    final updatedTeams = List<Team>.from(session.teams);
    updatedTeams[idx] = newTeam;
    var updatedSession = session.withUndoSnapshot();
    final activeTopic = session.activeTopic;
    if (activeTopic != null) {
      final meta =
          updatedSession.topicsMetadata[activeTopic] ?? TopicMetadata.init();
      updatedSession = updatedSession
          .switchTopicMetadata(topic: activeTopic, meta: meta.approveActive())
          .copy(activeTopicGenerator: () => null)
          .resetQuestionTimer();
    }
    await widget.repo.update(updatedSession.copy(teams: updatedTeams));
  }

  KeyEventResult _handlePresenterShortcut(KeyEvent event) {
    if (event is! KeyDownEvent || !_canHandlePresenterShortcuts()) {
      return KeyEventResult.ignored;
    }
    final shortcut = _presenterShortcuts.bindings.entries
        .where((entry) => _matchesShortcut(event, entry.value))
        .firstOrNull;
    if (shortcut == null) return KeyEventResult.ignored;
    final session = _currentSession;
    if (session == null) return KeyEventResult.ignored;

    switch (shortcut.key) {
      case PresenterShortcutAction.activateQuestion:
        _activateFocusedQuestion(session);
      case PresenterShortcutAction.closeQuestion:
        if (session.activeTopic != null) {
          unawaited(_closeActiveQuestion(session));
        }
      case PresenterShortcutAction.toggleTimer:
        if (session.activeTopic != null) {
          unawaited(_toggleQuestionTimer(session));
        }
      case PresenterShortcutAction.resetTimer:
        if (session.activeTopic != null) {
          unawaited(_resetQuestionTimer(session));
        }
      case PresenterShortcutAction.playStartSound:
        unawaited(
          _playSoundtrack(
            session.quiz.startSoundtrack,
            maxDurationSeconds: widget.startSoundtrackMaxDurationSeconds,
          ),
        );
      case PresenterShortcutAction.stopSound:
        unawaited(_stopSoundtrack());
    }
    return KeyEventResult.handled;
  }

  bool _matchesShortcut(KeyEvent event, PresenterShortcut shortcut) {
    final keyboard = HardwareKeyboard.instance;
    return event.logicalKey.keyId == shortcut.logicalKeyId &&
        keyboard.isControlPressed == shortcut.control &&
        keyboard.isAltPressed == shortcut.alt &&
        keyboard.isShiftPressed == shortcut.shift &&
        keyboard.isMetaPressed == shortcut.meta;
  }

  bool _canHandlePresenterShortcuts() {
    if (!mounted) return false;
    final route = ModalRoute.of(context);
    if (route != null && !route.isCurrent) return false;
    final focusContext = FocusManager.instance.primaryFocus?.context;
    if (focusContext == null) return true;
    var textInputHasFocus = false;
    focusContext.visitAncestorElements((element) {
      if (element.widget is EditableText) {
        textInputHasFocus = true;
        return false;
      }
      return true;
    });
    return !textInputHasFocus;
  }

  void _activateFocusedQuestion(GameSession session) {
    final topicId = _focusedQuestionTopicId;
    final type = _focusedQuestionType;
    if (topicId == null || type == null) return;
    final topic = session.quiz.topics.firstWhereOrNull(
      (item) => item.id == topicId,
    );
    if (topic == null) return;
    final metadata = session.topicsMetadata[topic] ?? TopicMetadata.init();
    final questionStatus = type == ActiveQuestionType.easy
        ? metadata.easyQuestionMetadata
        : metadata.hardQuestionMetadata;
    if (questionStatus != QuestionMetadata.inGame) return;
    unawaited(_activateQuestion(session, topic, type));
  }

  void _onQuestionFocusChanged(
    Topic topic,
    ActiveQuestionType type,
    bool hasFocus,
  ) {
    if (hasFocus) {
      _focusedQuestionTopicId = topic.id;
      _focusedQuestionType = type;
    } else if (_focusedQuestionTopicId == topic.id &&
        _focusedQuestionType == type) {
      _focusedQuestionTopicId = null;
      _focusedQuestionType = null;
    }
  }

  void _monitorQuestionTimer(GameSession session) {
    final deadline = session.questionTimerDeadlineEpochMilliseconds;
    if (_monitoredQuestionTimerDeadline == deadline) return;
    _monitoredQuestionTimerDeadline = deadline;
    _questionTimerExpiryMonitor?.cancel();
    _questionTimerExpiryMonitor = null;
    if (deadline == null || !session.isQuestionTimerRunning) return;
    final remaining = deadline - DateTime.now().millisecondsSinceEpoch;
    _questionTimerExpiryMonitor = Timer(
      Duration(milliseconds: remaining > 0 ? remaining : 0),
      () => unawaited(_completeQuestionTimerAtDeadline(deadline)),
    );
  }

  Future<void> _completeQuestionTimerAtDeadline(int deadline) async {
    if (!mounted) return;
    final result = await widget.repo.read(1);
    result.fold((latestSession) {
      if (latestSession.questionTimerDeadlineEpochMilliseconds != deadline ||
          latestSession.questionTimerRemainingAt() > 0) {
        return;
      }
      unawaited(widget.repo.update(latestSession.completeQuestionTimer()));
    }, (_) {});
  }

  Future<void> _toggleQuestionTimer(GameSession session) async {
    if (session.activeTopic == null) return;
    final updated = session.isQuestionTimerRunning
        ? session.pauseQuestionTimer()
        : session.startQuestionTimer();
    final result = await widget.repo.update(updated);
    result.fold(
      _monitorQuestionTimer,
      (error) => _showTimerError(error.toString()),
    );
  }

  Future<void> _resetQuestionTimer(GameSession session) async {
    if (session.activeTopic == null) return;
    final result = await widget.repo.update(session.resetQuestionTimer());
    result.fold(
      _monitorQuestionTimer,
      (error) => _showTimerError(error.toString()),
    );
  }

  void _showTimerError(String error) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          AppLocalizations.of(context)!.couldNotUpdateQuestionTimer(error),
        ),
        backgroundColor: Theme.of(context).colorScheme.error,
      ),
    );
  }

  Future<void> _closeActiveQuestion(GameSession session) async {
    final activeTopic = session.activeTopic;
    if (activeTopic == null) return;

    final metadata =
        session.topicsMetadata[activeTopic] ?? TopicMetadata.init();
    final completedSession = session
        .withUndoSnapshot()
        .switchTopicMetadata(topic: activeTopic, meta: metadata.approveActive())
        .copy(activeTopicGenerator: () => null)
        .resetQuestionTimer();
    await widget.repo.update(completedSession);
  }

  Future<void> _announceWinner(GameSession session) async {
    if (!session.canAnnounceWinner) return;

    final result = await widget.repo.update(
      session
          .withUndoSnapshot()
          .copy(status: GameStatus.finish)
          .resetQuestionTimer(),
    );
    if (!mounted) return;
    result.fold(
      (_) => _playGameEndSoundtrack(session),
      (error) => ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            AppLocalizations.of(context)!
                .couldNotAnnounceWinner(error.toString()),
          ),
          backgroundColor: Theme.of(context).colorScheme.error,
        ),
      ),
    );
  }

  void _playGameEndSoundtrack(GameSession session) {
    unawaited(
      _playSoundtrack(
        session.endGameSoundtrack,
        maxDurationSeconds: widget.endSoundtrackMaxDurationSeconds,
      ),
    );
  }

  Future<void> _undoLastAction(GameSession session) async {
    if (!session.canUndo) return;

    final result = await widget.repo.update(session.undoLastAction());
    if (!mounted) return;

    result.fold(
      (_) => ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(AppLocalizations.of(context)!.actionUndone)),
      ),
      (error) => ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            AppLocalizations.of(context)!.couldNotUndoAction(error.toString()),
          ),
          backgroundColor: Theme.of(context).colorScheme.error,
        ),
      ),
    );
  }

  Future<void> _redoLastAction(GameSession session) async {
    if (!session.canRedo) return;

    final redoneSession = session.redoLastAction();
    final announcesWinner =
        session.status != GameStatus.finish &&
        redoneSession.status == GameStatus.finish;
    final result = await widget.repo.update(redoneSession);
    if (!mounted) return;

    result.fold(
      (_) {
        if (announcesWinner) _playGameEndSoundtrack(redoneSession);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(AppLocalizations.of(context)!.actionRedone)),
        );
      },
      (error) => ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            AppLocalizations.of(context)!.couldNotRedoAction(error.toString()),
          ),
          backgroundColor: Theme.of(context).colorScheme.error,
        ),
      ),
    );
  }

  Future<void> _activateQuestion(
    GameSession session,
    Topic topic,
    ActiveQuestionType type,
  ) async {
    if (type == ActiveQuestionType.none) {
      debugPrint("Can't activate topic without activation question");
      return;
    }
    debugPrint("Activate ${type.name} question form topic '${topic.title}'");

    final updatedSession = session
        .withUndoSnapshot()
        .copy(activeTopicGenerator: () => topic)
        .resetQuestionTimer();
    final activeTopicMetadata =
        updatedSession.topicsMetadata[topic] ?? TopicMetadata.init();
    final result = await widget.repo.update(
      updatedSession.switchTopicMetadata(
        topic: topic,
        meta: activeTopicMetadata.activate(type),
      ),
    );
    result.fold(
      (_) => unawaited(
        _playSoundtrack(
          session.quiz.questionSoundtrack,
          maxDurationSeconds: widget.questionSoundtrackMaxDurationSeconds,
        ),
      ),
      (_) {},
    );
  }

  AudioPlayer? _soundtrackPlayer;
  AudioPlayer? _backgroundMusicPlayer;
  String? _backgroundMusicTrackKey;
  double? _lastBackgroundMusicVolume;
  bool _isBackgroundMusicPaused = false;
  bool _isBackgroundMusicReady = false;
  bool _backgroundMusicMutedForQuestionMedia = false;
  bool _backgroundMusicDuckedForEffect = false;
  Timer? _backgroundMusicDuckTimer;
  StreamSubscription<void>? _soundtrackCompletionSubscription;
  final MusicPatternPlaybackService _patternPlaybackService =
      MusicPatternPlaybackService();
  final PlaybackDurationLimiter _soundtrackDurationLimiter =
      PlaybackDurationLimiter();
  int _soundtrackRequestGeneration = 0;
  int _activeSoundtrackGeneration = 0;
  Timer? _questionTimerExpiryMonitor;
  int? _monitoredQuestionTimerDeadline;
  late PresenterShortcutConfiguration _presenterShortcuts;
  GameSession? _currentSession;
  int? _focusedQuestionTopicId;
  ActiveQuestionType? _focusedQuestionType;

  Future<void> _playSoundtrack(
    QuizSoundtrack? soundtrack, {
    required int maxDurationSeconds,
  }) async {
    if (soundtrack == null) return;
    final requestGeneration = ++_soundtrackRequestGeneration;
    _activeSoundtrackGeneration = requestGeneration;
    await _soundtrackCompletionSubscription?.cancel();
    _soundtrackCompletionSubscription = null;
    _duckBackgroundMusic(
      maxDurationSeconds > 0 ? Duration(seconds: maxDurationSeconds) : null,
    );
    try {
      _soundtrackDurationLimiter.cancel();
      final pattern = soundtrack.pattern;
      if (pattern != null) {
        final audioPlayer = _soundtrackPlayer;
        if (audioPlayer != null) await audioPlayer.stop();
        await _patternPlaybackService.stop();
        if (!mounted || requestGeneration != _soundtrackRequestGeneration) {
          return;
        }
        await _patternPlaybackService.play(
          patternSoundtrack: pattern,
          resolveSample: (sample) async {
            final sourcePath = sample.sourcePath;
            return sourcePath ??
                await VideoFileStorage.instance.resolveAudio(sample.fileId!);
          },
          playbackLimit: maxDurationSeconds > 0
              ? Duration(seconds: maxDurationSeconds)
              : null,
          fadeOutDuration: Duration(
            seconds: widget.soundtrackFadeOutDurationSeconds,
          ),
        );
        return;
      }

      await _patternPlaybackService.stop();
      final path =
          soundtrack.sourcePath ??
          await VideoFileStorage.instance.resolveAudio(soundtrack.fileId!);
      if (!mounted || requestGeneration != _soundtrackRequestGeneration) return;

      final player = _soundtrackPlayer ??= AudioPlayer();
      await player.stop();
      await player.setReleaseMode(ReleaseMode.stop);
      await player.setVolume(1);
      await player.setSource(DeviceFileSource(path));
      Duration? trackDuration;
      try {
        trackDuration = await player.getDuration();
      } catch (error) {
        debugPrint('Could not read soundtrack duration: $error');
      }
      _soundtrackCompletionSubscription = player.onPlayerComplete.listen((_) {
        if (_activeSoundtrackGeneration == requestGeneration) {
          _restoreBackgroundMusicAfterEffect();
        }
      });
      await player.resume();

      final playbackLimit = maxDurationSeconds > 0
          ? Duration(seconds: maxDurationSeconds)
          : null;
      final exceedsLimit = shouldApplyPlaybackLimit(
        trackDuration: trackDuration,
        playbackLimit: playbackLimit,
      );
      if (_activeSoundtrackGeneration == requestGeneration && exceedsLimit) {
        _soundtrackDurationLimiter.start(
          duration: playbackLimit,
          fadeOutDuration: Duration(
            seconds: widget.soundtrackFadeOutDurationSeconds,
          ),
          onVolumeChanged: (volume) =>
              _setSoundtrackVolume(requestGeneration, player, volume),
          onLimit: () => _stopSoundtrackAtLimit(requestGeneration),
        );
      }
    } catch (error) {
      if (_activeSoundtrackGeneration == requestGeneration) {
        _restoreBackgroundMusicAfterEffect();
      }
      debugPrint('Could not play quiz soundtrack: $error');
    }
  }

  void _setSoundtrackVolume(int generation, AudioPlayer player, double volume) {
    if (generation != _activeSoundtrackGeneration) return;
    unawaited(
      player.setVolume(volume).catchError((Object error) {
        debugPrint('Could not fade quiz soundtrack: $error');
      }),
    );
  }

  void _stopSoundtrackAtLimit(int generation) {
    if (generation != _activeSoundtrackGeneration) return;
    _restoreBackgroundMusicAfterEffect();
    unawaited(_patternPlaybackService.stop());
    final player = _soundtrackPlayer;
    if (player == null) return;
    unawaited(
      player.stop().catchError((Object error) {
        debugPrint('Could not stop quiz soundtrack: $error');
      }),
    );
  }

  Future<void> _stopSoundtrack() async {
    _activeSoundtrackGeneration = ++_soundtrackRequestGeneration;
    _soundtrackDurationLimiter.cancel();
    await _soundtrackCompletionSubscription?.cancel();
    _soundtrackCompletionSubscription = null;
    _restoreBackgroundMusicAfterEffect();
    await _patternPlaybackService.stop();
    final player = _soundtrackPlayer;
    if (player != null) await player.stop();
  }

  Process? _projectorProcess;
  Socket? _projectorControlConnection;
  bool get isProjectorLive => _projectorProcess != null;

  Future<void> _toggleProjector() async {
    final projectorProcess = _projectorProcess;
    if (projectorProcess != null) {
      final connection = _projectorControlConnection;
      setState(() {
        _projectorProcess = null;
        _projectorControlConnection = null;
      });
      connection?.destroy();
      projectorProcess.kill();
      debugPrint("Deactivate projector process");
      return;
    }

    ServerSocket? controlServer;
    Process? startedProcess;
    Socket? controlConnection;
    try {
      controlServer = await ServerSocket.bind(InternetAddress.loopbackIPv4, 0);
      final connectionFuture = controlServer.first;
      startedProcess = await Process.start(Platform.resolvedExecutable, [
        if (widget.presentationMode == PresentationMode.website)
          '--website-presentation'
        else
          '--second-window',
        '--parent-port=${controlServer.port}',
      ]);
      controlConnection = await connectionFuture.timeout(
        const Duration(seconds: 10),
      );
      await controlServer.close();

      if (!mounted) {
        controlConnection.destroy();
        startedProcess.kill();
        return;
      }

      final process = startedProcess;
      final connection = controlConnection;
      setState(() {
        _projectorProcess = process;
        _projectorControlConnection = connection;
      });

      debugPrint("Activate projector process");
      process.exitCode.then((_) {
        if (mounted && identical(_projectorProcess, process)) {
          setState(() {
            _projectorProcess = null;
            _projectorControlConnection = null;
          });
          debugPrint("Projector process was closed by user");
        }
      });
    } catch (e) {
      await controlServer?.close();
      controlConnection?.destroy();
      startedProcess?.kill();
      debugPrint("Error on activate projector process: $e");
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              AppLocalizations.of(context)!
                  .couldNotActivateProjector(e.toString()),
            ),
            backgroundColor: Theme.of(context).colorScheme.error,
          ),
        );
      }
    }
  }

  void _syncBackgroundMusic(Quiz quiz) {
    final soundtrack = quiz.backgroundSoundtrack;
    if (soundtrack == null) {
      _backgroundMusicTrackKey = null;
      final player = _backgroundMusicPlayer;
      if (player != null) unawaited(player.stop());
      _lastBackgroundMusicVolume = null;
      _isBackgroundMusicReady = false;
      _isBackgroundMusicPaused = false;
      return;
    }

    final trackKey =
        soundtrack.fileId ?? soundtrack.sourcePath ?? soundtrack.fileName;
    if (_backgroundMusicTrackKey == trackKey) {
      _applyBackgroundMusicVolume();
      return;
    }
    _backgroundMusicTrackKey = trackKey;
    _lastBackgroundMusicVolume = null;
    _isBackgroundMusicReady = false;
    unawaited(_startBackgroundMusic(soundtrack, trackKey));
  }

  Future<void> _startBackgroundMusic(
    QuizSoundtrack soundtrack,
    String trackKey,
  ) async {
    try {
      final path =
          soundtrack.sourcePath ??
          await VideoFileStorage.instance.resolveAudio(soundtrack.fileId!);
      if (!mounted || trackKey != _backgroundMusicTrackKey) return;
      final player = _backgroundMusicPlayer ??= AudioPlayer();
      await player.stop();
      await player.setReleaseMode(ReleaseMode.loop);
      await player.setVolume(0);
      await player.setSource(DeviceFileSource(path));
      _isBackgroundMusicReady = true;
      _lastBackgroundMusicVolume = 0;
      _applyBackgroundMusicVolume();
      if (!_isBackgroundMusicPaused) await player.resume();
    } catch (error) {
      _isBackgroundMusicReady = false;
      debugPrint('Could not play background music: $error');
    }
  }

  Future<void> _toggleBackgroundMusic() async {
    final shouldPause = !_isBackgroundMusicPaused;
    setState(() => _isBackgroundMusicPaused = shouldPause);

    final player = _backgroundMusicPlayer;
    if (player == null || !_isBackgroundMusicReady) return;

    try {
      if (shouldPause) {
        await player.pause();
      } else {
        final quiz = _currentSession?.quiz;
        if (quiz != null) {
          final effectiveVolume = BackgroundMusicPolicy.effectiveVolume(
            volumePercent: quiz.backgroundMusicVolumePercent,
            mutedForQuestionMedia: _backgroundMusicMutedForQuestionMedia,
            duckedForEffect: _backgroundMusicDuckedForEffect,
          );
          await player.setVolume(effectiveVolume);
          _lastBackgroundMusicVolume = effectiveVolume;
        }
        await player.resume();
      }
    } catch (error) {
      if (!mounted) return;
      setState(() => _isBackgroundMusicPaused = !shouldPause);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            AppLocalizations.of(context)!
                .couldNotChangeBackgroundMusic(error.toString()),
          ),
          backgroundColor: Theme.of(context).colorScheme.error,
        ),
      );
    }
  }

  void _syncQuestionMediaBackgroundMute(GameSession session) {
    final topic = session.activeTopic;
    final question = topic == null
        ? null
        : switch (session.activeQuestionType) {
            ActiveQuestionType.easy => topic.easyQuestion,
            ActiveQuestionType.hard => topic.hardQuestion,
            ActiveQuestionType.none => null,
          };
    final shouldMute = BackgroundMusicPolicy.shouldMuteForQuestionMedia(
      question?.media,
    );
    if (_backgroundMusicMutedForQuestionMedia == shouldMute) return;
    _backgroundMusicMutedForQuestionMedia = shouldMute;
    _applyBackgroundMusicVolume();
  }

  void _duckBackgroundMusic(Duration? duration) {
    _backgroundMusicDuckTimer?.cancel();
    _backgroundMusicDuckedForEffect = true;
    _applyBackgroundMusicVolume();
    if (duration != null && duration > Duration.zero) {
      _backgroundMusicDuckTimer = Timer(
        duration,
        _restoreBackgroundMusicAfterEffect,
      );
    }
  }

  void _restoreBackgroundMusicAfterEffect() {
    _backgroundMusicDuckTimer?.cancel();
    _backgroundMusicDuckTimer = null;
    if (!_backgroundMusicDuckedForEffect) return;
    _backgroundMusicDuckedForEffect = false;
    _applyBackgroundMusicVolume();
  }

  void _applyBackgroundMusicVolume() {
    final quiz = _currentSession?.quiz;
    final player = _backgroundMusicPlayer;
    if (quiz == null || player == null) return;
    final effectiveVolume = BackgroundMusicPolicy.effectiveVolume(
      volumePercent: quiz.backgroundMusicVolumePercent,
      mutedForQuestionMedia: _backgroundMusicMutedForQuestionMedia,
      duckedForEffect: _backgroundMusicDuckedForEffect,
    );
    if (_lastBackgroundMusicVolume == effectiveVolume) return;
    _lastBackgroundMusicVolume = effectiveVolume;
    unawaited(
      player.setVolume(effectiveVolume).catchError((Object error) {
        debugPrint('Could not change background music volume: $error');
      }),
    );
  }

  @override
  void dispose() {
    FocusManager.instance.removeEarlyKeyEventHandler(_handlePresenterShortcut);
    _questionTimerExpiryMonitor?.cancel();
    _backgroundMusicDuckTimer?.cancel();
    _projectorControlConnection?.destroy();
    _projectorProcess?.kill();
    _soundtrackDurationLimiter.cancel();
    _activeSoundtrackGeneration = ++_soundtrackRequestGeneration;
    unawaited(_soundtrackCompletionSubscription?.cancel());
    _soundtrackCompletionSubscription = null;
    final soundtrackPlayer = _soundtrackPlayer;
    _soundtrackPlayer = null;
    if (soundtrackPlayer != null) unawaited(soundtrackPlayer.dispose());
    final backgroundMusicPlayer = _backgroundMusicPlayer;
    _backgroundMusicPlayer = null;
    if (backgroundMusicPlayer != null) {
      unawaited(backgroundMusicPlayer.dispose());
    }
    unawaited(_patternPlaybackService.dispose());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder(
      stream: widget.repo.watch(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return _onLoading(context);
        }
        final data = snapshot.data;
        if (!snapshot.hasData || snapshot.hasError || data == null) {
          return _onErrorOnLoading(context);
        }
        return data.fold((sessions) {
          if (sessions.isEmpty) return _onErrorOnLoading(context);
          return _onSuccess(context, sessions.first);
        }, (ex) => _onErrorOnLoading(context));
      },
    );
  }

  Widget _onSuccess(BuildContext context, GameSession session) {
    _currentSession = session;
    _syncBackgroundMusic(session.quiz);
    _syncQuestionMediaBackgroundMute(session);
    _monitorQuestionTimer(session);
    final l10n = AppLocalizations.of(context)!;
    final colorScheme = Theme.of(context).colorScheme;
    return Shortcuts(
      shortcuts: const <ShortcutActivator, Intent>{
        SingleActivator(LogicalKeyboardKey.keyZ, control: true):
            _UndoGameActionIntent(),
        SingleActivator(LogicalKeyboardKey.keyY, control: true):
            _RedoGameActionIntent(),
        SingleActivator(LogicalKeyboardKey.keyZ, control: true, shift: true):
            _RedoGameActionIntent(),
      },
      child: Actions(
        actions: <Type, Action<Intent>>{
          _UndoGameActionIntent: CallbackAction<_UndoGameActionIntent>(
            onInvoke: (_) {
              unawaited(_undoLastAction(session));
              return null;
            },
          ),
          _RedoGameActionIntent: CallbackAction<_RedoGameActionIntent>(
            onInvoke: (_) {
              unawaited(_redoLastAction(session));
              return null;
            },
          ),
        },
        child: Focus(
          autofocus: true,
          child: Scaffold(
            appBar: titleBar(
              context: context,
              subtitle: l10n.gameTitle(session.quiz.title),
              actions: [
                IconButton(
                  onPressed: session.canUndo
                      ? () => _undoLastAction(session)
                      : null,
                  tooltip: l10n.undoLastAction,
                  icon: const Icon(Icons.undo),
                ),
                IconButton(
                  onPressed: session.canRedo
                      ? () => _redoLastAction(session)
                      : null,
                  tooltip: l10n.redoLastAction,
                  icon: const Icon(Icons.redo),
                ),
                if (session.quiz.backgroundSoundtrack != null)
                  IconButton(
                    key: const ValueKey('toggleBackgroundMusicButton'),
                    onPressed: _toggleBackgroundMusic,
                    tooltip: _isBackgroundMusicPaused
                        ? l10n.resumeBackgroundMusic
                        : l10n.pauseBackgroundMusic,
                    icon: Icon(
                      _isBackgroundMusicPaused ? Icons.play_arrow : Icons.pause,
                    ),
                  ),
                if (session.quiz.startSoundtrack != null)
                  Tooltip(
                    message: l10n.playStartSound,
                    child: OutlinedButton.icon(
                      onPressed: () => _playSoundtrack(
                        session.quiz.startSoundtrack,
                        maxDurationSeconds:
                            widget.startSoundtrackMaxDurationSeconds,
                      ),
                      icon: const Icon(Icons.play_arrow),
                      label: Text(l10n.startSound),
                    ),
                  ),
                OutlinedButton.icon(
                  onPressed: _toggleProjector,
                  style: OutlinedButton.styleFrom(
                    foregroundColor: isProjectorLive
                        ? colorScheme.onTertiaryContainer
                        : colorScheme.onSurface,
                    side: BorderSide(
                      color: isProjectorLive
                          ? colorScheme.tertiary
                          : colorScheme.outline,
                    ),
                    backgroundColor: isProjectorLive
                        ? colorScheme.tertiaryContainer
                        : null,
                  ),
                  icon: Icon(
                    widget.presentationMode == PresentationMode.website
                        ? Icons.link
                        : isProjectorLive
                        ? Icons.videocam
                        : Icons.videocam_off,
                    size: 18,
                  ),
                  label: Text(
                    widget.presentationMode == PresentationMode.website
                        ? isProjectorLive
                              ? l10n.presentationLinkOn
                              : l10n.presentationLinkOff
                        : isProjectorLive
                        ? l10n.projectorOn
                        : l10n.projectorOff,
                    style: const TextStyle(fontSize: 13),
                  ),
                ),
              ],
            ),
            body: Column(
              children: [
                Expanded(
                  child: session.status == GameStatus.finish
                      ? WinnerAnnouncement(
                          winners: session.winners,
                          compact: true,
                        )
                      : Column(
                          children: [
                            _gameControler(context, session),
                            if (session.canAnnounceWinner)
                              Padding(
                                padding: const EdgeInsets.fromLTRB(
                                  12,
                                  4,
                                  12,
                                  12,
                                ),
                                child: SizedBox(
                                  width: double.infinity,
                                  child: FilledButton.icon(
                                    onPressed: () => _announceWinner(session),
                                    icon: const Icon(Icons.emoji_events),
                                    label: Text(l10n.announceWinner),
                                  ),
                                ),
                              ),
                          ],
                        ),
                ),
                const Divider(),
                _scoreControler(context, session),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _scoreControler(BuildContext context, GameSession session) => SizedBox(
    height: 150,
    child: Row(
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: session.teams
          .mapIndexed(
            (idx, team) => Expanded(
              child: _teamScoreController(context, session, team, idx),
            ),
          )
          .toList(),
    ),
  );

  Widget _teamScoreController(
    BuildContext context,
    GameSession session,
    Team team,
    int idx,
  ) {
    final colorScheme = Theme.of(context).colorScheme;
    List<Widget> l = [];
    if (session.activeQuestionType != ActiveQuestionType.none) {
      final isActiveQuestionEasy =
          session.activeQuestionType == ActiveQuestionType.easy;
      final points = isActiveQuestionEasy
          ? session.scorePointsForEasy
          : session.scorePointsForHard;
      l = [
        OutlinedButton(
          onPressed: () => _changeTeamScore(session, team, idx, points),
          style: OutlinedButton.styleFrom(
            padding: const EdgeInsets.symmetric(horizontal: 10),
            minimumSize: const Size(44, 28),
            textStyle: const TextStyle(fontSize: 12),
          ),
          child: Text("+$points"),
        ),
        const SizedBox(width: 6),
      ];
    }
    return Card(
      elevation: 2,
      margin: const EdgeInsets.symmetric(vertical: 6.0, horizontal: 6.0),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8.0, horizontal: 12.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              team.name,
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 15,
                color: colorScheme.onSurface,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 2),

            Text(
              "${team.score} 🏆",
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 20,
                color: colorScheme.primary,
              ),
            ),
            const SizedBox(height: 6),

            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                ...l,
                IconButton(
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(
                    minWidth: 32,
                    minHeight: 32,
                  ),
                  icon: Icon(
                    Icons.remove_circle_outline,
                    color: Theme.of(context).colorScheme.error,
                    size: 18,
                  ),
                  onPressed: session.status == GameStatus.finish
                      ? null
                      : () => _changeTeamScore(session, team, idx, -5),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _gameControler(BuildContext context, GameSession session) => Expanded(
    flex: 1,
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 4.0),
      child: session.activeTopic == null
          ? _onNotHaveActiveTopic(context, session)
          : _onHaveActiveTopic(context, session),
    ),
  );

  Widget _onNotHaveActiveTopic(BuildContext context, GameSession session) {
    final topicSet = session.quiz.topics;

    if (topicSet.isEmpty) {
      return Center(
        child: Text(
          AppLocalizations.of(context)!.noTopicsInQuiz,
          style: TextStyle(
            color: Theme.of(context).colorScheme.onSurfaceVariant,
            fontStyle: FontStyle.italic,
          ),
        ),
      );
    }

    return _topicList(context: context, session: session, topics: topicSet);
  }

  Widget _topicList({
    required BuildContext context,
    required GameSession session,
    required Set<Topic> topics,
  }) {
    return ListView.builder(
      scrollDirection: Axis.vertical,
      itemCount: topics.length,
      itemBuilder: (context, idx) {
        final currentTopic = topics.elementAt(idx);
        final meta =
            session.topicsMetadata[currentTopic] ?? TopicMetadata.init();
        return TopicCard.game(
          model: currentTopic,
          onQuestionFocus: _onQuestionFocusChanged,
          easyQuestionGameInfo: QuestionGameInfo(
            meta: meta.easyQuestionMetadata,
            onActivateQuestion: (_) => _activateQuestion(
              session,
              currentTopic,
              ActiveQuestionType.easy,
            ),
          ),
          hardQuestionGameInfo: QuestionGameInfo(
            meta: meta.hardQuestionMetadata,
            onActivateQuestion: (_) => _activateQuestion(
              session,
              currentTopic,
              ActiveQuestionType.hard,
            ),
          ),
        );
      },
    );
  }

  Widget _onHaveActiveTopic(BuildContext context, GameSession session) {
    final l10n = AppLocalizations.of(context)!;
    final isActiveQuestionEasy =
        session.activeQuestionType == ActiveQuestionType.easy;
    final liveQuestion = isActiveQuestionEasy
        ? session.activeTopic!.easyQuestion
        : session.activeTopic!.hardQuestion;

    final int currentPoints = isActiveQuestionEasy
        ? session.scorePointsForEasy
        : session.scorePointsForHard;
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
      padding: const EdgeInsets.only(left: 8.0),
      child: Card(
        elevation: 3,
        color: colorScheme.surfaceContainerHigh,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12.0),
        ),
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: statusContainerColor,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: statusColor),
                ),
                child: Text(
                  l10n.activeQuestionWithPoints(
                    isActiveQuestionEasy ? l10n.easy : l10n.hard,
                    currentPoints,
                  ),
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                    color: statusOnContainerColor,
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(l10n.questionTimerLabel),
                  const SizedBox(width: 12),
                  QuestionCountdownDisplay(
                    remainingMilliseconds:
                        session.questionTimerRemainingMilliseconds,
                    deadlineEpochMilliseconds:
                        session.questionTimerDeadlineEpochMilliseconds,
                    isRunning: session.isQuestionTimerRunning,
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontFeatures: const [FontFeature.tabularFigures()],
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  IconButton(
                    tooltip: session.isQuestionTimerRunning
                        ? l10n.pauseQuestionTimer
                        : l10n.startQuestionTimer,
                    onPressed: () => _toggleQuestionTimer(session),
                    icon: Icon(
                      session.isQuestionTimerRunning
                          ? Icons.pause_circle_outline
                          : Icons.play_circle_outline,
                    ),
                  ),
                  IconButton(
                    tooltip: l10n.resetQuestionTimer,
                    onPressed: () => _resetQuestionTimer(session),
                    icon: const Icon(Icons.restart_alt),
                  ),
                ],
              ),
              const Spacer(),
              Text(
                l10n.questionLabel,
                style: TextStyle(
                  color: colorScheme.onSurfaceVariant,
                  fontSize: 12,
                  fontStyle: FontStyle.italic,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                liveQuestion.text,
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                  color: colorScheme.onSurface,
                  height: 1.3,
                ),
                textAlign: TextAlign.center,
              ),
              if (liveQuestion.media != null) ...[
                const SizedBox(height: 8),
                QuestionMediaView(media: liveQuestion.media!, maxHeight: 100),
              ],
              const SizedBox(height: 16),

              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: colorScheme.secondaryContainer,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: RichText(
                  textAlign: TextAlign.center,
                  text: TextSpan(
                    style: TextStyle(
                      fontSize: 15,
                      color: colorScheme.onSecondaryContainer,
                    ),
                    children: [
                      TextSpan(
                        text: '${l10n.answerLabel}\n',
                        style: TextStyle(
                          color: colorScheme.onSecondaryContainer,
                          fontSize: 12,
                          height: 1.5,
                        ),
                      ),
                      TextSpan(
                        text: liveQuestion.answer,
                        style: TextStyle(
                          color: colorScheme.onSecondaryContainer,
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const Spacer(),
              const Divider(),
              const SizedBox(height: 6),

              SizedBox(
                width: double.infinity,
                height: 40,
                child: ElevatedButton.icon(
                  onPressed: () async {
                    debugPrint("Close question");
                    await _closeActiveQuestion(session);
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: colorScheme.primary,
                    foregroundColor: colorScheme.onPrimary,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  icon: const Icon(Icons.grid_view, size: 16),
                  label: Text(
                    l10n.closeQuestion,
                    style: const TextStyle(fontSize: 13),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _onLoading(BuildContext context) => Scaffold(
    appBar: titleBar(
      context: context,
      subtitle: AppLocalizations.of(context)!.gameLoading,
    ),
    body: Center(child: CircularProgressIndicator()),
  );

  Widget _onErrorOnLoading(BuildContext context) => Scaffold(
    appBar: titleBar(
      context: context,
      subtitle: AppLocalizations.of(context)!.gameLoadingError,
    ),
    body: Center(child: Text(AppLocalizations.of(context)!.noGameFound)),
  );
}
